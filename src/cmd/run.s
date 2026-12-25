.section .text

# Run command - execute an exercise directly in the terminal
# rdi = argc, rsi = argv
# Returns: exit status
cmd_run:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov r13, rsi
    lea rdx, [rip + msg_run_usage]
    call exercise_from_args
    test rax, rax
    jz .run_fail
    mov rbx, rax

    mov rdi, rbx
    call print_header_alone
    call print_newline

    # The expected file says whether gcc is needed, and gives the arguments
    mov rdi, rbx
    call load_expected_file
    call take_arguments
    mov rdi, rbx
    call compile_exercise
    test al, al
    jz .run_compile_failed

    cmp dword ptr [rip + test_args_count], 0
    je .run_go
    mov byte ptr [rip + test_has_input], 0      # stdin is the terminal here
    call print_how_it_ran
    call print_newline
.run_go:
    call create_test_file
    cmp qword ptr [rip + expected_in_len], 0
    je .run_start
    mov rax, SYS_IOCTL              # is a person typing?
    xor edi, edi
    mov esi, TCGETS
    lea rdx, [rip + term_raw]
    syscall
    test rax, rax
    js .run_start
    mov byte ptr [rip + has_rows], 0
    lea rdi, [rip + tip_input]
    call print_tip
    call print_newline
.run_start:
    xor edi, edi                    # interactive
    call run_exercise
    mov rbx, rax
    call cleanup_test_file
    call remove_exe
    cmp rbx, RUN_CRASHED
    je .run_crashed

    call print_newline
    lea rdi, [rip + lbl_exit_code]
    mov rsi, rbx
    call print_number_row
    call print_newline
    xor eax, eax
    jmp .run_return

.run_crashed:
    call print_newline
    call print_crash
    test rax, rax
    jz .run_fail
    mov byte ptr [rip + has_rows], 0
    mov rdi, rax
    call print_tip
    call print_newline
    jmp .run_fail
.run_compile_failed:
    lea rsi, [rip + msg_failed]
    call print_error
    call print_log
    call print_newline
    call remove_exe
.run_fail:
    mov eax, 1
.run_return:
    pop r13
    pop r12
    pop rbx
    ret

# "run calc 7 / 2": the learner's arguments replace those of the first case
# r12 = argc, r13 = argv
take_arguments:
    lea rcx, [r12 - 3]
    test rcx, rcx
    jle .ta_done
    mov eax, 8                      # test_args_ptrs is full
    cmp rcx, rax
    cmovg rcx, rax
    mov [rip + test_args_count], ecx
    lea rsi, [r13 + 24]
    lea rdi, [rip + test_args_ptrs]
    rep movsq
.ta_done:
    ret
