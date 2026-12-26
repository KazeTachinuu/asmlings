.section .text

# Run command - execute an exercise directly in the terminal
# %rdi = argc, %rsi = argv
# Returns: exit status
cmd_run:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rdi, %r12
    movq %rsi, %r13
    leaq msg_run_usage(%rip), %rdx
    call exercise_from_args
    testq %rax, %rax
    jz .run_fail
    movq %rax, %rbx

    movq %rbx, %rdi
    call print_header_alone
    call print_newline

    # The expected file says whether gcc is needed, and gives the arguments
    movq %rbx, %rdi
    call load_expected_file
    call take_arguments
    movq %rbx, %rdi
    call compile_exercise
    testb %al, %al
    jz .run_compile_failed

    cmpl $0, test_args_count(%rip)
    je .run_go
    movb $0, test_has_input(%rip)               # stdin is the terminal here
    call print_how_it_ran
    call print_newline
.run_go:
    call create_test_file
    cmpq $0, expected_in_len(%rip)
    je .run_start
    movq $SYS_IOCTL, %rax           # is a person typing?
    xorl %edi, %edi
    movl $TCGETS, %esi
    leaq term_raw(%rip), %rdx
    syscall
    testq %rax, %rax
    js .run_start
    movb $0, has_rows(%rip)
    leaq tip_input(%rip), %rdi
    call print_tip
    call print_newline
.run_start:
    xorl %edi, %edi                 # interactive
    call run_exercise
    movq %rax, %rbx
    call cleanup_test_file
    call remove_exe
    cmpq $RUN_CRASHED, %rbx
    je .run_crashed

    call print_newline
    leaq lbl_exit_code(%rip), %rdi
    movq %rbx, %rsi
    call print_number_row
    call print_newline
    xorl %eax, %eax
    jmp .run_return

.run_crashed:
    call print_newline
    call print_crash
    testq %rax, %rax
    jz .run_fail
    movb $0, has_rows(%rip)
    movq %rax, %rdi
    call print_tip
    call print_newline
    jmp .run_fail
.run_compile_failed:
    leaq msg_failed(%rip), %rsi
    call print_error
    call print_log
    call print_newline
    call remove_exe
.run_fail:
    movl $1, %eax
.run_return:
    popq %r13
    popq %r12
    popq %rbx
    ret

# "run calc 7 / 2": the learner's arguments replace those of the first case
# %r12 = argc, %r13 = argv
take_arguments:
    leaq -3(%r12), %rcx
    testq %rcx, %rcx
    jle .ta_done
    movl $8, %eax                   # test_args_ptrs is full
    cmpq %rax, %rcx
    cmovg %rax, %rcx
    movl %ecx, test_args_count(%rip)
    leaq 24(%r13), %rsi
    leaq test_args_ptrs(%rip), %rdi
    rep movsq
.ta_done:
    ret
