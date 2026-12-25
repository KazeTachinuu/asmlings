.section .text

# Show the registers, the variables and the stack of the exercise

# Print the non-zero registers of run_regs, and %rdi. rdi = title
# A program starts with all of them at zero, so these are the ones it used.
print_registers:
    push rbx
    push r12
    push rdi                        # the title, until a register needs it
    lea rbx, [rip + reg_table]
.prg_loop:
    cmp qword ptr [rbx], 0
    je .prg_done
    mov rcx, [rbx + 8]
    lea rax, [rip + run_regs]
    mov r12, [rax + rcx]
    cmp ecx, REG_RDI                # the exit code: 0 is worth showing
    je .prg_show
    test r12, r12
    jz .prg_next
.prg_show:
    mov rdi, [rsp]
    mov qword ptr [rsp], 0
    test rdi, rdi
    jz .prg_row
    call print_section
.prg_row:
    mov rdi, rbx
    call start_row
    mov rdi, r12
    call print_both_bases
.prg_next:
    add rbx, 16
    jmp .prg_loop
.prg_done:
    pop rdi
    pop r12
    pop rbx
    ret

# Print the variables of .data, when there are some. rdi = title
print_variables:
    cmp qword ptr [rip + run_data_len], 0
    je .pv_none
    push rdi
    mov rax, SYS_OPEN
    lea rdi, [rip + tmp_log]
    mov esi, O_WRONLY_CREAT_TRUNC
    mov edx, FILE_PERM_RW
    syscall
    test rax, rax
    js .pv_done
    push rax
    mov rdi, rax
    mov rax, SYS_WRITE
    lea rsi, [rip + run_data]
    mov rdx, [rip + run_data_len]
    syscall
    pop rdi
    call close_fd
    mov rdi, [rip + run_data_address]
    call format_hex
    mov rdx, rax
    lea rdi, [rip + variables_script]
    lea rsi, [rip + tmp_exe]
    xor ecx, ecx
    call run_script
    test eax, eax
    jz .pv_done
    mov rdi, [rsp]
    call print_section
    call print_log
.pv_done:
    pop rdi
.pv_none:
    ret

# Print what the exercise left on the stack, the top first. rdi = title
# With the C library, the stack is mostly not the learner's.
print_stack:
    cmp byte ptr [rip + test_use_gcc], 0
    jne .pst_none
    cmp qword ptr [rip + run_stack_count], 0
    je .pst_none
    push rbx
    push r12
    push r13
    call print_section
    lea r12, [rip + stack_labels]
    xor ebx, ebx
.pst_row:
    mov rdi, r12
    call start_row
    lea rax, [rip + run_stack]
    mov r13, [rax + rbx*8]

    # An address in the page where the code starts was pushed by call
    mov rax, r13
    xor rax, [rip + run_start_rip]
    cmp rax, 4096
    jae .pst_number
    call has_functions
    test eax, eax
    lea rsi, [rip + msg_return_address]
    lea rcx, [rip + msg_code_address]
    cmovz rsi, rcx
    jmp .pst_address
.pst_number:
    mov rdi, r13
    call print_both_bases
    jmp .pst_next
.pst_address:
    mov rdi, r13
    call print_address
.pst_next:
    mov rdi, r12
    call str_len
    lea r12, [r12 + rax + 1]
    inc rbx
    cmp rbx, [rip + run_stack_count]
    jae .pst_done
    cmp rbx, STACK_MAX
    jb .pst_row
    lea rdi, [rip + msg_ellipsis]
    call start_row
    mov rdi, [rip + run_stack_count]
    sub rdi, STACK_MAX
    call print_number
    lea rdi, [rip + msg_more]
    call print_str
    call print_newline
.pst_done:
    pop r13
    pop r12
    pop rbx
.pst_none:
    ret

# End a row with a number, in decimal then in hexadecimal. rdi = number
# An address is only given in hexadecimal.
print_both_bases:
    call name_address
    mov rsi, rax
    test rax, rax
    jnz print_address
    push rdi
    call format_hex
    pop rdi
    push rax
    call format_signed
    mov rdi, rax
    pop rsi

# End a row with a value, and a note in grey. rdi = value, rsi = note
print_value:
    push rsi
    push rdi
    call print_str
    pop rdi
    mov esi, REG_VALUE_WIDTH
    call print_padding
    lea rdi, [rip + msg_gap]
    call print_str
    lea rdi, [rip + style_dim]
    pop rsi
    call print_colored
    jmp print_newline

# End a row with an address. rdi = address, rsi = what it is
print_address:
    push rsi
    call format_hex
    mov rdi, rax
    pop rsi
    jmp print_value

# Say where an address is. rdi = address, preserved
# Returns: a name, or 0 if it does not look like an address
name_address:
    lea rax, [rip + msg_stack_address]
    cmp rdi, [rip + run_regs + REG_RSP]
    jb .na_program
    mov rcx, [rip + run_start_rsp]
    sub rcx, rdi
    cmp rcx, STACK_LIMIT            # much too low: %rsp itself is wrong
    jg .na_program
    cmp rcx, -ARGUMENTS_SIZE
    jg .na_done
.na_program:
    # The code is in one page, the constants and the variables come after it
    mov rcx, [rip + run_start_rip]
    and rcx, -4096
    sub rcx, rdi
    neg rcx                         # distance from the start of the code
    lea rax, [rip + msg_code_address]
    cmp rcx, 4096
    jb .na_done
    lea rax, [rip + msg_data_address]
    cmp rcx, 8192
    jb .na_done
    mov rcx, rdi
    sub rcx, [rip + run_data_address]
    cmp rcx, [rip + run_data_size]
    jb .na_done
    xor eax, eax
.na_done:
    ret
