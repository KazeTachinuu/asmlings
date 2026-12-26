.section .text

# Run the compiled exercise
# rdi = 1: check mode. stdin comes from the I directive, stdout and stderr are
#          captured, the timeout applies and registers are recorded.
# rdi = 0: interactive mode. The exercise uses the terminal directly.
# Returns: exit code, or RUN_ERROR / RUN_TIMEOUT / RUN_CRASHED
run_exercise:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r15, rdi

    mov qword ptr [rip + actual_out_len], 0
    mov qword ptr [rip + actual_err_len], 0
    mov qword ptr [rip + run_signal], 0
    mov qword ptr [rip + run_stack_count], 0
    mov qword ptr [rip + run_failed_error], 0
    mov qword ptr [rip + run_did_write], 0
    mov qword ptr [rip + run_data_size], 0
    mov qword ptr [rip + run_data_len], 0
    mov qword ptr [rip + run_has_regs], 0

    test r15, r15
    jz .run_fork

    # O_CLOEXEC: the exercise only inherits what we dup2 onto 0, 1 and 2
    lea rdi, [rip + run_pipe_out]
    call make_pipe
    js .run_error
    lea rdi, [rip + run_pipe_err]
    call make_pipe
    js .run_error
    lea rdi, [rip + run_pipe_in]
    call make_pipe
    js .run_error

    # Write stdin before the fork. It fits in the pipe buffer, and the read end
    # is still open here, so an exercise that never reads cannot SIGPIPE us.
    mov rdx, [rip + expected_in_len]
    test rdx, rdx
    jz .run_input_ready
    mov rax, SYS_WRITE
    mov edi, [rip + run_pipe_in + 4]
    lea rsi, [rip + expected_input]
    syscall
.run_input_ready:
    mov edi, [rip + run_pipe_in + 4]
    call close_fd

.run_fork:
    mov rax, SYS_FORK
    syscall
    test rax, rax
    js .run_error
    jz run_child
    mov r12, rax                    # child pid

    test r15, r15
    jnz .run_supervise

    # Interactive: just wait. Ctrl+C is for the exercise, not for us.
    mov edi, 1                      # SIG_IGN
    mov esi, SIGINT
    call set_signal
    call wait_exercise
    call catch_signals
    jmp .run_decode

.run_supervise:
    mov edi, [rip + run_pipe_in]
    call close_fd
    mov edi, [rip + run_pipe_out + 4]
    call close_fd
    mov edi, [rip + run_pipe_err + 4]
    call close_fd

    lea rbx, [rip + run_fds]
    mov edi, [rip + run_pipe_out]
    call watch_pipe
    add rbx, 8
    mov edi, [rip + run_pipe_err]
    call watch_pipe

    call now_ms
    mov r13, rax
    mov eax, [rip + test_timeout]
    add r13, rax                    # deadline
    xor r14d, r14d                  # 1 once the first ptrace stop was seen

.run_loop:
    mov edi, 1                      # wait up to 1ms for output
    call drain_output

    mov rax, SYS_WAIT4
    mov rdi, r12
    lea rsi, [rip + run_status]
    mov edx, WNOHANG
    xor r10d, r10d
    syscall
    test rax, rax
    js .run_error
    jz .run_check_deadline

    mov eax, [rip + run_status]
    cmp al, 0x7f                    # 0x7f = stopped, not dead
    jne .run_finished

    # ptrace stop
    mov ecx, eax
    shr ecx, 16
    cmp ecx, PTRACE_EVENT_EXIT
    je .run_at_exit
    movzx ecx, ah                   # signal to deliver
    cmp ecx, SYSCALL_STOP
    je .run_at_syscall
    mov r8d, ecx
    test r14d, r14d
    jnz .run_continue
    cmp r8d, SIGTRAP
    jne .run_continue

    # First stop: the exec itself. Ask to be told just before the exit.
    # Also remember where its stack and its code start.
    mov r14d, 1
    call save_regs
    mov rax, [rip + run_regs + REG_RSP]
    mov [rip + run_start_rsp], rax
    mov rax, [rip + run_regs + REG_RIP]
    mov [rip + run_start_rip], rax
    mov qword ptr [rip + run_has_regs], 0
    mov edi, PTRACE_SETOPTIONS
    mov r10d, PTRACE_OPTIONS
    call ptrace_child
    xor r8d, r8d
    jmp .run_continue

.run_at_exit:
    call save_regs
    call save_stack
    call save_data
    xor r8d, r8d
    jmp .run_continue

.run_at_syscall:
    call save_syscall
    xor r8d, r8d

.run_continue:
    # Watch the system calls of the exercise, but not those of the C library
    mov edi, PTRACE_CONT
    test r14d, r14d
    jz .run_resume
    cmp byte ptr [rip + test_use_gcc], 0
    jne .run_resume
    mov edi, PTRACE_SYSCALL
.run_resume:
    mov r10, r8
    call ptrace_child

.run_check_deadline:
    call now_ms
    cmp rax, r13
    jl .run_loop

    # Timeout: freeze it to see where it is, then kill it
    mov esi, SIGSTOP
    call kill_child
    call wait_exercise
    cmp byte ptr [rip + run_status], 0x7f
    jne .run_finished               # it ended just in time
    # Already dying: a crash can take long, when the system saves a core dump
    cmp byte ptr [rip + run_status + 2], PTRACE_EVENT_EXIT
    je .run_at_exit
    call save_regs
    call save_stack
    call save_data
    mov esi, SIGKILL
    call kill_child
.run_reap:
    # Wake it before each wait: SIGKILL does not wake a program already dying
    mov edi, PTRACE_CONT
    xor r10d, r10d
    call ptrace_child
    call wait_exercise
    cmp byte ptr [rip + run_status], 0x7f
    je .run_reap
.run_timed_out:
    call finish_output
    mov rax, RUN_TIMEOUT
    jmp .run_done

.run_finished:
    call finish_output

.run_decode:
    mov eax, [rip + run_status]
    mov ecx, eax
    and ecx, 0x7f                   # low 7 bits: killing signal
    jnz .run_killed
    movzx eax, ah                   # next byte: exit code
    jmp .run_done
.run_killed:
    mov [rip + run_signal], rcx
    mov rax, RUN_CRASHED
    jmp .run_done

.run_error:
    mov rax, RUN_ERROR

.run_done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

# Child process: never returns. r15 = mode
run_child:
    mov edi, SIG_UNBLOCK
    call mask_resize
    xor edi, edi                    # SIG_DFL, even if we were told to ignore it
    mov esi, SIGINT
    call set_signal
    test r15, r15
    jz .child_exec

    # Its own process group, so that finish_output can stop all it started
    mov rax, SYS_SETPGID
    xor edi, edi
    xor esi, esi
    syscall

    mov rax, SYS_DUP2
    mov edi, [rip + run_pipe_in]
    xor esi, esi
    syscall
    mov rax, SYS_DUP2
    mov edi, [rip + run_pipe_out + 4]
    mov esi, 1
    syscall
    mov rax, SYS_DUP2
    mov edi, [rip + run_pipe_err + 4]
    mov esi, 2
    syscall

    # If this is refused (some sandboxes), we only lose the register display
    mov rax, SYS_PTRACE
    mov edi, PTRACE_TRACEME
    xor esi, esi
    xor edx, edx
    xor r10d, r10d
    syscall

.child_exec:
    # No core dump after a crash: it is slow, and nobody will read it.
    # The size 1 means none. With 0, a program like systemd still gets it
    mov rax, SYS_SETRLIMIT
    mov edi, RLIMIT_CORE
    lea rsi, [rip + core_limit]
    syscall

    # argv = [exe, args..., NULL]
    lea rsi, [rip + exe_argv]
    mov rdi, [rip + exe_path]
    mov [rsi], rdi
    lea r8, [rip + test_args_ptrs]
    mov ecx, [rip + test_args_count]
    mov qword ptr [rsi + rcx*8 + 8], 0
.child_copy_args:
    test ecx, ecx
    jz .child_do_exec
    mov rax, [r8 + rcx*8 - 8]
    mov [rsi + rcx*8], rax
    dec ecx
    jmp .child_copy_args
.child_do_exec:
    xor edx, edx                    # empty environment
    mov rax, SYS_EXECVE
    syscall
    mov rax, SYS_EXIT
    mov edi, 127
    syscall

# Helpers. r12 = child pid

# rdi = int[2]. Sets SF on error
make_pipe:
    mov rax, SYS_PIPE2
    mov esi, O_CLOEXEC
    syscall
    test rax, rax
    ret

# rbx = its struct pollfd, edi = the end of a pipe that we read
# Reading must never wait: with older kernels (seen from 5.14 to 6.8), a write
# from a bad address leaves an empty piece in the pipe. poll sees something, but
# there is nothing to read
watch_pipe:
    mov [rbx], edi
    mov dword ptr [rbx + 4], POLLIN
    mov rax, SYS_FCNTL
    mov esi, F_SETFL
    mov edx, O_NONBLOCK
    syscall
    ret

# Blocking wait. WUNTRACED: also report a stop when ptrace is unavailable
wait_exercise:
    mov rax, SYS_WAIT4
    mov rdi, r12
    lea rsi, [rip + run_status]
    xor edx, edx
    test r15, r15
    jz .we_go
    mov edx, WUNTRACED
.we_go:
    xor r10d, r10d
    syscall
    ret

# esi = signal
kill_child:
    mov rax, SYS_KILL
    mov rdi, r12
    syscall
    ret

now_ms:
    mov rax, SYS_CLOCK_GETTIME
    mov edi, CLOCK_MONOTONIC
    lea rsi, [rip + run_time]
    syscall
    mov rax, [rip + run_time + 8]
    xor edx, edx
    mov ecx, 1000000
    div rcx
    imul rcx, [rip + run_time], 1000
    add rax, rcx
    ret
