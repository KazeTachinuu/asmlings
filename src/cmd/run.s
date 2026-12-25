.section .text

# Run command - execute an exercise directly in the terminal
# rdi = argc, rsi = argv
# Returns: exit status
cmd_run:
    push rbx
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
    mov rdi, rbx
    call compile_exercise
    test al, al
    jz .run_compile_failed

    cmp dword ptr [rip + test_args_count], 0
    je .run_go
    push qword ptr [rip + expected_in_len]
    mov qword ptr [rip + expected_in_len], 0    # stdin is the terminal here
    call print_how_it_ran
    pop qword ptr [rip + expected_in_len]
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
    pop rbx
    ret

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
    pop rbx
    ret
