.section .text

# The layout shared by every screen:
#
#   ··text                    prose, titles
#   ····label     value       table row, written "| label | value"
#   ······code                code, written with a leading indent of two spaces
#   ····picture               a drawing, written "> picture", never wrapped,
#                             or in grey, written ">~picture"
#
# Hints, results and compiler errors all go through render_text, which also
# puts one blank line between blocks of different kinds.

.equ KIND_BLANK,    1
.equ KIND_PROSE,    2
.equ KIND_TABLE,    3
.equ KIND_CODE,     4
.equ KIND_PICTURE,  5

# %rdi = text (modified in place)
# %rsi = width of the label column, or 0 to fit each table to its labels. The
#       labels of fitted tables are colored like code: there, they are code.
render_text:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq %rdi, %rbx                 # current line
    movq %rsi, %r15
    pushq %rsi                      # (%rsp) = requested width
    call join_lines
    xorl %r13d, %r13d               # kind of the previous line
.rt_line:
    cmpb $0, (%rbx)
    je .rt_done
    movq %rbx, %r12                 # find the end, and cut there
.rt_end:
    movb (%r12), %al
    testb %al, %al
    jz .rt_cut
    cmpb $'\n', %al
    je .rt_newline
    incq %r12
    jmp .rt_end
.rt_newline:
    movb $0, (%r12)
    incq %r12
.rt_cut:
    movl $KIND_BLANK, %r14d
    movb (%rbx), %al
    testb %al, %al
    jz .rt_print
    movl $KIND_TABLE, %r14d
    cmpb $'|', %al
    je .rt_separate
    movl $KIND_CODE, %r14d
    cmpb $' ', %al
    je .rt_separate
    movl $KIND_PICTURE, %r14d
    cmpb $'>', %al
    je .rt_separate
    movl $KIND_PROSE, %r14d
.rt_separate:
    cmpl $KIND_BLANK, %r13d
    jbe .rt_print
    cmpl %r14d, %r13d
    je .rt_print
    call print_newline
.rt_print:
    cmpl %r14d, %r13d
    movl %r14d, %r13d
    je .rt_dispatch
    cmpl $KIND_TABLE, %r14d
    jne .rt_dispatch
    movq (%rsp), %rax               # new table
    testq %rax, %rax
    jnz .rt_dispatch
    movq %rbx, %rdi
    movq %r12, %rsi
    call fit_labels
    movq %rax, %r15
.rt_dispatch:
    cmpl $KIND_BLANK, %r14d
    je .rt_eol
    cmpl $KIND_TABLE, %r14d
    je .rt_table
    cmpl $KIND_CODE, %r14d
    je .rt_code
    cmpl $KIND_PICTURE, %r14d
    je .rt_picture
    leaq msg_margin(%rip), %rdi
    call print_str
    movq %rbx, %rdi
    movl $2, %esi
    call print_wrapped
    jmp .rt_eol
.rt_code:
    leaq msg_indent(%rip), %rdi     # the line brings its own two spaces
    call print_str
    leaq color_cyan(%rip), %rdi
    movq %rbx, %rsi
    call print_colored
    jmp .rt_eol
.rt_picture:
    cmpb $0, 1(%rbx)                # only ">": an empty line
    je .rt_eol
    leaq msg_indent(%rip), %rdi
    call print_str
    leaq 2(%rbx), %rdi
    cmpb $'~', 1(%rbx)
    je .rt_note
    call print_str
    jmp .rt_eol
.rt_note:
    movq %rdi, %rsi
    leaq style_dim(%rip), %rdi
    call print_colored
    jmp .rt_eol
.rt_table:
    # "| label | value": cut at the second bar
    leaq 1(%rbx), %rdi
.rt_bar:
    incq %rdi
    movb (%rdi), %al
    testb %al, %al
    jz .rt_eol                      # malformed
    cmpb $'|', %al
    jne .rt_bar
    movb $0, -1(%rdi)
    leaq 2(%rdi), %r14
    leaq 2(%rbx), %rdi
    movq %r15, %rsi
    leaq style_dim(%rip), %rdx
    leaq color_cyan(%rip), %rax
    cmpq $0, (%rsp)
    cmove %rax, %rdx
    call print_styled_label
    movq %r14, %rdi
    leaq 4(%r15), %rsi
    call print_wrapped
    movl $KIND_TABLE, %r14d
.rt_eol:
    call print_newline
    movq %r12, %rbx
    jmp .rt_line
.rt_done:
    popq %rsi
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret

# In a narrow terminal, make one line of each paragraph, so that it can be
# wrapped again. %rdi = text, preserved
join_lines:
    cmpq $HARD_WRAP, term_width(%rip)
    jge .jl_done
    movq %rdi, %rcx
.jl_line:
    movb (%rcx), %dl                # how this line starts
    call .jl_is_prose
    movl %eax, %r8d
.jl_end:
    movb (%rcx), %dl
    testb %dl, %dl
    jz .jl_done
    incq %rcx
    cmpb $'\n', %dl
    jne .jl_end
    testl %r8d, %r8d
    jz .jl_line
    movb (%rcx), %dl
    call .jl_is_prose
    testl %eax, %eax
    jz .jl_line
    movb $' ', -1(%rcx)
    jmp .jl_line
.jl_done:
    ret
.jl_is_prose:                       # %dl = first character of a line
    xorl %eax, %eax
    testb %dl, %dl
    jz .jl_done
    cmpb $'\n', %dl
    je .jl_done
    cmpb $' ', %dl
    je .jl_done
    cmpb $'|', %dl
    je .jl_done
    cmpb $'>', %dl
    je .jl_done
    incl %eax
    ret

# Print a text, cut between words when it reaches the edge of the terminal
# %rdi = text, %rsi = the column it starts at, and the next lines too
print_wrapped:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rdi, %rbx
    movq %rsi, %r12
.pw_line:
    movq term_width(%rip), %r13
    subq %r12, %r13
    subq $2, %r13                   # right margin
    movq %rbx, %rdi
    call str_len
    cmpq %r13, %rax
    jle .pw_last
.pw_space:                          # the last space that fits
    testq %r13, %r13
    jle .pw_last                    # a word too long: leave it whole
    cmpb $' ', (%rbx, %r13)
    je .pw_cut
    decq %r13
    jmp .pw_space
.pw_cut:
    movq $SYS_WRITE, %rax
    movl $1, %edi
    movq %rbx, %rsi
    movq %r13, %rdx
    syscall
    leaq 1(%rbx, %r13), %rbx
    call print_newline
    leaq msg_empty(%rip), %rdi
    movq %r12, %rsi
    call print_padding
    jmp .pw_line
.pw_last:
    movq %rbx, %rdi
    call print_str
    popq %r13
    popq %r12
    popq %rbx
    ret

# Width of the label column of a table: its longest label, and a gap
# %rdi = first row (already null-terminated), %rsi = the lines after it
fit_labels:
    xorl %eax, %eax
.fl_row:
    leaq 2(%rdi), %rcx              # skip "| "
.fl_label:
    movb (%rcx), %dl
    testb %dl, %dl
    jz .fl_done
    incq %rcx
    cmpb $'|', %dl
    jne .fl_label
    subq %rdi, %rcx
    cmpq %rax, %rcx
    cmova %rcx, %rax                # label + 4: the bars and spaces
    movq %rsi, %rdi
    cmpb $'|', (%rdi)
    jne .fl_done
.fl_next:                           # %rsi = start of the row after
    movb (%rsi), %dl
    testb %dl, %dl
    jz .fl_row
    incq %rsi
    cmpb $'\n', %dl
    jne .fl_next
    jmp .fl_row
.fl_done:
    ret

# Start a table row. %rdi = label, %rsi = width of the label column
print_label:
    leaq style_dim(%rip), %rdx
# Same, %rdx = style
print_styled_label:
    pushq %rbx
    pushq %r12
    movq %rdi, %rbx
    movq %rsi, %r12
    pushq %rdx
    leaq msg_indent(%rip), %rdi
    call print_str
    popq %rdi
    movq %rbx, %rsi
    call print_colored
    movq %rbx, %rdi
    movq %r12, %rsi
    call print_padding
    popq %r12
    popq %rbx
    ret

# Pad with spaces after a string. %rdi = string already printed, %rsi = width
print_padding:
    pushq %rbx
    movq %rsi, %rbx
    call str_len
    subq %rax, %rbx
.pp_loop:
    testq %rbx, %rbx
    jle .pp_done
    movl $' ', %edi
    call print_char
    decq %rbx
    jmp .pp_loop
.pp_done:
    popq %rbx
    ret

# %rdi = title: a blank line, the title in bold, a blank line
print_section:
    pushq %rdi
    cmpb $0, has_rows(%rip)
    je .ps_title                    # the headline left a blank line already
    call print_newline
.ps_title:
    movb $1, has_rows(%rip)
    leaq msg_margin(%rip), %rdi
    call print_str
    leaq style_bold(%rip), %rdi
    popq %rsi
    call print_colored
    call print_newline
    jmp print_newline

print_rule:
    pushq %rbx
    leaq style_dim(%rip), %rdi
    call print_str
    leaq msg_margin(%rip), %rdi
    call print_str
    movl $RULE_WIDTH, %edi
    movl $4, %esi                   # both margins
    call fit_width
    movl %eax, %ebx
.prl_loop:
    leaq symbol_line(%rip), %rdi
    call print_str
    decl %ebx
    jnz .prl_loop
    call print_reset
    popq %rbx
    jmp print_newline

# "━━━━──────────   5/48" from the recorded states
print_progress:
    call count_passed
    movq %rax, %rdi

# Same, for %rdi exercises
print_bar:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rdi, %r12
    movl $PROGRESS_WIDTH, %edi
    movl $23, %esi                  # the name, the count and the gaps
    call fit_width
    movl %eax, %r13d
    movq %r12, %rax
    imulq %r13, %rax
    xorl %edx, %edx
    divq exercise_count(%rip)
    movq %rax, %rbx                 # filled cells
    leaq color_green(%rip), %rdi
    call print_str
    movq %rbx, %rdi
    leaq symbol_filled(%rip), %rsi
    call print_repeated
    call print_reset
    leaq style_dim(%rip), %rdi
    call print_str
    movq %r13, %rdi
    subq %rbx, %rdi
    leaq symbol_line(%rip), %rsi
    call print_repeated
    call print_reset
    leaq msg_gap(%rip), %rdi
    call print_str
    movq %r12, %rdi
    call print_number
    leaq msg_slash(%rip), %rdi
    call print_str
    movq exercise_count(%rip), %rdi
    call print_number
    call print_newline
    popq %r13
    popq %r12
    popq %rbx
    ret

# %rdi = count, %rsi = string
print_repeated:
    pushq %rbx
    pushq %r12
    movq %rdi, %rbx
    movq %rsi, %r12
.prp_loop:
    testq %rbx, %rbx
    jz .prp_done
    movq %r12, %rdi
    call print_str
    decq %rbx
    jmp .prp_loop
.prp_done:
    popq %r12
    popq %rbx
    ret
