.section .text

# Hint command: hint [exercise] [level]
# rdi = argc, rsi = argv
# Returns: exit status
cmd_hint:
    push rbx
    push r12
    push r13
    mov rbx, rdi                    # argc
    mov r13, rsi                    # argv
    mov r12d, 1                     # level

    cmp rbx, 3
    jl .hint_current
    call exercise_from_args
    test rax, rax
    jz .hint_fail
    cmp rbx, 4
    jl .hint_show
    push rax
    mov rdi, [r13 + 24]
    call parse_decimal
    mov r12d, eax
    test eax, eax
    mov ecx, 1
    cmovz r12d, ecx
    pop rax
    jmp .hint_show

.hint_current:
    call load_exercises
    call find_incomplete
    push rax
    call remove_exe
    pop rax
    test rax, rax
    jz .hint_all_done

.hint_show:
    mov rbx, rax
    mov rdi, rax
    call print_header_alone
    mov rdi, rbx
    mov rsi, r12
    call print_hint
    push rax
    call print_newline
    pop rax
    test eax, eax
    jz .hint_ok

    # "./asmlings hint 05 2"
    call print_rule
    lea rdi, [rip + msg_margin]
    call print_str
    lea rdi, [rip + msg_hint_more]
    call print_str
    mov rdi, rbx
    call get_filename_ptr
    mov rdi, rax
    call parse_decimal
    mov edi, eax
    call print_number
    mov edi, ' '
    call print_char
    lea rdi, [r12 + 1]
    call print_number
    call print_newline
    jmp .hint_ok

.hint_all_done:
    call print_newline
    lea rdi, [rip + symbol_check]
    lea rsi, [rip + msg_no_hint]
    lea rdx, [rip + color_green]
    call print_headline
.hint_ok:
    xor eax, eax
    jmp .hint_exit
.hint_fail:
    mov eax, 1
.hint_exit:
    pop r13
    pop r12
    pop rbx
    ret
