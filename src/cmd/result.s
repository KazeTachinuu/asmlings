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
    call find_question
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
    mov rdi, r12
    call is_project
    mov ebx, eax                    # the state is not needed anymore
    lea rdi, [rip + symbol_check]
    lea rsi, [rip + msg_passed]
    lea rdx, [rip + msg_project]
    test ebx, ebx
    cmovnz rsi, rdx
    lea rdx, [rip + color_green]
    call print_headline
    mov rdi, r12
    call keep_exe
    test eax, eax
    jz .pr_solution                 # a question: there is no program
    lea rdi, [rip + lbl_program]
    call start_row
    lea rdi, [rip + path_buf]
    call print_str
    call print_newline
.pr_solution:
    # Point to the reference solution, if there is one
    mov rdi, r12
    lea rsi, [rip + solutions_dir]
    call build_named_path
    lea rdi, [rip + path_buf]
    lea rsi, [rip + discard_buffer]
    mov edx, 2
    call read_file
    test rax, rax
    jle .pr_project
    lea rdi, [rip + lbl_solution]
    call start_row
    lea rdi, [rip + path_buf]
    call print_str
    call print_newline
.pr_project:
    mov edi, 'W'
    lea rsi, [rip + msg_why]
    call print_notes
    test ebx, ebx
    jz .pr_done
    lea rdi, [rip + tip_project]
    call print_tip
    jmp .pr_done

.pr_not_answered:
    lea rdi, [rip + symbol_waiting]
    lea rsi, [rip + msg_not_answered]
    lea rdx, [rip + color_yellow]
    call print_headline
    lea rdi, [rip + tip_answer]
    call print_tip
    mov byte ptr [rip + has_rows], 1
    jmp .pr_gdb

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
    jmp .pr_gdb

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
    cmp byte ptr [rip + test_use_gdb], 0
    jne .pr_gdb
    call print_what_it_printed
    call print_failed_syscall
    cmp byte ptr [rip + test_use_gcc], 0
    jne .pr_done                    # libc has reused the registers by now
    cmp qword ptr [rip + run_has_regs], 0
    je .pr_done
    mov rdi, [rip + run_regs + REG_RDI]
    cmp rdi, 255
    jbe .pr_exit_regs
    cmp qword ptr [rip + run_failed_error], 0
    jne .pr_exit_regs               # already explained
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
    cmp byte ptr [rip + test_use_gdb], 0
    jne .pr_gdb
    call print_failed_syscall
    mov rax, [rip + run_did_write]
    or rax, [rip + actual_out_len]
    jnz .pr_done
    cmp qword ptr [rip + run_has_regs], 0
    je .pr_done                     # its system calls were not seen
    cmp byte ptr [rip + test_use_gcc], 0
    jne .pr_done
    cmp byte ptr [rip + is_first_look], 0
    jne .pr_done
    lea rdi, [rip + tip_no_write]
    call print_tip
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
    cmp byte ptr [rip + test_use_gdb], 0
    jne .pr_gdb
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
    call print_what_it_printed
    call print_failed_syscall
    jmp .pr_done
.pr_file_missing:
    call print_what_it_printed
    call print_failed_syscall
    lea rdi, [rip + tip_wrong_name]
    lea rax, [rip + tip_no_file]
    cmp qword ptr [rip + run_failed_error], 0
    cmovne rdi, rax
    lea rax, [rip + tip_no_access]
    cmp qword ptr [rip + verify_actual_len], -13    # EACCES
    cmove rdi, rax
    call print_tip
    jmp .pr_done

.pr_timeout:
    lea rsi, [rip + msg_timeout]
    call print_error
    cmp byte ptr [rip + test_use_gdb], 0
    jne .pr_gdb
    call print_location
    call print_how_it_ran
    call print_what_it_printed
    call print_failed_syscall
    lea rdi, [rip + tip_timeout]
    call print_tip
    jmp .pr_stop_regs

.pr_crashed:
    call print_crash                # headline, and its tip in rax
    mov rbx, rax
    cmp byte ptr [rip + test_use_gdb], 0
    jne .pr_gdb
    call print_location
    test eax, eax
    jnz .pr_crash_details
    cmp qword ptr [rip + run_has_regs], 0
    je .pr_crash_details
    call has_functions
    lea rbx, [rip + tip_outside]
    lea rcx, [rip + tip_no_exit]
    test eax, eax
    cmovz rbx, rcx
    mov rax, [rip + run_regs + REG_RIP]
    lea rcx, [rip + tip_no_text]
    cmp rax, [rip + run_start_rip]  # not even one instruction
    cmove rbx, rcx
    cmp byte ptr [rip + test_use_gcc], 0
    je .pr_crash_details
    lea rbx, [rip + tip_in_c]
    mov qword ptr [rip + run_has_regs], 0   # they belong to the C library
.pr_crash_details:
    call print_how_it_ran
    call print_what_it_printed
    call print_failed_syscall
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
    jmp .pr_done

.pr_gdb:
    call print_question
    cmp byte ptr [rip + test_use_gdb], 0
    je .pr_done
    cmp byte ptr [rip + has_rows], 0
    je .pr_gdb_steps
    call print_newline
.pr_gdb_steps:
    mov rdi, r12
    call print_gdb_steps

.pr_done:
    call print_question
    pop r12
    pop rbx
    ret

# How to open an exercise in GDB, from gdb_steps. rdi = exercise
print_gdb_steps:
    push rbx
    push r12
    mov rbx, rdi
    call get_filename_ptr
    lea rsi, [rax + 3]              # its name, without the number
    lea rdi, [rip + path_buf]
    call str_copy
    call str_len_path
    mov byte ptr [rax - 2], 0       # and without ".s"
    lea r12, [rip + gdb_steps]
    lea rdi, [rip + discard_buffer]
.pgs_loop:
    mov al, [r12]
    inc r12
    mov rsi, rbx
    cmp al, 1
    je .pgs_insert
    lea rsi, [rip + path_buf]
    cmp al, 2
    je .pgs_insert
    cmp al, 3
    je .pgs_question
    cmp al, 4
    je .pgs_arguments
    lea rsi, [rip + name_gdb]
    lea rcx, [rip + cmd_gdb]
    lea rdx, [rip + name_strace]
    cmp byte ptr [rip + test_use_gdb], 2
    cmove rsi, rdx
    cmove rcx, rdx
    cmp al, 5
    je .pgs_insert
    mov rsi, rcx
    cmp al, 6
    je .pgs_insert
.pgs_store:
    mov [rdi], al
    inc rdi
    test al, al
    jnz .pgs_loop
    lea rdi, [rip + discard_buffer]
    xor esi, esi
    call render_text
    pop r12
    pop rbx
    ret
.pgs_question:
    cmp byte ptr [rip + test_is_predict], 0
    je .pgs_loop
    xor eax, eax
    jmp .pgs_store
.pgs_arguments:
    xor ecx, ecx
.pgs_argument:
    cmp ecx, [rip + test_args_count]
    jge .pgs_loop
    mov byte ptr [rdi], ' '
    inc rdi
    lea rsi, [rip + test_args_ptrs]
    mov rsi, [rsi + rcx*8]
    inc ecx
.pgs_letter:
    mov al, [rsi]
    test al, al
    jz .pgs_argument
    mov [rdi], al
    inc rsi
    inc rdi
    jmp .pgs_letter
.pgs_insert:
    mov al, [rsi]
    test al, al
    jz .pgs_loop
    mov [rdi], al
    inc rsi
    inc rdi
    jmp .pgs_insert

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
    cmp byte ptr [rip + is_first_look], 0
    jne print_first_look
    lea rdi, [rip + symbol_cross]
    lea rdx, [rip + color_red]
    jmp print_headline

# The learner has only opened the exercise: say what it does now, but not as a
# mistake. rsi = message
print_first_look:
    push rsi
    lea rdi, [rip + symbol_waiting]
    lea rsi, [rip + msg_your_turn]
    lea rdx, [rip + color_yellow]
    call print_headline
    lea rdi, [rip + lbl_now]
    call start_row
    pop rdi
    call print_str
    jmp print_newline

# Does the exercise use functions or the stack? They are taught late, so a
# message should not name them before.
# Returns: not 0 if it does
has_functions:
    lea rdi, [rip + source_buffer]
    lea rsi, [rip + code_call]
    call str_find
    test rax, rax
    jnz .hf_done
    lea rdi, [rip + source_buffer]
    lea rsi, [rip + code_push]
    call str_find
    test rax, rax
.hf_done:
    setnz al
    movzx eax, al
    ret

# Is this exercise a project? Its title says so. rdi = exercise
# Returns: 1 or 0, and the title in rdx
is_project:
    call load_title
    mov rdx, rax
    test rax, rax
    jz .ip_done
    mov rcx, [rax]
    xor eax, eax
    cmp rcx, [rip + project_prefix]
    sete al
.ip_done:
    ret

# A sentence on its own, after a blank line. rdi = text
# The headline already leaves a blank line, so a result without a table must
# not add another: table rows set has_rows.
print_tip:
    cmp byte ptr [rip + has_question], 0
    jne .pt_none                    # it would give the answer away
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
    mov byte ptr [rip + has_rows], 1
    jmp print_newline
.pt_none:
    ret

# Is there a question about this mistake? The key is the exit code, or a word
# ebx = state. Sets question_key and has_question
find_question:
    mov byte ptr [rip + has_question], 0
    lea rsi, [rip + key_crash]
    cmp ebx, STATE_CRASHED
    je .fq_copy
    lea rsi, [rip + key_loop]
    cmp ebx, STATE_TIMEOUT
    je .fq_copy
    cmp ebx, STATE_WRONG_OUTPUT
    jne .fq_exit
    lea rsi, [rip + key_output]
    lea rax, [rip + key_nothing]
    cmp qword ptr [rip + actual_out_len], 0
    cmove rsi, rax
    jmp .fq_copy
.fq_exit:
    cmp ebx, STATE_WRONG_EXIT
    jne .fq_none
    mov rdi, [rip + last_exit_actual]
    call format_number
    mov rsi, rax
.fq_copy:
    lea rdi, [rip + question_key]
    call str_copy
    lea rdi, [rip + expected_buffer]
.fq_line:
    mov esi, 'Q'
    call next_note
    test rax, rax
    jnz .fq_found
    # No question for this exit code: is there one for any of them?
    cmp ebx, STATE_WRONG_EXIT
    jne .fq_none
    lea rdi, [rip + question_key]
    lea rsi, [rip + key_exit]
    call str_copy
    lea rdi, [rip + expected_buffer]
    mov esi, 'Q'
    call next_note
    test rax, rax
    jz .fq_none
.fq_found:
    mov byte ptr [rip + has_question], 1
.fq_none:
    ret

# Find the next line "Q key:text" for this mistake, or "W text"
# rdi = place in expected_buffer, sil = letter
# Returns: the text, or 0
next_note:
    mov al, [rdi]
    test al, al
    jz .nn_none
    cmp al, sil
    jne .nn_skip
    cmp byte ptr [rdi + 1], ' '
    jne .nn_skip
    lea rax, [rdi + 2]
    cmp sil, 'Q'
    jne .nn_done
    lea rcx, [rip + question_key]
.nn_key:
    mov dl, [rcx]
    test dl, dl
    jz .nn_colon
    cmp dl, [rax]
    jne .nn_skip
    inc rcx
    inc rax
    jmp .nn_key
.nn_colon:
    cmp byte ptr [rax], ':'
    jne .nn_skip
    inc rax
.nn_done:
    ret
.nn_skip:
    mov al, [rdi]
    test al, al
    jz .nn_none
    inc rdi
    cmp al, 10
    jne .nn_skip
    jmp next_note
.nn_none:
    xor eax, eax
    ret

# Print the question about this mistake, once
print_question:
    cmp byte ptr [rip + has_question], 0
    je .pn_none
    mov byte ptr [rip + has_question], 0
    mov edi, 'Q'
    lea rsi, [rip + msg_question]

# Print every line of a kind, under a title. dil = Q or W, rsi = title
print_notes:
    push rbx
    push r12
    push r13
    mov r12, rsi
    mov r13d, edi
    lea rdi, [rip + expected_buffer]
.pn_line:
    mov esi, r13d
    call next_note
    test rax, rax
    jz .pn_done
    mov rbx, rax
    test r12, r12                   # the title, before the first line
    jz .pn_text
    mov rdi, r12
    xor r12d, r12d
    call print_section
.pn_text:
    mov rdi, rbx                    # cut the line, and put it back
.pn_end:
    mov al, [rdi]
    test al, al
    jz .pn_print
    cmp al, 10
    je .pn_print
    inc rdi
    jmp .pn_end
.pn_print:
    push rax
    push rdi
    mov byte ptr [rdi], 0
    lea rdi, [rip + msg_indent]
    call print_str
    mov rdi, rbx
    mov esi, 4
    call print_wrapped
    call print_newline
    pop rdi
    pop rax
    mov [rdi], al
    jmp .pn_line
.pn_done:
    pop r13
    pop r12
    pop rbx
.pn_none:
    ret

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
    lea rdx, [rip + tip_lost_stack]
    cmp rcx, STACK_LIMIT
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
    cmp byte ptr [rip + test_has_input], 0
    je .phr_done
    lea rdi, [rip + lbl_stdin]
    call start_row
    lea rdi, [rip + expected_input]
    mov rsi, [rip + expected_in_len]
    call print_quoted_short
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
    jmp print_quoted_short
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
    lea rdi, [rip + msg_sys_unknown]
    call print_str
    jmp print_newline
.pfs_label:
    mov rdi, rax
    call start_row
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
