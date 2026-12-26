.section .text

# Show the registers, the variables and the stack of the exercise

# Print the non-zero registers of run_regs, and %rdi, as GDB does. %rdi = title
# A program starts with all of them at zero, so these are the ones it used.
print_registers:
    pushq %rbx
    pushq %r12
    call print_section
    call print_registers_command
    leaq reg_table(%rip), %rbx
.prg_loop:
    call next_register
    testq %rax, %rax
    jz .prg_done
    movq %rax, %r12
    leaq msg_indent(%rip), %rdi
    call print_str
    movq %r12, %rdi
    call print_str
    movq %r12, %rdi
    movl $GDB_NAME_WIDTH, %esi
    call print_padding
    movq -8(%rbx), %rdi
    leaq run_regs(%rip), %rax
    movq (%rax, %rdi), %r12
    movq %r12, %rdi
    call format_hex
    pushq %rax
    movq %rax, %rdi
    call print_str
    popq %rdi
    movl $GDB_HEX_WIDTH, %esi
    call print_padding
    movq %r12, %rdi
    cmpq $REG_RBP, -8(%rbx)             # for GDB, always an address
    je .prg_hex
    call format_signed
    jmp .prg_value
.prg_hex:
    call format_hex
.prg_value:
    movq %rax, %rdi
    pushq %rax
    call print_str
    popq %rdi
    cmpq $GDB_NOTE_FROM, term_width(%rip)
    jl .prg_eol
    pushq %rdi
    movq %r12, %rdi
    call name_address
    popq %rdi
    testq %rax, %rax
    jz .prg_eol
    pushq %rax
    movl $GDB_VALUE_WIDTH, %esi
    call print_padding
    leaq style_dim(%rip), %rdi
    popq %rsi
    call print_colored
.prg_eol:
    call print_newline
    jmp .prg_loop
.prg_done:
    popq %r12
    popq %rbx
    ret

# The command that shows them in GDB, once GDB has been taught
print_registers_command:
    cmpb $0, knows_gdb(%rip)
    je .prc_none
    pushq %rbx
    leaq discard_buffer(%rip), %rdi
    leaq msg_gdb_registers(%rip), %rsi
    call str_copy
    leaq reg_table(%rip), %rbx
.prc_loop:
    call next_register
    testq %rax, %rax
    jz .prc_done
    pushq %rax
    leaq discard_buffer(%rip), %rdi
    leaq msg_space(%rip), %rsi
    call str_append
    popq %rsi
    leaq discard_buffer(%rip), %rdi
    call str_append
    jmp .prc_loop
.prc_done:
    leaq msg_indent(%rip), %rdi
    call print_str
    leaq style_dim(%rip), %rdi
    call print_str
    leaq discard_buffer(%rip), %rdi
    movl $4, %esi
    call print_wrapped
    call print_reset
    call print_newline
    popq %rbx
.prc_none:
    ret

# Find the next register to show. %rbx = place in reg_table, updated
# Returns: its name, with its offset at %rbx - 8. 0 at the end
next_register:
    movq %rbx, %rax
    cmpq $0, (%rbx)
    je .nr_none
    addq $16, %rbx
    movq 8(%rax), %rcx
    cmpl $REG_RDI, %ecx             # the exit code: 0 is worth showing
    je .nr_done
    leaq run_regs(%rip), %rdx
    cmpq $0, (%rdx, %rcx)
    je next_register
.nr_done:
    ret
.nr_none:
    xorl %eax, %eax
    ret

# Print the variables of .data, when there are some. %rdi = title
print_variables:
    cmpq $0, run_data_len(%rip)
    je .pv_none
    pushq %rdi
    leaq run_data(%rip), %rsi
    movq run_data_len(%rip), %rdx
    call write_log
    testl %eax, %eax
    jz .pv_done
    movq run_data_address(%rip), %rdi
    call format_hex
    movq %rax, %rdx
    leaq variables_script(%rip), %rdi
    leaq tmp_exe(%rip), %rsi
    xorl %ecx, %ecx
    call run_script
    testl %eax, %eax
    jz .pv_done
    movq (%rsp), %rdi
    call print_section
    call print_log
.pv_done:
    popq %rdi
.pv_none:
    ret

# Print what the exercise left on the stack, as GDB does. %rdi = title
# With the C library, the stack is mostly not the learner's.
print_stack:
    cmpb $0, test_use_gcc(%rip)
    jne .pst_none
    cmpq $0, run_stack_count(%rip)
    je .pst_none
    pushq %rdi
    leaq run_stack(%rip), %rsi
    movq run_stack_count(%rip), %rdx
    movl $STACK_MAX, %ecx
    cmpq %rcx, %rdx
    cmova %rcx, %rdx
    shlq $3, %rdx
    call write_log
    testl %eax, %eax
    jz .pst_done
    movq run_stack_count(%rip), %rdi
    call format_number
    movq %rax, %rcx
    movq run_regs+REG_RSP(%rip), %rdi
    pushq %rcx
    call format_hex
    popq %rcx
    movq %rax, %rdx
    leaq stack_script(%rip), %rdi
    leaq tmp_exe(%rip), %rsi
    call run_script
    testl %eax, %eax
    jz .pst_done
    movq (%rsp), %rdi
    call print_section
    call print_log
.pst_done:
    popq %rdi
.pst_none:
    ret

# Give bytes to a script, through the log. %rsi = bytes, %rdx = length
# Returns: 1 if it worked
write_log:
    pushq %rsi
    pushq %rdx
    movq $SYS_OPEN, %rax
    leaq tmp_log(%rip), %rdi
    movl $O_WRONLY_CREAT_TRUNC, %esi
    movl $FILE_PERM_RW, %edx
    syscall
    popq %rdx
    popq %rsi
    testq %rax, %rax
    js .wl_failed
    pushq %rax
    movq %rax, %rdi
    movq $SYS_WRITE, %rax
    syscall
    popq %rdi
    call close_fd
    movl $1, %eax
    ret
.wl_failed:
    xorl %eax, %eax
    ret

# Say where an address is. %rdi = address, preserved
# Returns: a name, or 0 if it does not look like an address
name_address:
    leaq msg_stack_address(%rip), %rax
    cmpq run_regs+REG_RSP(%rip), %rdi
    jb .na_program
    movq run_start_rsp(%rip), %rcx
    subq %rdi, %rcx
    cmpq $STACK_LIMIT, %rcx         # much too low: %rsp itself is wrong
    jg .na_program
    cmpq $-ARGUMENTS_SIZE, %rcx
    jg .na_done
.na_program:
    # The code is in one page, the constants and the variables come after it
    movq run_start_rip(%rip), %rcx
    andq $-4096, %rcx
    subq %rdi, %rcx
    negq %rcx                       # distance from the start of the code
    leaq msg_code_address(%rip), %rax
    cmpq $4096, %rcx
    jb .na_done
    leaq msg_data_address(%rip), %rax
    cmpq $8192, %rcx
    jb .na_done
    movq %rdi, %rcx
    subq run_data_address(%rip), %rcx
    cmpq run_data_size(%rip), %rcx
    jb .na_done
    xorl %eax, %eax
.na_done:
    ret
