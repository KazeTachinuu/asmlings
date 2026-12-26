.section .text

# Check exercise: compile it, then run every case of its expected file
# %rdi = exercise path pointer. Its state byte is updated.
# Returns: one of the STATE_ constants
# The compiled file is left in place for print_result; see remove_exe
check_exercise:
    pushq %rbx
    movq %rdi, %rbx

    call get_filename_ptr
    movzwl (%rax), %eax             # the number of the exercise
    xchgb %ah, %al
    cmpl $GDB_TAUGHT, %eax
    setae knows_gdb(%rip)

    movq %rbx, %rdi
    call load_source

    movq %rbx, %rdi
    call load_expected_file
    testb %al, %al
    movl $STATE_NO_EXPECTED, %eax
    jz .check_done

    cmpb $0, test_is_predict(%rip)
    jne .check_answer

    leaq msg_compiling(%rip), %rdi
    call show_status
    movq %rbx, %rdi
    call compile_exercise
    testb %al, %al
    movl $STATE_FAILED, %eax
    jz .check_done

    leaq msg_running(%rip), %rdi
    call show_status
.check_case:
    call check_case
    cmpl $STATE_PASSED, %eax
    jne .check_done
    call load_next_case
    testb %al, %al
    jnz .check_case
    movl $STATE_PASSED, %eax
    jmp .check_done

.check_answer:
    call get_student_prediction
    movq %rax, last_prediction(%rip)
    movq %rax, %rcx
    movl $STATE_NOT_DONE, %eax
    testq %rcx, %rcx
    js .check_done                  # still ???
    movl $STATE_WRONG_PREDICT, %eax
    cmpl test_predict_ans(%rip), %ecx
    jne .check_done
    movl $STATE_PASSED, %eax

.check_done:
    movb %al, MAX_PATH(%rbx)
    popq %rbx
    ret

# Read an exercise into source_buffer. %rdi = path
load_source:
    leaq source_buffer(%rip), %rsi
    movl $SOURCE_BUFFER_SIZE, %edx
    jmp read_file

# Run the compiled exercise once and compare with the current case
# Returns: state in %eax
check_case:
    pushq %rbx
    call enter_tmp_dir
    call create_test_file
    testb %al, %al
    movl $STATE_RUN_ERROR, %ebx
    jz .case_done

    movl $1, %edi
    call run_exercise

    # A crash or timeout explains everything else, so report it first
    movl $STATE_TIMEOUT, %ebx
    cmpq $RUN_TIMEOUT, %rax
    je .case_cleanup
    movl $STATE_CRASHED, %ebx
    cmpq $RUN_CRASHED, %rax
    je .case_cleanup
    movl $STATE_RUN_ERROR, %ebx
    testq %rax, %rax
    js .case_cleanup

    movl test_exit_code(%rip), %ecx
    movq %rax, last_exit_actual(%rip)
    movq %rcx, last_exit_expected(%rip)
    movl $STATE_WRONG_EXIT, %ebx
    cmpq %rcx, %rax
    jne .case_cleanup

    movl $STATE_WRONG_OUTPUT, %ebx
    leaq actual_output(%rip), %rdi
    leaq expected_output(%rip), %rsi
    movq expected_out_len(%rip), %rcx
    movq actual_out_len(%rip), %rdx
    call output_matches
    jne .case_cleanup

    movl $STATE_WRONG_STDERR, %ebx
    leaq actual_stderr(%rip), %rdi
    leaq expected_stderr(%rip), %rsi
    movq expected_err_len(%rip), %rcx
    movq actual_err_len(%rip), %rdx
    call output_matches
    jne .case_cleanup

    movl $STATE_WRONG_FILE, %ebx
    call verify_test_file
    testb %al, %al
    jz .case_cleanup
    movl $STATE_PASSED, %ebx

.case_cleanup:
    call cleanup_test_file
.case_done:
    call leave_tmp_dir
    movl %ebx, %eax
    popq %rbx
    ret

# An exercise that writes files does it in a folder of its own: with a wrong
# address, the name of the file can be anything
enter_tmp_dir:
    cmpb $0, test_has_verify(%rip)
    je .etd_done
    movq $SYS_MKDIR, %rax
    leaq tmp_dir(%rip), %rdi
    movl $DIR_PERM, %esi
    syscall
    movq $SYS_CHDIR, %rax
    leaq tmp_dir(%rip), %rdi
    syscall
    testq %rax, %rax
    jnz .etd_done
    leaq tmp_exe_up(%rip), %rax
    movq %rax, exe_path(%rip)
.etd_done:
    ret

leave_tmp_dir:
    leaq tmp_exe(%rip), %rax
    cmpq %rax, exe_path(%rip)
    je .ltd_done
    movq %rax, exe_path(%rip)
    movq $SYS_CHDIR, %rax
    leaq parent_dir(%rip), %rdi
    syscall
    leaq clean_script(%rip), %rdi
    leaq tmp_dir(%rip), %rsi
    xorl %edx, %edx
    call run_script
.ltd_done:
    ret

# %rdi/%rdx = actual text and length, %rsi/%rcx = expected text and length
# Sets ZF if they match, or if nothing is expected
output_matches:
    testq %rcx, %rcx
    jz .om_done
    cmpq %rdx, %rcx
    jne .om_done
    call memcmp
    testl %eax, %eax
.om_done:
    ret
