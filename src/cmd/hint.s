.section .text

# Hint command: hint [exercise] [level]
# %rdi = argc, %rsi = argv
# Returns: exit status
cmd_hint:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rdi, %rbx                 # argc
    movq %rsi, %r13                 # argv
    movl $1, %r12d                  # level

    cmpq $3, %rbx
    jl .hint_current
    call exercise_from_args
    testq %rax, %rax
    jz .hint_fail
    cmpq $4, %rbx
    jl .hint_show
    pushq %rax
    movq 24(%r13), %rdi
    call parse_decimal
    movl %eax, %r12d
    testl %eax, %eax
    movl $1, %ecx
    cmovz %ecx, %r12d
    popq %rax
    jmp .hint_show

.hint_current:
    call load_exercises
    call find_incomplete
    pushq %rax
    call remove_exe
    popq %rax
    testq %rax, %rax
    jz .hint_all_done

.hint_show:
    movq %rax, %rbx
    movq %rax, %rdi
    call print_header_alone
    movq %rbx, %rdi
    movq %r12, %rsi
    call print_hint
    pushq %rax
    call print_newline
    popq %rax
    testl %eax, %eax
    jz .hint_ok

    # "./asmlings hint 05 2"
    call print_rule
    leaq msg_margin(%rip), %rdi
    call print_str
    leaq msg_hint_more(%rip), %rdi
    call print_str
    movq %rbx, %rdi
    call get_filename_ptr
    movq %rax, %rdi
    call parse_decimal
    movl %eax, %edi
    call print_number
    movl $' ', %edi
    call print_char
    leaq 1(%r12), %rdi
    call print_number
    call print_newline
    jmp .hint_ok

.hint_all_done:
    call print_newline
    leaq symbol_check(%rip), %rdi
    leaq msg_no_hint(%rip), %rsi
    leaq color_green(%rip), %rdx
    call print_headline
.hint_ok:
    xorl %eax, %eax
    jmp .hint_exit
.hint_fail:
    movl $1, %eax
.hint_exit:
    popq %r13
    popq %r12
    popq %rbx
    ret
