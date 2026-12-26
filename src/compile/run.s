.section .text

# Run the compiled exercise
# %rdi = 1: check mode. stdin comes from the I directive, stdout and stderr are
#          captured, the timeout applies and registers are recorded.
# %rdi = 0: interactive mode. The exercise uses the terminal directly.
# Returns: exit code, or RUN_ERROR / RUN_TIMEOUT / RUN_CRASHED
run_exercise:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq %rdi, %r15

    movq $0, actual_out_len(%rip)
    movq $0, actual_err_len(%rip)
    movq $0, run_signal(%rip)
    movq $0, run_stack_count(%rip)
    movq $0, run_failed_error(%rip)
    movq $0, run_did_write(%rip)
    movq $0, run_data_size(%rip)
    movq $0, run_data_len(%rip)
    movq $0, run_has_regs(%rip)

    testq %r15, %r15
    jz .run_fork

    # O_CLOEXEC: the exercise only inherits what we dup2 onto 0, 1 and 2
    leaq run_pipe_out(%rip), %rdi
    call make_pipe
    js .run_error
    leaq run_pipe_err(%rip), %rdi
    call make_pipe
    js .run_error
    leaq run_pipe_in(%rip), %rdi
    call make_pipe
    js .run_error

    # Write stdin before the fork. It fits in the pipe buffer, and the read end
    # is still open here, so an exercise that never reads cannot SIGPIPE us.
    movq expected_in_len(%rip), %rdx
    testq %rdx, %rdx
    jz .run_input_ready
    movq $SYS_WRITE, %rax
    movl run_pipe_in+4(%rip), %edi
    leaq expected_input(%rip), %rsi
    syscall
.run_input_ready:
    movl run_pipe_in+4(%rip), %edi
    call close_fd

.run_fork:
    movq $SYS_FORK, %rax
    syscall
    testq %rax, %rax
    js .run_error
    jz run_child
    movq %rax, %r12                 # child pid

    testq %r15, %r15
    jnz .run_supervise

    # Interactive: just wait. Ctrl+C is for the exercise, not for us.
    movl $1, %edi                   # SIG_IGN
    movl $SIGINT, %esi
    call set_signal
    call wait_exercise
    call catch_signals
    jmp .run_decode

.run_supervise:
    movl run_pipe_in(%rip), %edi
    call close_fd
    movl run_pipe_out+4(%rip), %edi
    call close_fd
    movl run_pipe_err+4(%rip), %edi
    call close_fd

    leaq run_fds(%rip), %rbx
    movl run_pipe_out(%rip), %edi
    call watch_pipe
    addq $8, %rbx
    movl run_pipe_err(%rip), %edi
    call watch_pipe

    call now_ms
    movq %rax, %r13
    movl test_timeout(%rip), %eax
    addq %rax, %r13                 # deadline
    xorl %r14d, %r14d               # 1 once the first ptrace stop was seen

.run_loop:
    movl $1, %edi                   # wait up to 1ms for output
    call drain_output

    movq $SYS_WAIT4, %rax
    movq %r12, %rdi
    leaq run_status(%rip), %rsi
    movl $WNOHANG, %edx
    xorl %r10d, %r10d
    syscall
    testq %rax, %rax
    js .run_error
    jz .run_check_deadline

    movl run_status(%rip), %eax
    cmpb $0x7f, %al                 # 0x7f = stopped, not dead
    jne .run_finished

    # ptrace stop
    movl %eax, %ecx
    shrl $16, %ecx
    cmpl $PTRACE_EVENT_EXIT, %ecx
    je .run_at_exit
    movzbl %ah, %ecx                # signal to deliver
    cmpl $SYSCALL_STOP, %ecx
    je .run_at_syscall
    movl %ecx, %r8d
    testl %r14d, %r14d
    jnz .run_continue
    cmpl $SIGTRAP, %r8d
    jne .run_continue

    # First stop: the exec itself. Ask to be told just before the exit.
    # Also remember where its stack and its code start.
    movl $1, %r14d
    call save_regs
    movq run_regs+REG_RSP(%rip), %rax
    movq %rax, run_start_rsp(%rip)
    movq run_regs+REG_RIP(%rip), %rax
    movq %rax, run_start_rip(%rip)
    movq $0, run_has_regs(%rip)
    movl $PTRACE_SETOPTIONS, %edi
    movl $PTRACE_OPTIONS, %r10d
    call ptrace_child
    xorl %r8d, %r8d
    jmp .run_continue

.run_at_exit:
    call save_regs
    call save_stack
    call save_data
    xorl %r8d, %r8d
    jmp .run_continue

.run_at_syscall:
    call save_syscall
    xorl %r8d, %r8d

.run_continue:
    # Watch the system calls of the exercise, but not those of the C library
    movl $PTRACE_CONT, %edi
    testl %r14d, %r14d
    jz .run_resume
    cmpb $0, test_use_gcc(%rip)
    jne .run_resume
    movl $PTRACE_SYSCALL, %edi
.run_resume:
    movq %r8, %r10
    call ptrace_child

.run_check_deadline:
    call now_ms
    cmpq %r13, %rax
    jl .run_loop

    # Timeout: freeze it to see where it is, then kill it
    movl $SIGSTOP, %esi
    call kill_child
    call wait_exercise
    cmpb $0x7f, run_status(%rip)
    jne .run_finished               # it ended just in time
    # Already dying: a crash can take long, when the system saves a core dump
    cmpb $PTRACE_EVENT_EXIT, run_status+2(%rip)
    je .run_at_exit
    call save_regs
    call save_stack
    call save_data
    movl $SIGKILL, %esi
    call kill_child
.run_reap:
    # Wake it before each wait: SIGKILL does not wake a program already dying
    movl $PTRACE_CONT, %edi
    xorl %r10d, %r10d
    call ptrace_child
    call wait_exercise
    cmpb $0x7f, run_status(%rip)
    je .run_reap
.run_timed_out:
    call finish_output
    movq $RUN_TIMEOUT, %rax
    jmp .run_done

.run_finished:
    call finish_output

.run_decode:
    movl run_status(%rip), %eax
    movl %eax, %ecx
    andl $0x7f, %ecx                # low 7 bits: killing signal
    jnz .run_killed
    movzbl %ah, %eax                # next byte: exit code
    jmp .run_done
.run_killed:
    movq %rcx, run_signal(%rip)
    movq $RUN_CRASHED, %rax
    jmp .run_done

.run_error:
    movq $RUN_ERROR, %rax

.run_done:
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret

# Child process: never returns. %r15 = mode
run_child:
    movl $SIG_UNBLOCK, %edi
    call mask_resize
    xorl %edi, %edi                 # SIG_DFL, even if we were told to ignore it
    movl $SIGINT, %esi
    call set_signal
    testq %r15, %r15
    jz .child_exec

    # Its own process group, so that finish_output can stop all it started
    movq $SYS_SETPGID, %rax
    xorl %edi, %edi
    xorl %esi, %esi
    syscall

    movq $SYS_DUP2, %rax
    movl run_pipe_in(%rip), %edi
    xorl %esi, %esi
    syscall
    movq $SYS_DUP2, %rax
    movl run_pipe_out+4(%rip), %edi
    movl $1, %esi
    syscall
    movq $SYS_DUP2, %rax
    movl run_pipe_err+4(%rip), %edi
    movl $2, %esi
    syscall

    # If this is refused (some sandboxes), we only lose the register display
    movq $SYS_PTRACE, %rax
    movl $PTRACE_TRACEME, %edi
    xorl %esi, %esi
    xorl %edx, %edx
    xorl %r10d, %r10d
    syscall

.child_exec:
    # No core dump after a crash: it is slow, and nobody will read it.
    # The size 1 means none. With 0, a program like systemd still gets it
    movq $SYS_SETRLIMIT, %rax
    movl $RLIMIT_CORE, %edi
    leaq core_limit(%rip), %rsi
    syscall

    # argv = [exe, args..., NULL]
    leaq exe_argv(%rip), %rsi
    movq exe_path(%rip), %rdi
    movq %rdi, (%rsi)
    leaq test_args_ptrs(%rip), %r8
    movl test_args_count(%rip), %ecx
    movq $0, 8(%rsi, %rcx, 8)
.child_copy_args:
    testl %ecx, %ecx
    jz .child_do_exec
    movq -8(%r8, %rcx, 8), %rax
    movq %rax, (%rsi, %rcx, 8)
    decl %ecx
    jmp .child_copy_args
.child_do_exec:
    xorl %edx, %edx                 # empty environment
    movq $SYS_EXECVE, %rax
    syscall
    movq $SYS_EXIT, %rax
    movl $127, %edi
    syscall

# Helpers. %r12 = child pid

# %rdi = int[2]. Sets SF on error
make_pipe:
    movq $SYS_PIPE2, %rax
    movl $O_CLOEXEC, %esi
    syscall
    testq %rax, %rax
    ret

# %rbx = its struct pollfd, %edi = the end of a pipe that we read
# Reading must never wait: with older kernels (seen from 5.14 to 6.8), a write
# from a bad address leaves an empty piece in the pipe. poll sees something, but
# there is nothing to read
watch_pipe:
    movl %edi, (%rbx)
    movl $POLLIN, 4(%rbx)
    movq $SYS_FCNTL, %rax
    movl $F_SETFL, %esi
    movl $O_NONBLOCK, %edx
    syscall
    ret

# Blocking wait. WUNTRACED: also report a stop when ptrace is unavailable
wait_exercise:
    movq $SYS_WAIT4, %rax
    movq %r12, %rdi
    leaq run_status(%rip), %rsi
    xorl %edx, %edx
    testq %r15, %r15
    jz .we_go
    movl $WUNTRACED, %edx
.we_go:
    xorl %r10d, %r10d
    syscall
    ret

# %esi = signal
kill_child:
    movq $SYS_KILL, %rax
    movq %r12, %rdi
    syscall
    ret

now_ms:
    movq $SYS_CLOCK_GETTIME, %rax
    movl $CLOCK_MONOTONIC, %edi
    leaq run_time(%rip), %rsi
    syscall
    movq run_time+8(%rip), %rax
    xorl %edx, %edx
    movl $1000000, %ecx
    divq %rcx
    imulq $1000, run_time(%rip), %rcx
    addq %rcx, %rax
    ret
