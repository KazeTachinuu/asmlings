.section .text

# Check exercise: compile it, then run every case of its expected file
# rdi = exercise path pointer. Its state byte is updated.
# Returns: one of the STATE_ constants
# The compiled file is left in place for print_result; see remove_exe
check_exercise:
    push rbx
    mov rbx, rdi

    call get_filename_ptr
    movzx eax, word ptr [rax]       # the number of the exercise
    xchg al, ah
    cmp eax, GDB_TAUGHT
    setae [rip + knows_gdb]

    mov rdi, rbx
    call load_source

    mov rdi, rbx
    call load_expected_file
    test al, al
    mov eax, STATE_NO_EXPECTED
    jz .check_done

    cmp byte ptr [rip + test_is_predict], 0
    jne .check_answer

    lea rdi, [rip + msg_compiling]
    call show_status
    mov rdi, rbx
    call compile_exercise
    test al, al
    mov eax, STATE_FAILED
    jz .check_done

    lea rdi, [rip + msg_running]
    call show_status
.check_case:
    call check_case
    cmp eax, STATE_PASSED
    jne .check_done
    call load_next_case
    test al, al
    jnz .check_case
    mov eax, STATE_PASSED
    jmp .check_done

.check_answer:
    call get_student_prediction
    mov [rip + last_prediction], rax
    mov rcx, rax
    mov eax, STATE_NOT_DONE
    test rcx, rcx
    js .check_done                  # still ???
    mov eax, STATE_WRONG_PREDICT
    cmp ecx, [rip + test_predict_ans]
    jne .check_done
    mov eax, STATE_PASSED

.check_done:
    mov [rbx + MAX_PATH], al
    pop rbx
    ret

# Read an exercise into source_buffer. rdi = path
load_source:
    lea rsi, [rip + source_buffer]
    mov edx, SOURCE_BUFFER_SIZE
    jmp read_file

# Run the compiled exercise once and compare with the current case
# Returns: state in eax
check_case:
    push rbx
    call enter_tmp_dir
    call create_test_file
    test al, al
    mov ebx, STATE_RUN_ERROR
    jz .case_done

    mov edi, 1
    call run_exercise

    # A crash or timeout explains everything else, so report it first
    mov ebx, STATE_TIMEOUT
    cmp rax, RUN_TIMEOUT
    je .case_cleanup
    mov ebx, STATE_CRASHED
    cmp rax, RUN_CRASHED
    je .case_cleanup
    mov ebx, STATE_RUN_ERROR
    test rax, rax
    js .case_cleanup

    mov ecx, [rip + test_exit_code]
    mov [rip + last_exit_actual], rax
    mov [rip + last_exit_expected], rcx
    mov ebx, STATE_WRONG_EXIT
    cmp rax, rcx
    jne .case_cleanup

    mov ebx, STATE_WRONG_OUTPUT
    lea rdi, [rip + actual_output]
    lea rsi, [rip + expected_output]
    mov rcx, [rip + expected_out_len]
    mov rdx, [rip + actual_out_len]
    call output_matches
    jne .case_cleanup

    mov ebx, STATE_WRONG_STDERR
    lea rdi, [rip + actual_stderr]
    lea rsi, [rip + expected_stderr]
    mov rcx, [rip + expected_err_len]
    mov rdx, [rip + actual_err_len]
    call output_matches
    jne .case_cleanup

    mov ebx, STATE_WRONG_FILE
    call verify_test_file
    test al, al
    jz .case_cleanup
    mov ebx, STATE_PASSED

.case_cleanup:
    call cleanup_test_file
.case_done:
    call leave_tmp_dir
    mov eax, ebx
    pop rbx
    ret

# An exercise that writes files does it in a folder of its own: with a wrong
# address, the name of the file can be anything
enter_tmp_dir:
    cmp byte ptr [rip + test_has_verify], 0
    je .etd_done
    mov rax, SYS_MKDIR
    lea rdi, [rip + tmp_dir]
    mov esi, DIR_PERM
    syscall
    mov rax, SYS_CHDIR
    lea rdi, [rip + tmp_dir]
    syscall
    test rax, rax
    jnz .etd_done
    lea rax, [rip + tmp_exe_up]
    mov [rip + exe_path], rax
.etd_done:
    ret

leave_tmp_dir:
    lea rax, [rip + tmp_exe]
    cmp [rip + exe_path], rax
    je .ltd_done
    mov [rip + exe_path], rax
    mov rax, SYS_CHDIR
    lea rdi, [rip + parent_dir]
    syscall
    lea rdi, [rip + clean_script]
    lea rsi, [rip + tmp_dir]
    xor edx, edx
    call run_script
.ltd_done:
    ret

# rdi/rdx = actual text and length, rsi/rcx = expected text and length
# Sets ZF if they match, or if nothing is expected
output_matches:
    test rcx, rcx
    jz .om_done
    cmp rcx, rdx
    jne .om_done
    call memcmp
    test eax, eax
.om_done:
    ret
