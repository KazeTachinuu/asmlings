.section .text

# Find exercise by number or name
# rdi = string (number like "5", or filename)
# Returns: exercise pointer or 0
find_exercise:
    push rbx
    mov rbx, rdi
    call find_exercise_by_num
    test rax, rax
    jnz .fe_done
    mov rdi, rbx
    call find_exercise_by_name
.fe_done:
    pop rbx
    ret

# Load the exercises and find the one given as argv[2]
# rdi = argc, rsi = argv, rdx = usage text
# Returns: exercise, or 0 after printing what is wrong
exercise_from_args:
    push rbx
    mov rbx, rsi
    cmp rdi, 3
    jge .efa_find
    mov rdi, rdx
    call print_str
    jmp .efa_none
.efa_find:
    call load_exercises
    cmp qword ptr [rip + exercise_count], 0
    lea rdi, [rip + msg_no_exercises]
    je .efa_error
    mov rdi, [rbx + 16]
    call find_exercise
    test rax, rax
    jnz .efa_done
    lea rdi, [rip + msg_not_found]
.efa_error:
    call print_problem
.efa_none:
    xor eax, eax
.efa_done:
    pop rbx
    ret

# Read the title of an exercise: it follows "# Exercise NN: " in the file
# rdi = exercise
# Returns: the title, or 0
load_title:
    call load_source
    lea rdi, [rip + source_buffer]
    lea rsi, [rip + marker_title]
    call str_find
    test rax, rax
    jz .lt_done
.lt_colon:
    inc rax
    mov cl, [rax]
    test cl, cl
    jz .lt_none
    cmp cl, 10
    je .lt_none
    cmp cl, ':'
    jne .lt_colon
    mov rdi, rax
    add rax, 2
.lt_end:
    inc rdi
    mov cl, [rdi]
    test cl, cl
    jz .lt_done
    cmp cl, 10
    jne .lt_end
    mov byte ptr [rdi], 0
.lt_done:
    ret
.lt_none:
    xor eax, eax
    ret

# Print the number, title and path of an exercise, then a rule
# rdi = exercise pointer
print_exercise_header:
    push rbx
    push r12
    mov rbx, rdi
    mov qword ptr [rip + path_row], 4

    call load_title                 # without one, only the path is shown
    test rax, rax
    jz .peh_path
    mov r12, rax
    inc qword ptr [rip + path_row]
    lea rdi, [rip + msg_margin]
    call print_str
    lea rdi, [rip + style_bold]
    mov rsi, r12
    call print_colored
    call print_newline
.peh_path:
    lea rdi, [rip + msg_margin]
    call print_str
    lea rdi, [rip + style_dim]
    mov rsi, rbx
    call print_colored
    mov rdi, rbx
    call str_len
    mov [rip + path_len], rax
    call print_newline
    call print_rule
    pop r12
    pop rbx
    ret

# Same, when it is the first thing printed by a command
print_header_alone:
    push rdi
    call print_newline
    pop rdi
    jmp print_exercise_header

# Print a problem that is not about an exercise. rdi = message
print_problem:
    push rdi
    call print_newline
    pop rdi
    mov rsi, rdi
    lea rdi, [rip + symbol_cross]
    lea rdx, [rip + color_red]
    jmp print_headline

# In watch mode, say what is going on under the header, until clear_status
# The header has saved the position of the cursor. rdi = message
show_status:
    cmp byte ptr [rip + show_status_on], 0
    je .shs_done
    push rdi
    lea rdi, [rip + clear_status]
    call print_str
    call print_newline
    lea rdi, [rip + msg_margin]
    call print_str
    lea rdi, [rip + color_yellow]
    pop rsi
    jmp print_colored
.shs_done:
    ret

# "exercises/06_add.s   checked in 92 ms". rdi = time
print_check_time:
    push rbx
    mov rbx, rdi
    mov rax, [rip + path_len]
    add rax, 25                     # margin, gap and text
    cmp rax, [rip + term_width]
    jg .pct_done
    lea rdi, [rip + cursor_save]
    call print_str
    lea rdi, [rip + cursor_csi]
    call print_str
    mov rdi, [rip + path_row]
    call print_number
    mov edi, ';'
    call print_char
    mov rdi, [rip + path_len]
    add rdi, 6
    call print_number
    mov edi, 'H'
    call print_char
    lea rdi, [rip + style_dim]
    call print_str
    lea rdi, [rip + msg_checked]
    call print_str
    mov rdi, rbx
    call print_number
    lea rdi, [rip + msg_ms]
    call print_str
    call print_reset
    lea rdi, [rip + cursor_restore]
    call print_str
.pct_done:
    pop rbx
    ret
