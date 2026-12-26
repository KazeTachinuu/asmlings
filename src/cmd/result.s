.section .text

# Explain the result of check_exercise: a headline, a table, and sometimes a tip
# %rdi = state, %rsi = exercise
print_result:
    pushq %rbx
    pushq %r12
    movl %edi, %ebx
    movq %rsi, %r12
    call print_newline
    movb $0, has_rows(%rip)
    call find_question
    leaq result_handlers(%rip), %rax
    movslq (%rax, %rbx, 4), %rcx
    addq %rcx, %rax
    jmp *%rax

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
    movq %r12, %rdi
    call is_project
    movl %eax, %ebx                 # the state is not needed anymore
    leaq symbol_check(%rip), %rdi
    leaq msg_passed(%rip), %rsi
    leaq msg_project(%rip), %rdx
    testl %ebx, %ebx
    cmovnz %rdx, %rsi
    leaq color_green(%rip), %rdx
    call print_headline
    movq %r12, %rdi
    call keep_exe
    testl %eax, %eax
    jz .pr_solution                 # a question: there is no program
    leaq lbl_program(%rip), %rdi
    call start_row
    leaq path_buf(%rip), %rdi
    call print_str
    call print_newline
.pr_solution:
    # Point to the reference solution, if there is one
    movq %r12, %rdi
    leaq solutions_dir(%rip), %rsi
    call build_named_path
    leaq path_buf(%rip), %rdi
    leaq discard_buffer(%rip), %rsi
    movl $2, %edx
    call read_file
    testq %rax, %rax
    jle .pr_project
    leaq lbl_solution(%rip), %rdi
    call start_row
    leaq path_buf(%rip), %rdi
    call print_str
    call print_newline
.pr_project:
    movl $'W', %edi
    leaq msg_why(%rip), %rsi
    call print_notes
    testl %ebx, %ebx
    jz .pr_done
    leaq tip_project(%rip), %rdi
    call print_tip
    jmp .pr_done

.pr_not_answered:
    leaq symbol_waiting(%rip), %rdi
    leaq msg_not_answered(%rip), %rsi
    leaq color_yellow(%rip), %rdx
    call print_headline
    leaq tip_answer(%rip), %rdi
    call print_tip
    movb $1, has_rows(%rip)
    jmp .pr_gdb

.pr_failed:
    leaq msg_failed(%rip), %rsi
    call print_error
    call print_log
    jmp .pr_done

.pr_no_expected:
    leaq msg_no_expected(%rip), %rsi
    call print_error
    jmp .pr_done

.pr_run_error:
    leaq msg_run_error(%rip), %rsi
    call print_error
    jmp .pr_done

.pr_wrong_predict:
    leaq msg_wrong_predict(%rip), %rsi
    call print_error
    leaq lbl_got(%rip), %rdi
    movq last_prediction(%rip), %rsi
    call print_number_row
    jmp .pr_gdb

.pr_wrong_exit:
    leaq msg_wrong_exit(%rip), %rsi
    call print_error
    call print_how_it_ran
    leaq lbl_expected(%rip), %rdi
    movq last_exit_expected(%rip), %rsi
    call print_number_row
    leaq lbl_got(%rip), %rdi
    movq last_exit_actual(%rip), %rsi
    call print_number_row
    cmpb $0, test_use_gdb(%rip)
    jne .pr_gdb
    call print_what_it_printed
    call print_failed_syscall
    cmpb $0, test_use_gcc(%rip)
    jne .pr_done                    # libc has reused the registers by now
    cmpq $0, run_has_regs(%rip)
    je .pr_done
    movq run_regs+REG_RDI(%rip), %rdi
    cmpq $255, %rdi
    jbe .pr_exit_regs
    cmpq $0, run_failed_error(%rip)
    jne .pr_exit_regs               # already explained
    call name_address
    leaq tip_address(%rip), %rdi
    leaq tip_exit_byte(%rip), %rcx
    testq %rax, %rax
    cmovz %rcx, %rdi
    call print_tip
.pr_exit_regs:
    # The syscall instruction itself overwrote %rax, %rcx and %r11
    movq run_regs+REG_ORIG_RAX(%rip), %rax
    movq %rax, run_regs+REG_RAX(%rip)
    movq $0, run_regs+REG_RCX(%rip)
    movq $0, run_regs+REG_R11(%rip)
    leaq msg_regs_exit(%rip), %rdi
    call print_registers
    leaq msg_data_exit(%rip), %rdi
    call print_variables
    leaq msg_stack_exit(%rip), %rdi
    call print_stack
    jmp .pr_done

.pr_wrong_output:
    leaq msg_wrong_output(%rip), %rsi
    call print_error
    call print_how_it_ran
    leaq expected_output(%rip), %rdi
    movq expected_out_len(%rip), %rsi
    leaq actual_output(%rip), %rdx
    movq actual_out_len(%rip), %rcx
    call print_difference
    cmpb $0, test_use_gdb(%rip)
    jne .pr_gdb
    call print_failed_syscall
    movq run_did_write(%rip), %rax
    orq actual_out_len(%rip), %rax
    jnz .pr_done
    cmpq $0, run_has_regs(%rip)
    je .pr_done                     # its system calls were not seen
    cmpb $0, test_use_gcc(%rip)
    jne .pr_done
    cmpb $0, is_first_look(%rip)
    jne .pr_done
    leaq tip_no_write(%rip), %rdi
    call print_tip
    jmp .pr_done

.pr_wrong_stderr:
    leaq msg_wrong_stderr(%rip), %rsi
    call print_error
    call print_how_it_ran
    leaq expected_stderr(%rip), %rdi
    movq expected_err_len(%rip), %rsi
    leaq actual_stderr(%rip), %rdx
    movq actual_err_len(%rip), %rcx
    call print_difference
    cmpb $0, test_use_gdb(%rip)
    jne .pr_gdb
    call print_failed_syscall
    jmp .pr_done

.pr_wrong_file:
    leaq msg_wrong_file(%rip), %rsi
    call print_error
    leaq lbl_file(%rip), %rdi
    call start_row
    leaq verify_path(%rip), %rdi
    call print_str
    call print_newline
    movq verify_actual_len(%rip), %rcx
    testq %rcx, %rcx
    js .pr_file_missing
    leaq verify_content(%rip), %rdi
    movq verify_len(%rip), %rsi
    leaq verify_actual(%rip), %rdx
    call print_difference
    call print_what_it_printed
    call print_failed_syscall
    jmp .pr_done
.pr_file_missing:
    call print_what_it_printed
    call print_failed_syscall
    leaq tip_wrong_name(%rip), %rdi
    leaq tip_no_file(%rip), %rax
    cmpq $0, run_failed_error(%rip)
    cmovne %rax, %rdi
    leaq tip_no_access(%rip), %rax
    cmpq $-13, verify_actual_len(%rip)              # EACCES
    cmove %rax, %rdi
    call print_tip
    jmp .pr_done

.pr_timeout:
    leaq msg_timeout(%rip), %rsi
    call print_error
    cmpb $0, test_use_gdb(%rip)
    jne .pr_gdb
    call print_location
    call print_how_it_ran
    call print_what_it_printed
    call print_failed_syscall
    leaq tip_timeout(%rip), %rdi
    call print_tip
    jmp .pr_stop_regs

.pr_crashed:
    call print_crash                # headline, and its tip in %rax
    movq %rax, %rbx
    cmpb $0, test_use_gdb(%rip)
    jne .pr_gdb
    call print_location
    testl %eax, %eax
    jnz .pr_crash_details
    cmpq $0, run_has_regs(%rip)
    je .pr_crash_details
    call has_functions
    leaq tip_outside(%rip), %rbx
    leaq tip_no_exit(%rip), %rcx
    testl %eax, %eax
    cmovz %rcx, %rbx
    movq run_regs+REG_RIP(%rip), %rax
    leaq tip_no_text(%rip), %rcx
    cmpq run_start_rip(%rip), %rax  # not even one instruction
    cmove %rcx, %rbx
    cmpb $0, test_use_gcc(%rip)
    je .pr_crash_details
    leaq tip_in_c(%rip), %rbx
    movq $0, run_has_regs(%rip)             # they belong to the C library
.pr_crash_details:
    call print_how_it_ran
    call print_what_it_printed
    call print_failed_syscall
    testq %rbx, %rbx
    jz .pr_stop_regs
    movq %rbx, %rdi
    call print_tip
.pr_stop_regs:
    cmpq $0, run_has_regs(%rip)
    je .pr_done
    leaq msg_regs_stop(%rip), %rdi
    call print_registers
    leaq msg_data_stop(%rip), %rdi
    call print_variables
    leaq msg_stack_stop(%rip), %rdi
    call print_stack
    jmp .pr_done

.pr_gdb:
    call print_question
    cmpb $0, test_use_gdb(%rip)
    je .pr_done
    cmpb $0, has_rows(%rip)
    je .pr_gdb_steps
    call print_newline
.pr_gdb_steps:
    movq %r12, %rdi
    call print_gdb_steps

.pr_done:
    call print_question
    popq %r12
    popq %rbx
    ret

# How to open an exercise in GDB, from gdb_steps. %rdi = exercise
print_gdb_steps:
    pushq %rbx
    pushq %r12
    movq %rdi, %rbx
    call get_filename_ptr
    leaq 3(%rax), %rsi              # its name, without the number
    leaq path_buf(%rip), %rdi
    call str_copy
    call str_len_path
    movb $0, -2(%rax)               # and without ".s"
    leaq gdb_steps(%rip), %r12
    leaq discard_buffer(%rip), %rdi
.pgs_loop:
    movb (%r12), %al
    incq %r12
    movq %rbx, %rsi
    cmpb $1, %al
    je .pgs_insert
    leaq path_buf(%rip), %rsi
    cmpb $2, %al
    je .pgs_insert
    cmpb $3, %al
    je .pgs_question
    cmpb $4, %al
    je .pgs_arguments
    leaq name_gdb(%rip), %rsi
    leaq cmd_gdb(%rip), %rcx
    leaq name_strace(%rip), %rdx
    cmpb $2, test_use_gdb(%rip)
    cmove %rdx, %rsi
    cmove %rdx, %rcx
    cmpb $5, %al
    je .pgs_insert
    movq %rcx, %rsi
    cmpb $6, %al
    je .pgs_insert
.pgs_store:
    movb %al, (%rdi)
    incq %rdi
    testb %al, %al
    jnz .pgs_loop
    leaq discard_buffer(%rip), %rdi
    xorl %esi, %esi
    call render_text
    popq %r12
    popq %rbx
    ret
.pgs_question:
    cmpb $0, test_is_predict(%rip)
    je .pgs_loop
    xorl %eax, %eax
    jmp .pgs_store
.pgs_arguments:
    xorl %ecx, %ecx
.pgs_argument:
    cmpl test_args_count(%rip), %ecx
    jge .pgs_loop
    movb $' ', (%rdi)
    incq %rdi
    leaq test_args_ptrs(%rip), %rsi
    movq (%rsi, %rcx, 8), %rsi
    incl %ecx
.pgs_letter:
    movb (%rsi), %al
    testb %al, %al
    jz .pgs_argument
    movb %al, (%rdi)
    incq %rsi
    incq %rdi
    jmp .pgs_letter
.pgs_insert:
    movb (%rsi), %al
    testb %al, %al
    jz .pgs_loop
    movb %al, (%rdi)
    incq %rsi
    incq %rdi
    jmp .pgs_insert

# %rdi = symbol, %rsi = message, %rdx = color
print_headline:
    pushq %rsi
    pushq %rdi
    pushq %rdx
    leaq msg_margin(%rip), %rdi
    call print_str
    popq %rdi
    call print_str
    leaq style_bold(%rip), %rdi
    call print_str
    popq %rdi
    call print_str
    popq %rdi
    call print_str
    call print_reset
    call print_newline
    jmp print_newline

# %rsi = message
print_error:
    cmpb $0, is_first_look(%rip)
    jne print_first_look
    leaq symbol_cross(%rip), %rdi
    leaq color_red(%rip), %rdx
    jmp print_headline

# The learner has only opened the exercise: say what it does now, but not as a
# mistake. %rsi = message
print_first_look:
    pushq %rsi
    leaq symbol_waiting(%rip), %rdi
    leaq msg_your_turn(%rip), %rsi
    leaq color_yellow(%rip), %rdx
    call print_headline
    leaq lbl_now(%rip), %rdi
    call start_row
    popq %rdi
    call print_str
    jmp print_newline

# Does the exercise use functions or the stack? They are taught late, so a
# message should not name them before.
# Returns: not 0 if it does
has_functions:
    leaq source_buffer(%rip), %rdi
    leaq code_call(%rip), %rsi
    call str_find
    testq %rax, %rax
    jnz .hf_done
    leaq source_buffer(%rip), %rdi
    leaq code_push(%rip), %rsi
    call str_find
    testq %rax, %rax
.hf_done:
    setnz %al
    movzbl %al, %eax
    ret

# Is this exercise a project? Its title says so. %rdi = exercise
# Returns: 1 or 0, and the title in %rdx
is_project:
    call load_title
    movq %rax, %rdx
    testq %rax, %rax
    jz .ip_done
    movq (%rax), %rcx
    xorl %eax, %eax
    cmpq project_prefix(%rip), %rcx
    sete %al
.ip_done:
    ret

# A sentence on its own, after a blank line. %rdi = text
# The headline already leaves a blank line, so a result without a table must
# not add another: table rows set has_rows.
print_tip:
    cmpb $0, has_question(%rip)
    jne .pt_none                    # it would give the answer away
    pushq %rdi
    cmpb $0, has_rows(%rip)
    je .pt_print
    call print_newline
.pt_print:
    leaq msg_indent(%rip), %rdi
    call print_str
    popq %rdi
    movl $4, %esi
    call print_wrapped
    movb $1, has_rows(%rip)
    jmp print_newline
.pt_none:
    ret

# Is there a question about this mistake? The key is the exit code, or a word
# %ebx = state. Sets question_key and has_question
find_question:
    movb $0, has_question(%rip)
    leaq key_crash(%rip), %rsi
    cmpl $STATE_CRASHED, %ebx
    je .fq_copy
    leaq key_loop(%rip), %rsi
    cmpl $STATE_TIMEOUT, %ebx
    je .fq_copy
    cmpl $STATE_WRONG_OUTPUT, %ebx
    jne .fq_exit
    leaq key_output(%rip), %rsi
    leaq key_nothing(%rip), %rax
    cmpq $0, actual_out_len(%rip)
    cmove %rax, %rsi
    jmp .fq_copy
.fq_exit:
    cmpl $STATE_WRONG_EXIT, %ebx
    jne .fq_none
    movq last_exit_actual(%rip), %rdi
    call format_number
    movq %rax, %rsi
.fq_copy:
    leaq question_key(%rip), %rdi
    call str_copy
    leaq expected_buffer(%rip), %rdi
.fq_line:
    movl $'Q', %esi
    call next_note
    testq %rax, %rax
    jnz .fq_found
    # No question for this exit code: is there one for any of them?
    cmpl $STATE_WRONG_EXIT, %ebx
    jne .fq_none
    leaq question_key(%rip), %rdi
    leaq key_exit(%rip), %rsi
    call str_copy
    leaq expected_buffer(%rip), %rdi
    movl $'Q', %esi
    call next_note
    testq %rax, %rax
    jz .fq_none
.fq_found:
    movb $1, has_question(%rip)
.fq_none:
    ret

# Find the next line "Q key:text" for this mistake, or "W text"
# %rdi = place in expected_buffer, %sil = letter
# Returns: the text, or 0
next_note:
    movb (%rdi), %al
    testb %al, %al
    jz .nn_none
    cmpb %sil, %al
    jne .nn_skip
    cmpb $' ', 1(%rdi)
    jne .nn_skip
    leaq 2(%rdi), %rax
    cmpb $'Q', %sil
    jne .nn_done
    leaq question_key(%rip), %rcx
.nn_key:
    movb (%rcx), %dl
    testb %dl, %dl
    jz .nn_colon
    cmpb (%rax), %dl
    jne .nn_skip
    incq %rcx
    incq %rax
    jmp .nn_key
.nn_colon:
    cmpb $':', (%rax)
    jne .nn_skip
    incq %rax
.nn_done:
    ret
.nn_skip:
    movb (%rdi), %al
    testb %al, %al
    jz .nn_none
    incq %rdi
    cmpb $'\n', %al
    jne .nn_skip
    jmp next_note
.nn_none:
    xorl %eax, %eax
    ret

# Print the question about this mistake, once
print_question:
    cmpb $0, has_question(%rip)
    je .pn_none
    movb $0, has_question(%rip)
    movl $'Q', %edi
    leaq msg_question(%rip), %rsi

# Print every line of a kind, under a title. %dil = Q or W, %rsi = title
print_notes:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rsi, %r12
    movl %edi, %r13d
    leaq expected_buffer(%rip), %rdi
.pn_line:
    movl %r13d, %esi
    call next_note
    testq %rax, %rax
    jz .pn_done
    movq %rax, %rbx
    testq %r12, %r12                # the title, before the first line
    jz .pn_text
    movq %r12, %rdi
    xorl %r12d, %r12d
    call print_section
.pn_text:
    movq %rbx, %rdi                 # cut the line, and put it back
.pn_end:
    movb (%rdi), %al
    testb %al, %al
    jz .pn_print
    cmpb $'\n', %al
    je .pn_print
    incq %rdi
    jmp .pn_end
.pn_print:
    pushq %rax
    pushq %rdi
    movb $0, (%rdi)
    leaq msg_indent(%rip), %rdi
    call print_str
    movq %rbx, %rdi
    movl $4, %esi
    call print_wrapped
    call print_newline
    popq %rdi
    popq %rax
    movb %al, (%rdi)
    jmp .pn_line
.pn_done:
    popq %r13
    popq %r12
    popq %rbx
.pn_none:
    ret

# Start a row of the result table. %rdi = label
start_row:
    movb $1, has_rows(%rip)
    movl $LABEL_WIDTH, %esi
    jmp print_label

# %rdi = label, %rsi = number
print_number_row:
    pushq %rsi
    call start_row
    popq %rdi
    call print_number
    jmp print_newline

# Print why the exercise was killed, from run_signal
# Returns: the tip to show, or 0
print_crash:
    pushq %rbx
    movq run_signal(%rip), %rax
    leaq msg_crashed_segv(%rip), %rsi
    leaq tip_segv(%rip), %rbx
    movq run_start_rsp(%rip), %rcx
    subq run_regs+REG_RSP(%rip), %rcx
    leaq tip_overflow(%rip), %rdx
    cmpq $OVERFLOW_SIZE, %rcx
    cmovg %rdx, %rbx
    leaq tip_lost_stack(%rip), %rdx
    cmpq $STACK_LIMIT, %rcx
    cmovg %rdx, %rbx
    cmpl $SIGSEGV, %eax
    je .pc_print
    cmpl $SIGBUS, %eax
    je .pc_print
    leaq msg_crashed_fpe(%rip), %rsi
    leaq tip_fpe(%rip), %rbx
    cmpl $SIGFPE, %eax
    je .pc_print
    leaq msg_crashed_ill(%rip), %rsi
    leaq tip_ill(%rip), %rbx
    cmpl $SIGILL, %eax
    je .pc_print
    xorl %ebx, %ebx
    leaq msg_crashed_trap(%rip), %rsi
    cmpl $SIGTRAP, %eax
    je .pc_print
    leaq msg_interrupted(%rip), %rsi
    cmpl $SIGINT, %eax
    je .pc_print
    leaq msg_crashed_other(%rip), %rsi
.pc_print:
    call print_error
    movq %rbx, %rax
    popq %rbx
    ret

# Print the source line the exercise stopped at
# Returns: 1 if it was inside the exercise, 0 otherwise
print_location:
    xorl %eax, %eax
    cmpq $0, run_has_regs(%rip)
    je .pl_done
    movq run_regs+REG_RIP(%rip), %rdi
    call format_hex
    movq %rax, %rdx
    leaq where_script(%rip), %rdi
    leaq tmp_exe(%rip), %rsi
    xorl %ecx, %ecx
    call run_script
    testl %eax, %eax
    jz .pl_done
    movb $1, has_rows(%rip)
    call print_log
    movl $1, %eax
.pl_done:
    ret

# Show the arguments and stdin of the case, when it has some
print_how_it_ran:
    pushq %rbx
    cmpl $0, test_args_count(%rip)
    je .phr_stdin
    leaq lbl_args(%rip), %rdi
    call start_row
    xorl %ebx, %ebx
.phr_arg:
    leaq test_args_ptrs(%rip), %rax
    movq (%rax, %rbx, 8), %rdi
    call print_str
    movl $' ', %edi
    call print_char
    incl %ebx
    cmpl test_args_count(%rip), %ebx
    jl .phr_arg
    call print_newline
.phr_stdin:
    cmpb $0, test_has_input(%rip)
    je .phr_done
    leaq lbl_stdin(%rip), %rdi
    call start_row
    leaq expected_input(%rip), %rdi
    movq expected_in_len(%rip), %rsi
    call print_quoted_short
.phr_done:
    popq %rbx
    ret

print_what_it_printed:
    cmpq $0, actual_out_len(%rip)
    je .pwp_done
    leaq lbl_printed(%rip), %rdi
    call start_row
    leaq actual_output(%rip), %rdi
    movq actual_out_len(%rip), %rsi
    jmp print_quoted_short
.pwp_done:
    ret

# %rdi/%rsi = expected text and length, %rdx/%rcx = actual text and length
print_difference:
    pushq %rdx
    pushq %rcx
    pushq %rdi
    pushq %rsi
    leaq lbl_expected(%rip), %rdi
    call start_row
    popq %rsi
    popq %rdi
    call print_quoted
    leaq lbl_got(%rip), %rdi
    call start_row
    popq %rsi
    popq %rdi
    jmp print_quoted

# Print the first system call that failed, as a row
print_failed_syscall:
    cmpq $0, run_failed_error(%rip)
    je .pfs_none
    movq run_failed_syscall(%rip), %rdi
    leaq syscall_names(%rip), %rsi
    call find_name
    testq %rax, %rax
    jnz .pfs_label
    leaq lbl_syscall(%rip), %rdi
    call start_row
    movq run_failed_syscall(%rip), %rdi
    call format_signed
    movq %rax, %rdi
    call print_str
    leaq msg_sys_unknown(%rip), %rdi
    call print_str
    jmp print_newline
.pfs_label:
    movq %rax, %rdi
    call start_row
    leaq msg_sys_failed(%rip), %rdi
    call print_str
    movq run_failed_error(%rip), %rdi
    leaq error_names(%rip), %rsi
    call find_name
    movq %rax, %rdi
    testq %rax, %rax
    jnz .pfs_error
    leaq msg_sys_error(%rip), %rdi
    call print_str
    movq run_failed_error(%rip), %rdi
    call format_number
    movq %rax, %rdi
.pfs_error:
    call print_str
    jmp print_newline
.pfs_none:
    ret

# %rdi = number, %rsi = table of number, text, ended by -1
# Returns: the text, or 0
find_name:
    xorl %eax, %eax
    cmpq $-1, (%rsi)
    je .fnm_done
    cmpq (%rsi), %rdi
    leaq 16(%rsi), %rsi
    jne find_name
    movq -8(%rsi), %rax
.fnm_done:
    ret
