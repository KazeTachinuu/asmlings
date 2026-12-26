.section .text

# Find exercise by number or name
# %rdi = string (number like "5", or filename)
# Returns: exercise pointer or 0
find_exercise:
    pushq %rbx
    movq %rdi, %rbx
    call find_exercise_by_num
    testq %rax, %rax
    jnz .fe_done
    movq %rbx, %rdi
    call find_exercise_by_name
.fe_done:
    popq %rbx
    ret

# Load the exercises and find the one given as argv[2]
# %rdi = argc, %rsi = argv, %rdx = usage text
# Returns: exercise, or 0 after printing what is wrong
exercise_from_args:
    pushq %rbx
    movq %rsi, %rbx
    cmpq $3, %rdi
    jge .efa_find
    movq %rdx, %rdi
    call print_str
    jmp .efa_none
.efa_find:
    call load_exercises
    cmpq $0, exercise_count(%rip)
    leaq msg_no_exercises(%rip), %rdi
    je .efa_error
    movq 16(%rbx), %rdi
    call find_exercise
    testq %rax, %rax
    jnz .efa_done
    leaq msg_not_found(%rip), %rdi
.efa_error:
    call print_problem
.efa_none:
    xorl %eax, %eax
.efa_done:
    popq %rbx
    ret

# Read the title of an exercise: it follows "# Exercise NN: " in the file
# %rdi = exercise
# Returns: the title, or 0
load_title:
    call load_source
    leaq source_buffer(%rip), %rdi
    leaq marker_title(%rip), %rsi
    call str_find
    testq %rax, %rax
    jz .lt_done
.lt_colon:
    incq %rax
    movb (%rax), %cl
    testb %cl, %cl
    jz .lt_none
    cmpb $'\n', %cl
    je .lt_none
    cmpb $':', %cl
    jne .lt_colon
    movq %rax, %rdi
    addq $2, %rax
.lt_end:
    incq %rdi
    movb (%rdi), %cl
    testb %cl, %cl
    jz .lt_done
    cmpb $'\n', %cl
    jne .lt_end
    movb $0, (%rdi)
.lt_done:
    ret
.lt_none:
    xorl %eax, %eax
    ret

# Print the number, title and path of an exercise, then a rule
# %rdi = exercise pointer
print_exercise_header:
    pushq %rbx
    pushq %r12
    movq %rdi, %rbx
    movq $4, path_row(%rip)

    call load_title                 # without one, only the path is shown
    testq %rax, %rax
    jz .peh_path
    movq %rax, %r12
    incq path_row(%rip)
    leaq msg_margin(%rip), %rdi
    call print_str
    leaq style_bold(%rip), %rdi
    movq %r12, %rsi
    call print_colored
    call print_newline
.peh_path:
    leaq msg_margin(%rip), %rdi
    call print_str
    leaq style_dim(%rip), %rdi
    movq %rbx, %rsi
    call print_colored
    movq %rbx, %rdi
    call str_len
    movq %rax, path_len(%rip)
    call print_newline
    call print_rule
    popq %r12
    popq %rbx
    ret

# Same, when it is the first thing printed by a command
print_header_alone:
    pushq %rdi
    call print_newline
    popq %rdi
    jmp print_exercise_header

# Print a problem that is not about an exercise. %rdi = message
print_problem:
    pushq %rdi
    call print_newline
    popq %rdi
    movq %rdi, %rsi
    leaq symbol_cross(%rip), %rdi
    leaq color_red(%rip), %rdx
    jmp print_headline

# In watch mode, say what is going on under the header, until clear_status
# The header has saved the position of the cursor. %rdi = message
show_status:
    cmpb $0, show_status_on(%rip)
    je .shs_done
    pushq %rdi
    leaq clear_status(%rip), %rdi
    call print_str
    call print_newline
    leaq msg_margin(%rip), %rdi
    call print_str
    leaq color_yellow(%rip), %rdi
    popq %rsi
    jmp print_colored
.shs_done:
    ret

# "exercises/06_add.s   checked in 92 ms". %rdi = time
print_check_time:
    pushq %rbx
    movq %rdi, %rbx
    movq path_len(%rip), %rax
    addq $25, %rax                  # margin, gap and text
    cmpq term_width(%rip), %rax
    jg .pct_done
    leaq cursor_save(%rip), %rdi
    call print_str
    leaq cursor_csi(%rip), %rdi
    call print_str
    movq path_row(%rip), %rdi
    call print_number
    movl $';', %edi
    call print_char
    movq path_len(%rip), %rdi
    addq $6, %rdi
    call print_number
    movl $'H', %edi
    call print_char
    leaq style_dim(%rip), %rdi
    call print_str
    leaq msg_checked(%rip), %rdi
    call print_str
    movq %rbx, %rdi
    call print_number
    leaq msg_ms(%rip), %rdi
    call print_str
    call print_reset
    leaq cursor_restore(%rip), %rdi
    call print_str
.pct_done:
    popq %rbx
    ret
