.section .text

# Decide whether to use colors: only on a terminal, and without NO_COLOR
init_output:
    pushq %rbx
    call measure_terminal
    movq $SYS_IOCTL, %rax
    movl $1, %edi
    movl $TCGETS, %esi
    leaq term_saved(%rip), %rdx
    syscall
    testq %rax, %rax
    js .io_plain
    movb $1, stdout_is_tty(%rip)

    movq saved_envp(%rip), %rbx
.io_env:
    movq (%rbx), %rsi
    testq %rsi, %rsi
    jz .io_done
    addq $8, %rbx
    leaq no_color_str(%rip), %rdi
.io_match:
    movb (%rdi), %al
    testb %al, %al
    jz .io_no_color                 # matched all of "NO_COLOR="
    cmpb (%rsi), %al
    jne .io_env
    incq %rdi
    incq %rsi
    jmp .io_match

.io_no_color:
    cmpb $0, (%rsi)                 # empty: as if it was not set
    je .io_env
.io_plain:
    # Turn every style into an empty string
    leaq style_table(%rip), %rbx
.io_blank:
    movq (%rbx), %rax
    testq %rax, %rax
    jz .io_done
    movb $0, (%rax)
    addq $8, %rbx
    jmp .io_blank
.io_done:
    popq %rbx
    ret

# Read the width of the terminal into term_width. Without one, lines are
# never wrapped.
# Returns: 1 if the width has changed, 0 otherwise
measure_terminal:
    movq $SYS_IOCTL, %rax
    movl $1, %edi
    movl $TIOCGWINSZ, %esi
    leaq term_winsize(%rip), %rdx
    syscall
    movl $1000, %ecx
    testq %rax, %rax
    js .mt_store
    movzwl term_winsize+2(%rip), %edx
    testl %edx, %edx
    cmovnz %edx, %ecx
.mt_store:
    xorl %eax, %eax
    cmpq term_width(%rip), %rcx
    setne %al
    movq %rcx, term_width(%rip)
    ret

# Receive the resizes of the window as a file, to wait for them with poll
# Returns: a file descriptor, or an error, which poll ignores
open_resize_fd:
    movl $SIG_BLOCK, %edi
    call mask_resize
    pushq $SIGWINCH_MASK
    movq $SYS_SIGNALFD4, %rax
    movq $-1, %rdi
    movq %rsp, %rsi
    movl $SIGSET_SIZE, %edx
    movl $SFD_CLOEXEC, %r10d
    syscall
    popq %rcx
    ret

# %edi = SIG_BLOCK, or SIG_UNBLOCK before running another program, which would
# inherit the mask
mask_resize:
    pushq $SIGWINCH_MASK
    movq $SYS_RT_SIGPROCMASK, %rax
    movq %rsp, %rsi
    xorl %edx, %edx
    movl $SIGSET_SIZE, %r10d
    syscall
    popq %rcx
    ret

# Shorten a line to fit the terminal
# %edi = width wanted, %esi = columns needed around it
# Returns: the width to use, at least 1
fit_width:
    movq term_width(%rip), %rax
    subl %esi, %eax
    movl $1, %ecx
    cmpl %ecx, %eax
    cmovl %ecx, %eax
    cmpl %edi, %eax
    cmovg %edi, %eax
    ret

clear_terminal:
    cmpb $0, stdout_is_tty(%rip)
    je print_newline
    leaq clear_screen(%rip), %rdi
    jmp print_str

show_cursor:
    cmpb $0, stdout_is_tty(%rip)
    je .sc_done
    leaq cursor_show(%rip), %rdi
    call print_str
.sc_done:
    ret

# Read keys one by one, without waiting for Enter
# Returns: 1 if stdin is a terminal, 0 otherwise
term_enter_raw:
    movq $SYS_IOCTL, %rax
    xorl %edi, %edi
    movl $TCGETS, %esi
    leaq term_saved(%rip), %rdx
    syscall
    testq %rax, %rax
    js .ter_no_tty
    leaq term_saved(%rip), %rsi
    leaq term_raw(%rip), %rdi
    movl $64, %ecx
    rep movsb
    andl $TERM_RAW_MASK, term_raw+TERM_LFLAG(%rip)
    leaq term_raw(%rip), %rdx
    movb $1, term_is_raw(%rip)
    call term_set
    movl $1, %eax
    ret
.ter_no_tty:
    xorl %eax, %eax
    ret

term_restore:
    cmpb $0, term_is_raw(%rip)
    je .tr_done
    movb $0, term_is_raw(%rip)
    leaq term_saved(%rip), %rdx
    call term_set
.tr_done:
    ret

term_set:
    movq $SYS_IOCTL, %rax
    xorl %edi, %edi
    movl $TCSETS, %esi
    syscall
    ret

# Clean up when we are interrupted, or when the window is closed
catch_signals:
    leaq on_signal(%rip), %rdi
    movl $SIGINT, %esi
    call set_signal
    movl $SIGTERM, %esi
    call set_signal
    movl $SIGHUP, %esi

# %rdi = handler, or 0 for the default, or 1 to ignore. Preserved
# %esi = signal
set_signal:
    pushq %rdi
    leaq sigaction_buffer(%rip), %rax
    movq %rdi, (%rax)
    movq $SA_RESTORER, 8(%rax)
    movq %rdi, 16(%rax)             # never used: on_signal does not return
    movl %esi, %edi
    movq %rax, %rsi
    xorl %edx, %edx
    movl $SIGSET_SIZE, %r10d
    movq $SYS_RT_SIGACTION, %rax
    syscall
    popq %rdi
    ret

on_signal:                          # %edi = signal
    pushq %rdi
    call term_restore
    call show_cursor
    call remove_exe
    popq %rdi
    addl $128, %edi
    movq $SYS_EXIT, %rax
    syscall

# Returns: the key, or -1 if stdin is closed
read_key:
    pushq $0
    xorl %eax, %eax                 # SYS_READ
    xorl %edi, %edi
    movq %rsp, %rsi
    movl $1, %edx
    syscall
    popq %rcx
    cmpq $1, %rax
    movq %rcx, %rax
    je .rk_done
    movq $-1, %rax
.rk_done:
    ret
