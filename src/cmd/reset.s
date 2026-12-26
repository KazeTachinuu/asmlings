.section .text

# Reset command - restore the original version of an exercise
# %rdi = argc, %rsi = argv
# Returns: exit status
cmd_reset:
    pushq %rbx
    leaq msg_reset_usage(%rip), %rdx
    call exercise_from_args
    movq %rax, %rsi
    testq %rax, %rax
    jz .rst_done
    leaq reset_script(%rip), %rdi
    xorl %edx, %edx
    call run_script
.rst_done:
    xorl $1, %eax                   # success 1 -> status 0
    popq %rbx
    ret
