.section .text

# The end of the course. On a terminal the whole way plays again: the logo
# lights up while the exercises go by. Any key skips to the end.
print_finish:
    pushq %rbx
    call measure_terminal
    call clear_terminal
    cmpq $LOGO_WIDTH, term_width(%rip)
    jl .fi_still
    cmpb $0, stdout_is_tty(%rip)
    je .fi_still
    cmpw $FINISH_ROWS, term_winsize(%rip)
    jb .fi_still

    leaq cursor_hide(%rip), %rdi
    call print_str
    movb $0, finish_skipped(%rip)
    xorl %ebx, %ebx
.fi_exercise:
    movq %rbx, %rdi
    call get_exercise_ptr
    movq %rax, %rdi
    incq %rbx
    movq %rbx, %rsi
    call print_step
    # Slow at first, then faster and faster
    movq exercise_count(%rip), %rdi
    subq %rbx, %rdi
    imulq %rdi, %rdi
    shrq $5, %rdi
    addq $STEP_MS, %rdi
    call pause
    cmpq exercise_count(%rip), %rbx
    jb .fi_exercise

    # A light runs across the logo
    movl $LINE_MS, %edi
    call pause
    xorl %ebx, %ebx
.fi_light:
    leaq cursor_home(%rip), %rdi
    call print_str
    movq %rbx, %rdi
    leaq style_logo(%rip), %rsi
    call print_logo
    movl $LIGHT_MS, %edi
    call pause
    incq %rbx
    cmpq $LOGO_END, %rbx
    jbe .fi_light
    leaq cursor_finish(%rip), %rdi
    call print_str
    jmp .fi_text

.fi_still:
    call print_banner
    leaq msg_margin(%rip), %rdi
    call print_str
    call print_progress
    call print_newline
.fi_text:
    leaq symbol_check(%rip), %rdi
    leaq msg_complete(%rip), %rsi
    leaq color_green(%rip), %rdx
    call print_headline
    leaq msg_complete_next(%rip), %rbx
.fi_line:
    cmpb $0, stdout_is_tty(%rip)
    je .fi_print
    movl $LINE_MS, %edi
    call pause
.fi_print:
    movq %rbx, %rdi
    call str_len                    # before render_text, which cuts the text
    pushq %rbx
    leaq 1(%rbx, %rax), %rbx
    popq %rdi
    movl $LABEL_WIDTH, %esi
    call render_text
    cmpb $0, (%rbx)
    jne .fi_line
    call print_newline
    popq %rbx
    jmp show_cursor

# One step of the way: the logo, the bar and the title of an exercise
# %rdi = exercise, %rsi = how many are done, this one included
print_step:
    pushq %rbx
    pushq %r12
    movq %rdi, %rbx
    movq %rsi, %r12
    leaq cursor_home(%rip), %rdi
    call print_str
    imulq $LOGO_END, %r12, %rax
    xorl %edx, %edx
    divq exercise_count(%rip)
    movq %rax, %rdi
    leaq style_dim(%rip), %rsi
    call print_logo
    leaq msg_margin(%rip), %rdi
    call print_str
    movq %r12, %rdi
    call print_bar
    call print_newline
    leaq clear_line(%rip), %rdi
    call print_str
    movq %rbx, %rdi
    call load_title
    testq %rax, %rax
    jz .ps_done
    movq %rax, %rbx
    leaq msg_margin(%rip), %rdi
    call print_str
    leaq color_green(%rip), %rdi
    leaq symbol_check(%rip), %rsi
    call print_colored
    movq %rbx, %rdi
    call print_str
.ps_done:
    popq %r12
    popq %rbx
    ret

# Print the logo with a slanted light on it: lit before, %rsi = style after
# %rdi = column of the light on the first line, one less on each line below
print_logo:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    movq %rdi, %r12
    movq %rsi, %r13
    leaq banner(%rip), %rbx
.pl_line:
    xorl %r14d, %r14d               # length of the line
.pl_length:
    cmpb $'\n', (%rbx, %r14)
    je .pl_parts
    incq %r14
    jmp .pl_length
.pl_parts:
    leaq style_logo(%rip), %rdi
    xorl %esi, %esi
    movq %r12, %rdx
    call print_part
    leaq style_bold(%rip), %rdi
    movq %r12, %rsi
    leaq LIGHT_WIDTH(%r12), %rdx
    call print_part
    movq %r13, %rdi
    leaq LIGHT_WIDTH(%r12), %rsi
    movq %r14, %rdx
    call print_part
    call print_newline
    decq %r12
    leaq 1(%rbx, %r14), %rbx
    cmpb $0, (%rbx)
    jne .pl_line
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret

# Print columns %rsi to %rdx of a line of the logo, as far as they exist
# %rdi = style, %rbx = line, %r14 = its length
print_part:
    xorl %eax, %eax
    testq %rsi, %rsi
    cmovs %rax, %rsi
    cmpq %r14, %rdx
    cmovg %r14, %rdx
    subq %rsi, %rdx
    jle .ppa_done
    pushq %rsi
    pushq %rdx
    call print_str
    popq %rdx
    popq %rsi
    addq %rbx, %rsi
    movq $SYS_WRITE, %rax
    movl $1, %edi
    syscall
    jmp print_reset
.ppa_done:
    ret

# Wait, unless a key was pressed. %edi = time in ms
pause:
    cmpb $0, finish_skipped(%rip)
    jne .pa_done
    movl %edi, %edx
    movq $SYS_POLL, %rax
    leaq watch_fds+8(%rip), %rdi
    movl $1, %esi
    syscall
    testq %rax, %rax
    jle .pa_done
    movb $1, finish_skipped(%rip)
    # Take the whole key: an arrow sends several bytes
    xorl %eax, %eax                 # SYS_READ
    xorl %edi, %edi
    leaq discard_buffer(%rip), %rsi
    movl $64, %edx
    syscall
.pa_done:
    ret
