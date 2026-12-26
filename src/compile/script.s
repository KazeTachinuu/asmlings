.section .text

# Run a bash script and wait for it
# %rdi = script path, %rsi/%rdx/%rcx = arguments (0 ends the list early)
# Returns: 1 if the script succeeded, 0 otherwise
run_script:
    pushq %rbx
    leaq script_argv(%rip), %rbx
    leaq cmd_env(%rip), %rax
    movq %rax, (%rbx)
    leaq cmd_bash(%rip), %rax
    movq %rax, 8(%rbx)
    movq %rdi, 16(%rbx)
    movq %rsi, 24(%rbx)
    movq %rdx, 32(%rbx)
    movq %rcx, 40(%rbx)
    movq $0, 48(%rbx)

    movq $SYS_FORK, %rax
    syscall
    testq %rax, %rax
    js .script_failed
    jnz .script_wait

    movl $SIG_UNBLOCK, %edi
    call mask_resize
    leaq cmd_env(%rip), %rdi
    movq %rbx, %rsi
    movq saved_envp(%rip), %rdx
    movq $SYS_EXECVE, %rax
    syscall
    movq $SYS_EXIT, %rax
    movq $1, %rdi
    syscall

.script_wait:
    movq %rax, %rdi
    leaq run_status(%rip), %rsi
    xorl %edx, %edx
    xorl %r10d, %r10d
    movq $SYS_WAIT4, %rax
    syscall
    testq %rax, %rax
    js .script_failed
    cmpl $0, run_status(%rip)
    jne .script_failed
    movl $1, %eax
    popq %rbx
    ret

.script_failed:
    xorl %eax, %eax
    popq %rbx
    ret
