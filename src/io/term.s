.section .text

# Decide whether to use colors: only on a terminal, and without NO_COLOR
init_output:
    push rbx
    call measure_terminal
    mov rax, SYS_IOCTL
    mov edi, 1
    mov esi, TCGETS
    lea rdx, [rip + term_saved]
    syscall
    test rax, rax
    js .io_plain
    mov byte ptr [rip + stdout_is_tty], 1

    mov rbx, [rip + saved_envp]
.io_env:
    mov rsi, [rbx]
    test rsi, rsi
    jz .io_done
    add rbx, 8
    lea rdi, [rip + no_color_str]
.io_match:
    mov al, [rdi]
    test al, al
    jz .io_no_color                 # matched all of "NO_COLOR="
    cmp al, [rsi]
    jne .io_env
    inc rdi
    inc rsi
    jmp .io_match

.io_no_color:
    cmp byte ptr [rsi], 0           # empty: as if it was not set
    je .io_env
.io_plain:
    # Turn every style into an empty string
    lea rbx, [rip + style_table]
.io_blank:
    mov rax, [rbx]
    test rax, rax
    jz .io_done
    mov byte ptr [rax], 0
    add rbx, 8
    jmp .io_blank
.io_done:
    pop rbx
    ret

# Read the width of the terminal into term_width. Without one, lines are
# never wrapped.
# Returns: 1 if the width has changed, 0 otherwise
measure_terminal:
    mov rax, SYS_IOCTL
    mov edi, 1
    mov esi, TIOCGWINSZ
    lea rdx, [rip + term_winsize]
    syscall
    mov ecx, 1000
    test rax, rax
    js .mt_store
    movzx edx, word ptr [rip + term_winsize + 2]
    test edx, edx
    cmovnz ecx, edx
.mt_store:
    xor eax, eax
    cmp rcx, [rip + term_width]
    setne al
    mov [rip + term_width], rcx
    ret

# Receive the resizes of the window as a file, to wait for them with poll
# Returns: a file descriptor, or an error, which poll ignores
open_resize_fd:
    mov edi, SIG_BLOCK
    call mask_resize
    push SIGWINCH_MASK
    mov rax, SYS_SIGNALFD4
    mov rdi, -1
    mov rsi, rsp
    mov edx, SIGSET_SIZE
    mov r10d, SFD_CLOEXEC
    syscall
    pop rcx
    ret

# edi = SIG_BLOCK, or SIG_UNBLOCK before running another program, which would
# inherit the mask
mask_resize:
    push SIGWINCH_MASK
    mov rax, SYS_RT_SIGPROCMASK
    mov rsi, rsp
    xor edx, edx
    mov r10d, SIGSET_SIZE
    syscall
    pop rcx
    ret

# Shorten a line to fit the terminal
# edi = width wanted, esi = columns needed around it
# Returns: the width to use, at least 1
fit_width:
    mov rax, [rip + term_width]
    sub eax, esi
    mov ecx, 1
    cmp eax, ecx
    cmovl eax, ecx
    cmp eax, edi
    cmovg eax, edi
    ret

clear_terminal:
    cmp byte ptr [rip + stdout_is_tty], 0
    je print_newline
    lea rdi, [rip + clear_screen]
    jmp print_str

show_cursor:
    cmp byte ptr [rip + stdout_is_tty], 0
    je .sc_done
    lea rdi, [rip + cursor_show]
    call print_str
.sc_done:
    ret

# Read keys one by one, without waiting for Enter
# Returns: 1 if stdin is a terminal, 0 otherwise
term_enter_raw:
    mov rax, SYS_IOCTL
    xor edi, edi
    mov esi, TCGETS
    lea rdx, [rip + term_saved]
    syscall
    test rax, rax
    js .ter_no_tty
    lea rsi, [rip + term_saved]
    lea rdi, [rip + term_raw]
    mov ecx, 64
    rep movsb
    and dword ptr [rip + term_raw + TERM_LFLAG], TERM_RAW_MASK
    lea rdx, [rip + term_raw]
    mov byte ptr [rip + term_is_raw], 1
    call term_set
    mov eax, 1
    ret
.ter_no_tty:
    xor eax, eax
    ret

term_restore:
    cmp byte ptr [rip + term_is_raw], 0
    je .tr_done
    mov byte ptr [rip + term_is_raw], 0
    lea rdx, [rip + term_saved]
    call term_set
.tr_done:
    ret

term_set:
    mov rax, SYS_IOCTL
    xor edi, edi
    mov esi, TCSETS
    syscall
    ret

# Clean up when we are interrupted, or when the window is closed
catch_signals:
    lea rdi, [rip + on_signal]
    mov esi, SIGINT
    call set_signal
    mov esi, SIGTERM
    call set_signal
    mov esi, SIGHUP

# rdi = handler, or 0 for the default, or 1 to ignore. Preserved
# esi = signal
set_signal:
    push rdi
    lea rax, [rip + sigaction_buffer]
    mov [rax], rdi
    mov qword ptr [rax + 8], SA_RESTORER
    mov [rax + 16], rdi             # never used: on_signal does not return
    mov edi, esi
    mov rsi, rax
    xor edx, edx
    mov r10d, SIGSET_SIZE
    mov rax, SYS_RT_SIGACTION
    syscall
    pop rdi
    ret

on_signal:                          # edi = signal
    push rdi
    call term_restore
    call show_cursor
    call remove_exe
    pop rdi
    add edi, 128
    mov rax, SYS_EXIT
    syscall

# Returns: the key, or -1 if stdin is closed
read_key:
    push 0
    xor eax, eax                    # SYS_READ
    xor edi, edi
    mov rsi, rsp
    mov edx, 1
    syscall
    pop rcx
    cmp rax, 1
    mov rax, rcx
    je .rk_done
    mov rax, -1
.rk_done:
    ret
