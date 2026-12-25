.section .text

# Check command - check a specific exercise
# rdi = argc, rsi = argv
# Returns: exit status, 0 if the exercise passes
cmd_check:
    push rbx
    lea rdx, [rip + msg_check_usage]
    call exercise_from_args
    test rax, rax
    jz .chk_fail
    mov rbx, rax

    mov rdi, rbx
    call print_header_alone
    mov rdi, rbx
    call check_exercise
    mov edi, eax
    mov rsi, rbx
    call print_result
    call print_newline
    call remove_exe
    cmp byte ptr [rbx + MAX_PATH], STATE_PASSED
    jne .chk_fail
    xor eax, eax
    pop rbx
    ret
.chk_fail:
    mov eax, 1
    pop rbx
    ret
