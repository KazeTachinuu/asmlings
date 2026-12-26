.section .text

# Show the registers, the variables and the stack of the exercise

# Print the non-zero registers of run_regs, and %rdi, as GDB does. rdi = title
# A program starts with all of them at zero, so these are the ones it used.
print_registers:
    push rbx
    push r12
    call print_section
    call print_registers_command
    lea rbx, [rip + reg_table]
.prg_loop:
    call next_register
    test rax, rax
    jz .prg_done
    mov r12, rax
    lea rdi, [rip + msg_indent]
    call print_str
    mov rdi, r12
    call print_str
    mov rdi, r12
    mov esi, GDB_NAME_WIDTH
    call print_padding
    mov rdi, [rbx - 8]
    lea rax, [rip + run_regs]
    mov r12, [rax + rdi]
    mov rdi, r12
    call format_hex
    push rax
    mov rdi, rax
    call print_str
    pop rdi
    mov esi, GDB_HEX_WIDTH
    call print_padding
    mov rdi, r12
    cmp qword ptr [rbx - 8], REG_RBP    # for GDB, always an address
    je .prg_hex
    call format_signed
    jmp .prg_value
.prg_hex:
    call format_hex
.prg_value:
    mov rdi, rax
    push rax
    call print_str
    pop rdi
    cmp qword ptr [rip + term_width], GDB_NOTE_FROM
    jl .prg_eol
    push rdi
    mov rdi, r12
    call name_address
    pop rdi
    test rax, rax
    jz .prg_eol
    push rax
    mov esi, GDB_VALUE_WIDTH
    call print_padding
    lea rdi, [rip + style_dim]
    pop rsi
    call print_colored
.prg_eol:
    call print_newline
    jmp .prg_loop
.prg_done:
    pop r12
    pop rbx
    ret

# The command that shows them in GDB, once GDB has been taught
print_registers_command:
    cmp byte ptr [rip + knows_gdb], 0
    je .prc_none
    push rbx
    lea rdi, [rip + discard_buffer]
    lea rsi, [rip + msg_gdb_registers]
    call str_copy
    lea rbx, [rip + reg_table]
.prc_loop:
    call next_register
    test rax, rax
    jz .prc_done
    push rax
    lea rdi, [rip + discard_buffer]
    lea rsi, [rip + msg_space]
    call str_append
    pop rsi
    lea rdi, [rip + discard_buffer]
    call str_append
    jmp .prc_loop
.prc_done:
    lea rdi, [rip + msg_indent]
    call print_str
    lea rdi, [rip + style_dim]
    call print_str
    lea rdi, [rip + discard_buffer]
    mov esi, 4
    call print_wrapped
    call print_reset
    call print_newline
    pop rbx
.prc_none:
    ret

# Find the next register to show. rbx = place in reg_table, updated
# Returns: its name, with its offset at rbx - 8. 0 at the end
next_register:
    mov rax, rbx
    cmp qword ptr [rbx], 0
    je .nr_none
    add rbx, 16
    mov rcx, [rax + 8]
    cmp ecx, REG_RDI                # the exit code: 0 is worth showing
    je .nr_done
    lea rdx, [rip + run_regs]
    cmp qword ptr [rdx + rcx], 0
    je next_register
.nr_done:
    ret
.nr_none:
    xor eax, eax
    ret

# Print the variables of .data, when there are some. rdi = title
print_variables:
    cmp qword ptr [rip + run_data_len], 0
    je .pv_none
    push rdi
    lea rsi, [rip + run_data]
    mov rdx, [rip + run_data_len]
    call write_log
    test eax, eax
    jz .pv_done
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

# Print what the exercise left on the stack, as GDB does. rdi = title
# With the C library, the stack is mostly not the learner's.
print_stack:
    cmp byte ptr [rip + test_use_gcc], 0
    jne .pst_none
    cmp qword ptr [rip + run_stack_count], 0
    je .pst_none
    push rdi
    lea rsi, [rip + run_stack]
    mov rdx, [rip + run_stack_count]
    mov ecx, STACK_MAX
    cmp rdx, rcx
    cmova rdx, rcx
    shl rdx, 3
    call write_log
    test eax, eax
    jz .pst_done
    mov rdi, [rip + run_stack_count]
    call format_number
    mov rcx, rax
    mov rdi, [rip + run_regs + REG_RSP]
    push rcx
    call format_hex
    pop rcx
    mov rdx, rax
    lea rdi, [rip + stack_script]
    lea rsi, [rip + tmp_exe]
    call run_script
    test eax, eax
    jz .pst_done
    mov rdi, [rsp]
    call print_section
    call print_log
.pst_done:
    pop rdi
.pst_none:
    ret

# Give bytes to a script, through the log. rsi = bytes, rdx = length
# Returns: 1 if it worked
write_log:
    push rsi
    push rdx
    mov rax, SYS_OPEN
    lea rdi, [rip + tmp_log]
    mov esi, O_WRONLY_CREAT_TRUNC
    mov edx, FILE_PERM_RW
    syscall
    pop rdx
    pop rsi
    test rax, rax
    js .wl_failed
    push rax
    mov rdi, rax
    mov rax, SYS_WRITE
    syscall
    pop rdi
    call close_fd
    mov eax, 1
    ret
.wl_failed:
    xor eax, eax
    ret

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
