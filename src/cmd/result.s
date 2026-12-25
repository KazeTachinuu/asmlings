.section .text

# Explain the result of check_exercise: a headline, a table, and sometimes a tip
# rdi = state, rsi = exercise
print_result:
    push rbx
    push r12
    mov ebx, edi
    mov r12, rsi
    call print_newline
    mov byte ptr [rip + has_rows], 0
    lea rax, [rip + result_handlers]
    movsxd rcx, dword ptr [rax + rbx*4]
    add rax, rcx
    jmp rax

.section .rodata
.align 4
result_handlers:                    # indexed by STATE_
    .long .pr_not_answered - result_handlers
    .long .pr_passed - result_handlers
    .long .pr_failed - result_handlers
    .long .pr_wrong_exit - result_handlers
    .long .pr_wrong_output - result_handlers
    .long .pr_wrong_predict - result_handlers
    .long .pr_timeout - result_handlers
    .long .pr_wrong_stderr - result_handlers
    .long .pr_crashed - result_handlers
    .long .pr_wrong_file - result_handlers
    .long .pr_no_expected - result_handlers
    .long .pr_run_error - result_handlers
.section .text

.pr_passed:
    lea rdi, [rip + symbol_check]
    lea rsi, [rip + msg_passed]
    lea rdx, [rip + color_green]
    call print_headline
    # Point to the reference solution, if there is one
    mov rdi, r12
    lea rsi, [rip + solutions_dir]
    call build_named_path
    lea rdi, [rip + path_buf]
    lea rsi, [rip + discard_buffer]
    mov edx, 2
    call read_file
    test rax, rax
    jle .pr_done
    lea rdi, [rip + lbl_solution]
    call start_row
    lea rdi, [rip + path_buf]
    call print_str
    call print_newline
    jmp .pr_done

.pr_not_answered:
    lea rdi, [rip + symbol_waiting]
    lea rsi, [rip + msg_not_answered]
    lea rdx, [rip + color_yellow]
    call print_headline
    lea rdi, [rip + tip_answer]
    call print_tip
    jmp .pr_done

.pr_failed:
    lea rsi, [rip + msg_failed]
    call print_error
    call print_log
    jmp .pr_done

.pr_no_expected:
    lea rsi, [rip + msg_no_expected]
    call print_error
    jmp .pr_done

.pr_run_error:
    lea rsi, [rip + msg_run_error]
    call print_error
    jmp .pr_done

.pr_wrong_predict:
    lea rsi, [rip + msg_wrong_predict]
    call print_error
    lea rdi, [rip + lbl_got]
    mov rsi, [rip + last_prediction]
    call print_number_row
    jmp .pr_done

.pr_wrong_exit:
    lea rsi, [rip + msg_wrong_exit]
    call print_error
    call print_how_it_ran
    lea rdi, [rip + lbl_expected]
    mov rsi, [rip + last_exit_expected]
    call print_number_row
    lea rdi, [rip + lbl_got]
    mov rsi, [rip + last_exit_actual]
    call print_number_row
    call print_what_it_printed
    call print_failed_syscall
    cmp byte ptr [rip + test_use_gcc], 0
    jne .pr_done                    # libc has reused the registers by now
    cmp qword ptr [rip + run_has_regs], 0
    je .pr_done
    mov rdi, [rip + run_regs + REG_RDI]
    cmp rdi, 255
    jbe .pr_exit_regs
    call name_address
    lea rdi, [rip + tip_address]
    lea rcx, [rip + tip_exit_byte]
    test rax, rax
    cmovz rdi, rcx
    call print_tip
.pr_exit_regs:
    # The syscall instruction itself overwrote rax, rcx and r11
    mov rax, [rip + run_regs + REG_ORIG_RAX]
    mov [rip + run_regs + REG_RAX], rax
    mov qword ptr [rip + run_regs + REG_RCX], 0
    mov qword ptr [rip + run_regs + REG_R11], 0
    lea rdi, [rip + msg_regs_exit]
    call print_registers
    lea rdi, [rip + msg_data_exit]
    call print_variables
    lea rdi, [rip + msg_stack_exit]
    call print_stack
    jmp .pr_done

.pr_wrong_output:
    lea rsi, [rip + msg_wrong_output]
    call print_error
    call print_how_it_ran
    lea rdi, [rip + expected_output]
    mov rsi, [rip + expected_out_len]
    lea rdx, [rip + actual_output]
    mov rcx, [rip + actual_out_len]
    call print_difference
    call print_failed_syscall
    jmp .pr_done

.pr_wrong_stderr:
    lea rsi, [rip + msg_wrong_stderr]
    call print_error
    call print_how_it_ran
    lea rdi, [rip + expected_stderr]
    mov rsi, [rip + expected_err_len]
    lea rdx, [rip + actual_stderr]
    mov rcx, [rip + actual_err_len]
    call print_difference
    call print_failed_syscall
    jmp .pr_done

.pr_wrong_file:
    lea rsi, [rip + msg_wrong_file]
    call print_error
    lea rdi, [rip + lbl_file]
    call start_row
    lea rdi, [rip + verify_path]
    call print_str
    call print_newline
    mov rcx, [rip + verify_actual_len]
    test rcx, rcx
    js .pr_file_missing
    lea rdi, [rip + verify_content]
    mov rsi, [rip + verify_len]
    lea rdx, [rip + verify_actual]
    call print_difference
    call print_failed_syscall
    jmp .pr_done
.pr_file_missing:
    call print_failed_syscall
    lea rdi, [rip + tip_no_file]
    call print_tip
    jmp .pr_done

.pr_timeout:
    lea rsi, [rip + msg_timeout]
    call print_error
    call print_location
    call print_how_it_ran
    call print_what_it_printed
    lea rdi, [rip + tip_timeout]
    call print_tip
    jmp .pr_stop_regs

.pr_crashed:
    call print_crash                # headline, and its tip in rax
    mov rbx, rax
    call print_location
    test eax, eax
    jnz .pr_crash_details
    cmp qword ptr [rip + run_has_regs], 0
    je .pr_crash_details
    lea rbx, [rip + tip_outside]
.pr_crash_details:
    call print_how_it_ran
    call print_what_it_printed
    test rbx, rbx
    jz .pr_stop_regs
    mov rdi, rbx
    call print_tip
.pr_stop_regs:
    cmp qword ptr [rip + run_has_regs], 0
    je .pr_done
    lea rdi, [rip + msg_regs_stop]
    call print_registers
    lea rdi, [rip + msg_data_stop]
    call print_variables
    lea rdi, [rip + msg_stack_stop]
    call print_stack

.pr_done:
    pop r12
    pop rbx
    ret

# rdi = symbol, rsi = message, rdx = color
print_headline:
    push rsi
    push rdi
    push rdx
    lea rdi, [rip + msg_margin]
    call print_str
    pop rdi
    call print_str
    lea rdi, [rip + style_bold]
    call print_str
    pop rdi
    call print_str
    pop rdi
    call print_str
    call print_reset
    call print_newline
    jmp print_newline

# rsi = message
print_error:
    lea rdi, [rip + symbol_cross]
    lea rdx, [rip + color_red]
    jmp print_headline

# A sentence on its own, after a blank line. rdi = text
# The headline already leaves a blank line, so a result without a table must
# not add another: table rows set has_rows.
print_tip:
    push rdi
    cmp byte ptr [rip + has_rows], 0
    je .pt_print
    call print_newline
.pt_print:
    lea rdi, [rip + msg_indent]
    call print_str
    pop rdi
    mov esi, 4
    call print_wrapped
    jmp print_newline

# Start a row of the result table. rdi = label
start_row:
    mov byte ptr [rip + has_rows], 1
    mov esi, LABEL_WIDTH
    jmp print_label

# rdi = label, rsi = number
print_number_row:
    push rsi
    call start_row
    pop rdi
    call print_number
    jmp print_newline

# Print why the exercise was killed, from run_signal
# Returns: the tip to show, or 0
print_crash:
    push rbx
    mov rax, [rip + run_signal]
    lea rsi, [rip + msg_crashed_segv]
    lea rbx, [rip + tip_segv]
    mov rcx, [rip + run_start_rsp]
    sub rcx, [rip + run_regs + REG_RSP]
    lea rdx, [rip + tip_overflow]
    cmp rcx, OVERFLOW_SIZE
    cmovg rbx, rdx
    cmp eax, SIGSEGV
    je .pc_print
    cmp eax, SIGBUS
    je .pc_print
    lea rsi, [rip + msg_crashed_fpe]
    lea rbx, [rip + tip_fpe]
    cmp eax, SIGFPE
    je .pc_print
    lea rsi, [rip + msg_crashed_ill]
    lea rbx, [rip + tip_ill]
    cmp eax, SIGILL
    je .pc_print
    xor ebx, ebx
    lea rsi, [rip + msg_crashed_trap]
    cmp eax, SIGTRAP
    je .pc_print
    lea rsi, [rip + msg_interrupted]
    cmp eax, SIGINT
    je .pc_print
    lea rsi, [rip + msg_crashed_other]
.pc_print:
    call print_error
    mov rax, rbx
    pop rbx
    ret

# Print the source line the exercise stopped at
# Returns: 1 if it was inside the exercise, 0 otherwise
print_location:
    xor eax, eax
    cmp qword ptr [rip + run_has_regs], 0
    je .pl_done
    mov rdi, [rip + run_regs + REG_RIP]
    call format_hex
    mov rdx, rax
    lea rdi, [rip + where_script]
    lea rsi, [rip + tmp_exe]
    xor ecx, ecx
    call run_script
    test eax, eax
    jz .pl_done
    mov byte ptr [rip + has_rows], 1
    call print_log
    mov eax, 1
.pl_done:
    ret

# Show the arguments and stdin of the case, when it has some
print_how_it_ran:
    push rbx
    cmp dword ptr [rip + test_args_count], 0
    je .phr_stdin
    lea rdi, [rip + lbl_args]
    call start_row
    xor ebx, ebx
.phr_arg:
    lea rax, [rip + test_args_ptrs]
    mov rdi, [rax + rbx*8]
    call print_str
    mov edi, ' '
    call print_char
    inc ebx
    cmp ebx, [rip + test_args_count]
    jl .phr_arg
    call print_newline
.phr_stdin:
    cmp qword ptr [rip + expected_in_len], 0
    je .phr_done
    lea rdi, [rip + lbl_stdin]
    call start_row
    lea rdi, [rip + expected_input]
    mov rsi, [rip + expected_in_len]
    call print_quoted
.phr_done:
    pop rbx
    ret

print_what_it_printed:
    cmp qword ptr [rip + actual_out_len], 0
    je .pwp_done
    lea rdi, [rip + lbl_printed]
    call start_row
    lea rdi, [rip + actual_output]
    mov rsi, [rip + actual_out_len]
    jmp print_quoted
.pwp_done:
    ret

# rdi/rsi = expected text and length, rdx/rcx = actual text and length
print_difference:
    push rdx
    push rcx
    push rdi
    push rsi
    lea rdi, [rip + lbl_expected]
    call start_row
    pop rsi
    pop rdi
    call print_quoted
    lea rdi, [rip + lbl_got]
    call start_row
    pop rsi
    pop rdi
    jmp print_quoted

# Print the first system call that failed, as a row
print_failed_syscall:
    cmp qword ptr [rip + run_failed_error], 0
    je .pfs_none
    mov rdi, [rip + run_failed_syscall]
    lea rsi, [rip + syscall_names]
    call find_name
    test rax, rax
    jnz .pfs_label
    lea rdi, [rip + lbl_syscall]
    call start_row
    mov rdi, [rip + run_failed_syscall]
    call format_signed
    mov rdi, rax
    call print_str
    mov edi, ' '
    call print_char
    jmp .pfs_failed
.pfs_label:
    mov rdi, rax
    call start_row
.pfs_failed:
    lea rdi, [rip + msg_sys_failed]
    call print_str
    mov rdi, [rip + run_failed_error]
    lea rsi, [rip + error_names]
    call find_name
    mov rdi, rax
    test rax, rax
    jnz .pfs_error
    lea rdi, [rip + msg_sys_error]
    call print_str
    mov rdi, [rip + run_failed_error]
    call format_number
    mov rdi, rax
.pfs_error:
    call print_str
    jmp print_newline
.pfs_none:
    ret

# rdi = number, rsi = table of number, text, ended by -1
# Returns: the text, or 0
find_name:
    xor eax, eax
    cmp qword ptr [rsi], -1
    je .fnm_done
    cmp rdi, [rsi]
    lea rsi, [rsi + 16]
    jne find_name
    mov rax, [rsi - 8]
.fnm_done:
    ret
