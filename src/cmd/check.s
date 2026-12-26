.section .text

# Check command - check a specific exercise
# %rdi = argc, %rsi = argv
# Returns: exit status, 0 if the exercise passes
cmd_check:
    pushq %rbx
    leaq msg_check_usage(%rip), %rdx
    call exercise_from_args
    testq %rax, %rax
    jz .chk_fail
    movq %rax, %rbx

    movq %rbx, %rdi
    call print_header_alone
    movq %rbx, %rdi
    call check_exercise
    movl %eax, %edi
    movq %rbx, %rsi
    call print_result
    call print_newline
    call remove_exe
    cmpb $STATE_PASSED, MAX_PATH(%rbx)
    jne .chk_fail
    xorl %eax, %eax
    popq %rbx
    ret
.chk_fail:
    movl $1, %eax
    popq %rbx
    ret
