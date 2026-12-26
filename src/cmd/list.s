.section .text

# asmlings list
# Returns: exit status
cmd_list:
    call load_exercises
    cmpq $0, exercise_count(%rip)
    je .cl_none
    call check_all
    call print_list
    call print_newline
    xorl %eax, %eax
    ret
.cl_none:
    leaq msg_no_exercises(%rip), %rdi
    call print_problem
    movl $1, %eax
    ret

# Print all exercises from their recorded states, then the progress
# In a terminal the list is laid out in columns so that it fits on one screen
print_list:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    call print_newline
    call print_title_line
    call print_rule
    call print_newline
    xorl %edi, %edi
    call next_unsolved
    movq %rax, %r15                 # where the learner is

    # %r13 = rows per column
    movq exercise_count(%rip), %r13
    cmpb $0, stdout_is_tty(%rip)
    je .pli_start
    movl $(3 * LIST_COLUMN), %edi
    movl $2, %esi
    call fit_width
    xorl %edx, %edx
    movl $LIST_COLUMN, %ecx
    divl %ecx
    movl $1, %ecx
    testl %eax, %eax
    cmovnz %eax, %ecx               # columns, from 1 to 3
    leaq -1(%r13, %rcx), %rax
    xorl %edx, %edx
    divq %rcx
    cmpq $LIST_ROWS_MIN, %rax
    movl $LIST_ROWS_MIN, %ecx
    cmovb %rcx, %rax
    movq %rax, %r13
.pli_start:
    xorl %r12d, %r12d               # row
.pli_row:
    cmpq %r13, %r12
    jge .pli_done
    cmpq exercise_count(%rip), %r12
    jge .pli_done
    movq %r12, %rbx                 # index: row, row + rows, row + 2*rows
    leaq msg_margin(%rip), %rdi
    call print_str
.pli_cell:
    movq %rbx, %rdi
    call get_exercise_ptr
    movq %rax, %r14

    leaq color_green(%rip), %rdi
    leaq symbol_check(%rip), %rsi
    cmpb $STATE_PASSED, MAX_PATH(%r14)
    je .pli_symbol
    leaq color_yellow(%rip), %rdi
    leaq symbol_current(%rip), %rsi
    cmpq %r15, %r14
    je .pli_symbol
    leaq style_dim(%rip), %rdi
    leaq symbol_todo(%rip), %rsi
.pli_symbol:
    call print_colored
    movq %r14, %rdi
    leaq msg_empty(%rip), %rsi
    call build_named_path           # the name alone, without ".s"
    call str_len_path
    movb $0, -2(%rax)
    movq %r14, %rdi
    call is_project
    leaq style_bold(%rip), %rdi     # a project stands out
    leaq msg_empty(%rip), %rcx
    testl %eax, %eax
    cmovz %rcx, %rdi
    leaq path_buf(%rip), %rsi
    call print_colored

    addq %r13, %rbx
    cmpq exercise_count(%rip), %rbx
    jge .pli_row_end
    leaq path_buf(%rip), %rdi
    movl $LIST_COLUMN, %esi
    call print_padding
    jmp .pli_cell
.pli_row_end:
    call print_newline
    incq %r12
    jmp .pli_row

.pli_done:
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret

# "asmlings   ━━━━──────────   5/48"
print_title_line:
    leaq msg_margin(%rip), %rdi
    call print_str
    leaq style_bold(%rip), %rdi
    leaq msg_app_name(%rip), %rsi
    call print_colored
    leaq msg_gap(%rip), %rdi
    call print_str
    jmp print_progress
