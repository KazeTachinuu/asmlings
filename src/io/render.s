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

# rdi = text (modified in place)
# rsi = width of the label column, or 0 to fit each table to its labels. The
#       labels of fitted tables are colored like code: there, they are code.
render_text:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi                    # current line
    mov r15, rsi
    push rsi                        # [rsp] = requested width
    call join_lines
    xor r13d, r13d                  # kind of the previous line
.rt_line:
    cmp byte ptr [rbx], 0
    je .rt_done
    mov r12, rbx                    # find the end, and cut there
.rt_end:
    mov al, [r12]
    test al, al
    jz .rt_cut
    cmp al, 10
    je .rt_newline
    inc r12
    jmp .rt_end
.rt_newline:
    mov byte ptr [r12], 0
    inc r12
.rt_cut:
    mov r14d, KIND_BLANK
    mov al, [rbx]
    test al, al
    jz .rt_print
    mov r14d, KIND_TABLE
    cmp al, '|'
    je .rt_separate
    mov r14d, KIND_CODE
    cmp al, ' '
    je .rt_separate
    mov r14d, KIND_PICTURE
    cmp al, '>'
    je .rt_separate
    mov r14d, KIND_PROSE
.rt_separate:
    cmp r13d, KIND_BLANK
    jbe .rt_print
    cmp r13d, r14d
    je .rt_print
    call print_newline
.rt_print:
    cmp r13d, r14d
    mov r13d, r14d
    je .rt_dispatch
    cmp r14d, KIND_TABLE
    jne .rt_dispatch
    mov rax, [rsp]                  # new table
    test rax, rax
    jnz .rt_dispatch
    mov rdi, rbx
    mov rsi, r12
    call fit_labels
    mov r15, rax
.rt_dispatch:
    cmp r14d, KIND_BLANK
    je .rt_eol
    cmp r14d, KIND_TABLE
    je .rt_table
    cmp r14d, KIND_CODE
    je .rt_code
    cmp r14d, KIND_PICTURE
    je .rt_picture
    lea rdi, [rip + msg_margin]
    call print_str
    mov rdi, rbx
    mov esi, 2
    call print_wrapped
    jmp .rt_eol
.rt_code:
    lea rdi, [rip + msg_indent]     # the line brings its own two spaces
    call print_str
    lea rdi, [rip + color_cyan]
    mov rsi, rbx
    call print_colored
    jmp .rt_eol
.rt_picture:
    cmp byte ptr [rbx + 1], 0       # only ">": an empty line
    je .rt_eol
    lea rdi, [rip + msg_indent]
    call print_str
    lea rdi, [rbx + 2]
    cmp byte ptr [rbx + 1], '~'
    je .rt_note
    call print_str
    jmp .rt_eol
.rt_note:
    mov rsi, rdi
    lea rdi, [rip + style_dim]
    call print_colored
    jmp .rt_eol
.rt_table:
    # "| label | value": cut at the second bar
    lea rdi, [rbx + 1]
.rt_bar:
    inc rdi
    mov al, [rdi]
    test al, al
    jz .rt_eol                      # malformed
    cmp al, '|'
    jne .rt_bar
    mov byte ptr [rdi - 1], 0
    lea r14, [rdi + 2]
    lea rdi, [rbx + 2]
    mov rsi, r15
    lea rdx, [rip + style_dim]
    lea rax, [rip + color_cyan]
    cmp qword ptr [rsp], 0
    cmove rdx, rax
    call print_styled_label
    mov rdi, r14
    lea rsi, [r15 + 4]
    call print_wrapped
    mov r14d, KIND_TABLE
.rt_eol:
    call print_newline
    mov rbx, r12
    jmp .rt_line
.rt_done:
    pop rsi
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

# In a narrow terminal, make one line of each paragraph, so that it can be
# wrapped again. rdi = text, preserved
join_lines:
    cmp qword ptr [rip + term_width], HARD_WRAP
    jge .jl_done
    mov rcx, rdi
.jl_line:
    mov dl, [rcx]                   # how this line starts
    call .jl_is_prose
    mov r8d, eax
.jl_end:
    mov dl, [rcx]
    test dl, dl
    jz .jl_done
    inc rcx
    cmp dl, 10
    jne .jl_end
    test r8d, r8d
    jz .jl_line
    mov dl, [rcx]
    call .jl_is_prose
    test eax, eax
    jz .jl_line
    mov byte ptr [rcx - 1], ' '
    jmp .jl_line
.jl_done:
    ret
.jl_is_prose:                       # dl = first character of a line
    xor eax, eax
    test dl, dl
    jz .jl_done
    cmp dl, 10
    je .jl_done
    cmp dl, ' '
    je .jl_done
    cmp dl, '|'
    je .jl_done
    cmp dl, '>'
    je .jl_done
    inc eax
    ret

# Print a text, cut between words when it reaches the edge of the terminal
# rdi = text, rsi = the column it starts at, and the next lines too
print_wrapped:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
.pw_line:
    mov r13, [rip + term_width]
    sub r13, r12
    sub r13, 2                      # right margin
    mov rdi, rbx
    call str_len
    cmp rax, r13
    jle .pw_last
.pw_space:                          # the last space that fits
    test r13, r13
    jle .pw_last                    # a word too long: leave it whole
    cmp byte ptr [rbx + r13], ' '
    je .pw_cut
    dec r13
    jmp .pw_space
.pw_cut:
    mov rax, SYS_WRITE
    mov edi, 1
    mov rsi, rbx
    mov rdx, r13
    syscall
    lea rbx, [rbx + r13 + 1]
    call print_newline
    lea rdi, [rip + msg_empty]
    mov rsi, r12
    call print_padding
    jmp .pw_line
.pw_last:
    mov rdi, rbx
    call print_str
    pop r13
    pop r12
    pop rbx
    ret

# Width of the label column of a table: its longest label, and a gap
# rdi = first row (already null-terminated), rsi = the lines after it
fit_labels:
    xor eax, eax
.fl_row:
    lea rcx, [rdi + 2]              # skip "| "
.fl_label:
    mov dl, [rcx]
    test dl, dl
    jz .fl_done
    inc rcx
    cmp dl, '|'
    jne .fl_label
    sub rcx, rdi
    cmp rcx, rax
    cmova rax, rcx                  # label + 4: the bars and spaces
    mov rdi, rsi
    cmp byte ptr [rdi], '|'
    jne .fl_done
.fl_next:                           # rsi = start of the row after
    mov dl, [rsi]
    test dl, dl
    jz .fl_row
    inc rsi
    cmp dl, 10
    jne .fl_next
    jmp .fl_row
.fl_done:
    ret

# Start a table row. rdi = label, rsi = width of the label column
print_label:
    lea rdx, [rip + style_dim]
# Same, rdx = style
print_styled_label:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
    push rdx
    lea rdi, [rip + msg_indent]
    call print_str
    pop rdi
    mov rsi, rbx
    call print_colored
    mov rdi, rbx
    mov rsi, r12
    call print_padding
    pop r12
    pop rbx
    ret

# Pad with spaces after a string. rdi = string already printed, rsi = width
print_padding:
    push rbx
    mov rbx, rsi
    call str_len
    sub rbx, rax
.pp_loop:
    test rbx, rbx
    jle .pp_done
    mov edi, ' '
    call print_char
    dec rbx
    jmp .pp_loop
.pp_done:
    pop rbx
    ret

# rdi = title: a blank line, the title in bold, a blank line
print_section:
    push rdi
    cmp byte ptr [rip + has_rows], 0
    je .ps_title                    # the headline left a blank line already
    call print_newline
.ps_title:
    mov byte ptr [rip + has_rows], 1
    lea rdi, [rip + msg_margin]
    call print_str
    lea rdi, [rip + style_bold]
    pop rsi
    call print_colored
    call print_newline
    jmp print_newline

print_rule:
    push rbx
    lea rdi, [rip + style_dim]
    call print_str
    lea rdi, [rip + msg_margin]
    call print_str
    mov edi, RULE_WIDTH
    mov esi, 4                      # both margins
    call fit_width
    mov ebx, eax
.prl_loop:
    lea rdi, [rip + symbol_line]
    call print_str
    dec ebx
    jnz .prl_loop
    call print_reset
    pop rbx
    jmp print_newline

# "━━━━──────────   5/48" from the recorded states
print_progress:
    call count_passed
    mov rdi, rax

# Same, for rdi exercises
print_bar:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov edi, PROGRESS_WIDTH
    mov esi, 23                     # the name, the count and the gaps
    call fit_width
    mov r13d, eax
    mov rax, r12
    imul rax, r13
    xor edx, edx
    div qword ptr [rip + exercise_count]
    mov rbx, rax                    # filled cells
    lea rdi, [rip + color_green]
    call print_str
    mov rdi, rbx
    lea rsi, [rip + symbol_filled]
    call print_repeated
    call print_reset
    lea rdi, [rip + style_dim]
    call print_str
    mov rdi, r13
    sub rdi, rbx
    lea rsi, [rip + symbol_line]
    call print_repeated
    call print_reset
    lea rdi, [rip + msg_gap]
    call print_str
    mov rdi, r12
    call print_number
    lea rdi, [rip + msg_slash]
    call print_str
    mov rdi, [rip + exercise_count]
    call print_number
    call print_newline
    pop r13
    pop r12
    pop rbx
    ret

# rdi = count, rsi = string
print_repeated:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
.prp_loop:
    test rbx, rbx
    jz .prp_done
    mov rdi, r12
    call print_str
    dec rbx
    jmp .prp_loop
.prp_done:
    pop r12
    pop rbx
    ret
