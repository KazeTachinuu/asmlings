.section .text

# Run a bash script and wait for it
# %rdi = script path, %rsi/%rdx/%rcx = arguments (0 ends the list early)
# Returns: 1 if the script succeeded, 0 otherwise
run_script:
    movq %rcx, %r8                  # syscall overwrites %rcx
    movq $SYS_FORK, %rax
    syscall
    testq %rax, %rax
    js .ws_failed
    jz exec_script
    movq %rax, %rdi

# %rdi = pid of a script
# Returns: 1 if the script succeeded, 0 otherwise
wait_script:
    leaq run_status(%rip), %rsi
    xorl %edx, %edx
    xorl %r10d, %r10d
    movq $SYS_WAIT4, %rax
    syscall
    testq %rax, %rax
    js .ws_failed
    cmpl $0, run_status(%rip)
    jne .ws_failed
    movl $1, %eax
    ret
.ws_failed:
    xorl %eax, %eax
    ret

# Become a bash script: never returns
# %rdi = script path, %rsi/%rdx/%r8 = arguments (0 ends the list early)
exec_script:
    leaq script_argv(%rip), %rbx
    leaq cmd_env(%rip), %rax
    movq %rax, (%rbx)
    leaq cmd_bash(%rip), %rax
    movq %rax, 8(%rbx)
    movq %rdi, 16(%rbx)
    movq %rsi, 24(%rbx)
    movq %rdx, 32(%rbx)
    movq %r8, 40(%rbx)
    movq $0, 48(%rbx)
    movl $SIG_UNBLOCK, %edi
    call mask_resize
    leaq cmd_env(%rip), %rdi
    movq %rbx, %rsi
    movq saved_envp(%rip), %rdx
    movq $SYS_EXECVE, %rax
    syscall
    movq $SYS_EXIT, %rax
    movl $1, %edi
    syscall
