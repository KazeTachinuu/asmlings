.section .text

# List command
# Returns: exit status
cmd_list:
    call load_exercises
    cmp qword ptr [rip + exercise_count], 0
    je .cl_none
    call check_all
    call print_list
    call print_newline
    xor eax, eax
    ret
.cl_none:
    lea rdi, [rip + msg_no_exercises]
    call print_problem
    mov eax, 1
    ret

# Print all exercises from their recorded states, then the progress
# In a terminal the list is laid out in columns so that it fits on one screen
print_list:
    push rbx
    push r12
    push r13
    push r14
    push r15
    call print_newline
    call print_title_line
    call print_rule
    call print_newline
    xor edi, edi
    call next_unsolved
    mov r15, rax                    # where the learner is

    # r13 = rows per column
    mov r13, [rip + exercise_count]
    cmp byte ptr [rip + stdout_is_tty], 0
    je .pli_start
    mov edi, 3 * LIST_COLUMN
    mov esi, 2
    call fit_width
    xor edx, edx
    mov ecx, LIST_COLUMN
    div ecx
    mov ecx, 1
    test eax, eax
    cmovnz ecx, eax                 # columns, from 1 to 3
    lea rax, [r13 + rcx - 1]
    xor edx, edx
    div rcx
    cmp rax, LIST_ROWS_MIN
    mov ecx, LIST_ROWS_MIN
    cmovb rax, rcx
    mov r13, rax
.pli_start:
    xor r12d, r12d                  # row
.pli_row:
    cmp r12, r13
    jge .pli_done
    cmp r12, [rip + exercise_count]
    jge .pli_done
    mov rbx, r12                    # index: row, row + rows, row + 2*rows
    lea rdi, [rip + msg_margin]
    call print_str
.pli_cell:
    mov rdi, rbx
    call get_exercise_ptr
    mov r14, rax

    lea rdi, [rip + color_green]
    lea rsi, [rip + symbol_check]
    cmp byte ptr [r14 + MAX_PATH], STATE_PASSED
    je .pli_symbol
    lea rdi, [rip + color_yellow]
    lea rsi, [rip + symbol_current]
    cmp r14, r15
    je .pli_symbol
    lea rdi, [rip + style_dim]
    lea rsi, [rip + symbol_todo]
.pli_symbol:
    call print_colored
    mov rdi, r14
    lea rsi, [rip + msg_empty]
    call build_named_path           # the name alone, without ".s"
    call str_len_path
    mov byte ptr [rax - 2], 0
    mov rdi, r14
    call is_project
    lea rdi, [rip + style_bold]     # a project stands out
    lea rcx, [rip + msg_empty]
    test eax, eax
    cmovz rdi, rcx
    lea rsi, [rip + path_buf]
    call print_colored

    add rbx, r13
    cmp rbx, [rip + exercise_count]
    jge .pli_row_end
    lea rdi, [rip + path_buf]
    mov esi, LIST_COLUMN
    call print_padding
    jmp .pli_cell
.pli_row_end:
    call print_newline
    inc r12
    jmp .pli_row

.pli_done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

# "asmlings   ━━━━──────────   5/48"
print_title_line:
    lea rdi, [rip + msg_margin]
    call print_str
    lea rdi, [rip + style_bold]
    lea rsi, [rip + msg_app_name]
    call print_colored
    lea rdi, [rip + msg_gap]
    call print_str
    jmp print_progress
