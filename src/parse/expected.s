.section .text

# Load expected file for exercise
# rdi = exercise path (e.g., "exercises/02_exit_code.s")
# Returns: 1 on success, 0 if file not found
# Populates: test_exit_code, test_is_predict, test_predict_ans,
#            expected_output/expected_out_len, expected_input/expected_in_len
load_expected_file:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r12, rdi                    # save exercise path

    # File-level settings, shared by every case
    mov byte ptr [rip + test_is_predict], 0
    mov byte ptr [rip + test_use_gcc], 0
    mov byte ptr [rip + test_use_gdb], 0
    mov byte ptr [rip + test_c_file], 0
    mov dword ptr [rip + test_timeout], DEFAULT_TIMEOUT

    # Build "expected/NN.txt"
    lea rsi, [rip + expected_dir]
    call build_numbered_path

    lea rdi, [rip + path_buf]
    lea rsi, [rip + expected_buffer]
    mov edx, EXPECTED_BUF_SIZE
    call read_file
    test rax, rax
    jle .lef_not_found

    # Parse lines
    lea rbx, [rip + expected_buffer]

.lef_parse_case:
    mov qword ptr [rip + expected_next_case], 0
    mov dword ptr [rip + test_exit_code], 0
    mov dword ptr [rip + test_predict_ans], 0
    mov qword ptr [rip + expected_out_len], 0
    mov qword ptr [rip + expected_in_len], 0
    mov qword ptr [rip + expected_err_len], 0
    mov dword ptr [rip + test_args_count], 0
    lea rax, [rip + test_args_buffer]
    mov [rip + test_args_buf_ptr], rax
    mov byte ptr [rip + test_has_input], 0
    mov byte ptr [rip + test_has_file], 0
    mov byte ptr [rip + test_has_verify], 0
    mov byte ptr [rip + test_has_cleanup], 0

.lef_parse_loop:
    # Check for end of buffer
    movzx eax, byte ptr [rbx]
    test al, al
    jz .lef_done

    # Check directive code
    cmp al, '#'
    je .lef_next_line
    cmp al, 10                      # newline
    je .lef_skip_newline
    cmp al, '-'
    je .lef_case_end
    cmp al, 'X'
    je .lef_parse_exit
    cmp al, 'P'
    je .lef_parse_predict
    cmp al, 'O'
    je .lef_parse_output
    cmp al, 'I'
    je .lef_parse_input
    cmp al, 'E'
    je .lef_parse_stderr
    cmp al, 'A'
    je .lef_parse_arg
    cmp al, 'F'
    je .lef_parse_file
    cmp al, 'V'
    je .lef_parse_verify
    cmp al, 'C'
    je .lef_parse_cleanup
    cmp al, 'G'
    je .lef_parse_gcc
    cmp al, 'T'
    je .lef_parse_timeout
    cmp al, 'D'
    je .lef_parse_gdb
    jmp .lef_next_line

.lef_skip_newline:
    inc rbx
    jmp .lef_parse_loop

.lef_case_end:
    # "---": the rest of the file is another case, for load_next_case
    movzx eax, byte ptr [rbx]
    test al, al
    jz .lef_done
    inc rbx
    cmp al, 10
    jne .lef_case_end
    mov [rip + expected_next_case], rbx
    jmp .lef_done

.lef_parse_exit:
    # Format: "X 42"
    add rbx, 2                      # skip "X "
    mov rdi, rbx
    call parse_decimal
    mov [rip + test_exit_code], eax
    mov rbx, rdi                    # update position
    jmp .lef_next_line

.lef_parse_predict:
    # Format: "P 67"
    mov byte ptr [rip + test_is_predict], 1
    add rbx, 2                      # skip "P "
    mov rdi, rbx
    call parse_decimal
    mov [rip + test_predict_ans], eax
    mov rbx, rdi                    # update position
    jmp .lef_next_line

.lef_parse_output:
    add rbx, 2                      # skip "O "
    lea rdi, [rip + expected_output]
    call parse_escaped_content
    mov [rip + expected_out_len], r12
    jmp .lef_next_line

.lef_parse_input:
    mov byte ptr [rip + test_has_input], 1
    inc rbx                         # "I" alone is an empty input
    cmp byte ptr [rbx], ' '
    jne .lef_input_text
    inc rbx
.lef_input_text:
    lea rdi, [rip + expected_input]
    call parse_escaped_content
    mov [rip + expected_in_len], r12
    jmp .lef_next_line

.lef_parse_stderr:
    add rbx, 2                      # skip "E "
    lea rdi, [rip + expected_stderr]
    call parse_escaped_content
    mov [rip + expected_err_len], r12
    jmp .lef_next_line

.lef_parse_arg:
    # Format: "A argvalue"
    add rbx, 2                      # skip "A "
    # Get current buffer position and args count
    mov rdi, [rip + test_args_buf_ptr]
    mov eax, [rip + test_args_count]
    cmp eax, 8                      # test_args_ptrs is full
    jge .lef_next_line              # too many args, skip
    # Store pointer to this arg
    lea rcx, [rip + test_args_ptrs]
    mov [rcx + rax*8], rdi
    inc eax
    mov [rip + test_args_count], eax
    # Copy arg until newline
.lef_copy_arg:
    movzx eax, byte ptr [rbx]
    cmp al, 10                      # newline
    je .lef_arg_done
    cmp al, 0
    je .lef_arg_done
    mov [rdi], al
    inc rdi
    inc rbx
    jmp .lef_copy_arg
.lef_arg_done:
    mov byte ptr [rdi], 0           # null terminate
    inc rdi                         # advance past null
    mov [rip + test_args_buf_ptr], rdi
    jmp .lef_next_line

.lef_parse_file:
    # Format: "F filename:content"
    lea rdi, [rip + test_file_path]
    lea rsi, [rip + test_file_content]
    call parse_path_content
    mov [rip + test_file_len], r12
    mov [rip + test_has_file], al
    jmp .lef_next_line

.lef_parse_verify:
    # Format: "V filename:content"
    lea rdi, [rip + verify_path]
    lea rsi, [rip + verify_content]
    call parse_path_content
    mov [rip + verify_len], r12
    mov [rip + test_has_verify], al
    jmp .lef_next_line

.lef_parse_cleanup:
    # Format: "C filename"
    mov byte ptr [rip + test_has_cleanup], 1
    add rbx, 2                      # skip "C "
    lea rdi, [rip + test_cleanup_path]
.lef_copy_cleanup:
    movzx eax, byte ptr [rbx]
    cmp al, 10
    je .lef_cleanup_done
    cmp al, 0
    je .lef_cleanup_done
    mov [rdi], al
    inc rdi
    inc rbx
    jmp .lef_copy_cleanup
.lef_cleanup_done:
    mov byte ptr [rdi], 0           # null terminate
    jmp .lef_next_line

.lef_parse_timeout:
    # Format: "T 2000" (timeout in milliseconds)
    add rbx, 2                      # skip "T "
    mov rdi, rbx
    call parse_decimal
    mov [rip + test_timeout], eax
    mov rbx, rdi                    # update position
    jmp .lef_next_line

.lef_parse_gdb:
    # Format: "D" for GDB, or "D strace"
    mov byte ptr [rip + test_use_gdb], 1
    cmp byte ptr [rbx + 1], ' '
    jne .lef_next_line
    mov byte ptr [rip + test_use_gdb], 2
    jmp .lef_next_line

.lef_parse_gcc:
    # Format: "G" or "G path/to/file.c"
    mov byte ptr [rip + test_use_gcc], 1
    lea rdi, [rip + test_c_file]
    mov byte ptr [rdi], 0           # default empty
    inc rbx                         # skip "G"
    # Check if there's more content (space + path)
    movzx eax, byte ptr [rbx]
    cmp al, ' '
    jne .lef_next_line              # just "G", no path
    inc rbx                         # skip space
.lef_copy_c_file:
    movzx eax, byte ptr [rbx]
    cmp al, 10
    je .lef_c_file_done
    cmp al, 0
    je .lef_c_file_done
    mov [rdi], al
    inc rdi
    inc rbx
    jmp .lef_copy_c_file
.lef_c_file_done:
    mov byte ptr [rdi], 0           # null terminate
    jmp .lef_next_line

.lef_next_line:
    # Find next line
    movzx eax, byte ptr [rbx]
    test al, al
    jz .lef_done
    cmp al, 10
    je .lef_found_newline
    inc rbx
    jmp .lef_next_line
.lef_found_newline:
    inc rbx
    jmp .lef_parse_loop

.lef_done:
    mov eax, 1
    jmp .lef_return

.lef_not_found:
    xor eax, eax

.lef_return:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

# Move on to the next case of the loaded expected file
# Returns: 1 if there was one, 0 if not
load_next_case:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, [rip + expected_next_case]
    test rbx, rbx
    jnz .lef_parse_case
    xor eax, eax
    jmp .lef_return

# Parse " path:content" at rbx + 2
# rdi = path buffer, rsi = content buffer
# Returns: al = 1 if well formed, content length in r12
parse_path_content:
    push rsi
    xor r12d, r12d
    add rbx, 2
.ppc_path:
    movzx eax, byte ptr [rbx]
    cmp al, ':'
    je .ppc_content
    cmp al, 10
    je .ppc_malformed
    test al, al
    jz .ppc_malformed
    mov [rdi], al
    inc rdi
    inc rbx
    jmp .ppc_path
.ppc_content:
    mov byte ptr [rdi], 0
    inc rbx
    pop rdi
    call parse_escaped_content
    mov eax, 1
    ret
.ppc_malformed:
    pop rsi
    xor eax, eax
    ret

# Parse escaped content from rbx to buffer at rdi
# Handles \n and \\ escape sequences
# Updates rbx to point past content, returns length in r12
# rdi = destination buffer, rbx = source position (global)
parse_escaped_content:
    xor r12d, r12d                  # length counter
.pec_loop:
    movzx eax, byte ptr [rbx]
    cmp al, 10                      # newline = end
    je .pec_done
    cmp al, 0                       # null = end
    je .pec_done
    cmp r12d, OUTPUT_MAX_LEN
    jge .pec_done
    cmp al, '\\'
    jne .pec_store
    movzx ecx, byte ptr [rbx + 1]
    cmp cl, 'n'
    jne .pec_check_bs
    mov byte ptr [rdi + r12], 10    # \n -> newline
    inc r12d
    add rbx, 2
    jmp .pec_loop
.pec_check_bs:
    cmp cl, '\\'
    jne .pec_store
    mov byte ptr [rdi + r12], '\\'  # \\ -> backslash
    inc r12d
    add rbx, 2
    jmp .pec_loop
.pec_store:
    mov [rdi + r12], al
    inc r12d
    inc rbx
    jmp .pec_loop
.pec_done:
    mov byte ptr [rdi + r12], 0     # null terminate
    ret
