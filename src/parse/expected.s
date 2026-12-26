.section .text

# Load expected file for exercise
# %rdi = exercise path (e.g., "exercises/02_exit_code.s")
# Returns: 1 on success, 0 if file not found
# Populates: test_exit_code, test_is_predict, test_predict_ans,
#            expected_output/expected_out_len, expected_input/expected_in_len
load_expected_file:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq %rdi, %r12                 # save exercise path

    # File-level settings, shared by every case
    movb $0, test_is_predict(%rip)
    movb $0, test_use_gcc(%rip)
    movb $0, test_use_gdb(%rip)
    movb $0, test_c_file(%rip)
    movl $DEFAULT_TIMEOUT, test_timeout(%rip)

    # Build "expected/NN.txt"
    leaq expected_dir(%rip), %rsi
    call build_numbered_path

    leaq path_buf(%rip), %rdi
    leaq expected_buffer(%rip), %rsi
    movl $EXPECTED_BUF_SIZE, %edx
    call read_file
    testq %rax, %rax
    jle .lef_not_found

    # Parse lines
    leaq expected_buffer(%rip), %rbx

.lef_parse_case:
    movq $0, expected_next_case(%rip)
    movl $0, test_exit_code(%rip)
    movl $0, test_predict_ans(%rip)
    movq $0, expected_out_len(%rip)
    movq $0, expected_in_len(%rip)
    movq $0, expected_err_len(%rip)
    movl $0, test_args_count(%rip)
    leaq test_args_buffer(%rip), %rax
    movq %rax, test_args_buf_ptr(%rip)
    movb $0, test_has_input(%rip)
    movb $0, test_has_file(%rip)
    movb $0, test_has_verify(%rip)
    movb $0, test_has_cleanup(%rip)

.lef_parse_loop:
    # Check for end of buffer
    movzbl (%rbx), %eax
    testb %al, %al
    jz .lef_done

    # Check directive code
    cmpb $'#', %al
    je .lef_next_line
    cmpb $'\n', %al
    je .lef_skip_newline
    cmpb $'-', %al
    je .lef_case_end
    cmpb $'X', %al
    je .lef_parse_exit
    cmpb $'P', %al
    je .lef_parse_predict
    cmpb $'O', %al
    je .lef_parse_output
    cmpb $'I', %al
    je .lef_parse_input
    cmpb $'E', %al
    je .lef_parse_stderr
    cmpb $'A', %al
    je .lef_parse_arg
    cmpb $'F', %al
    je .lef_parse_file
    cmpb $'V', %al
    je .lef_parse_verify
    cmpb $'C', %al
    je .lef_parse_cleanup
    cmpb $'G', %al
    je .lef_parse_gcc
    cmpb $'T', %al
    je .lef_parse_timeout
    cmpb $'D', %al
    je .lef_parse_gdb
    jmp .lef_next_line

.lef_skip_newline:
    incq %rbx
    jmp .lef_parse_loop

.lef_case_end:
    # "---": the rest of the file is another case, for load_next_case
    movzbl (%rbx), %eax
    testb %al, %al
    jz .lef_done
    incq %rbx
    cmpb $'\n', %al
    jne .lef_case_end
    movq %rbx, expected_next_case(%rip)
    jmp .lef_done

.lef_parse_exit:
    # Format: "X 42"
    addq $2, %rbx                   # skip "X "
    movq %rbx, %rdi
    call parse_decimal
    movl %eax, test_exit_code(%rip)
    movq %rdi, %rbx                 # update position
    jmp .lef_next_line

.lef_parse_predict:
    # Format: "P 67"
    movb $1, test_is_predict(%rip)
    addq $2, %rbx                   # skip "P "
    movq %rbx, %rdi
    call parse_decimal
    movl %eax, test_predict_ans(%rip)
    movq %rdi, %rbx                 # update position
    jmp .lef_next_line

.lef_parse_output:
    addq $2, %rbx                   # skip "O "
    leaq expected_output(%rip), %rdi
    call parse_escaped_content
    movq %r12, expected_out_len(%rip)
    jmp .lef_next_line

.lef_parse_input:
    movb $1, test_has_input(%rip)
    incq %rbx                       # "I" alone is an empty input
    cmpb $' ', (%rbx)
    jne .lef_input_text
    incq %rbx
.lef_input_text:
    leaq expected_input(%rip), %rdi
    call parse_escaped_content
    movq %r12, expected_in_len(%rip)
    jmp .lef_next_line

.lef_parse_stderr:
    addq $2, %rbx                   # skip "E "
    leaq expected_stderr(%rip), %rdi
    call parse_escaped_content
    movq %r12, expected_err_len(%rip)
    jmp .lef_next_line

.lef_parse_arg:
    # Format: "A argvalue"
    addq $2, %rbx                   # skip "A "
    # Get current buffer position and args count
    movq test_args_buf_ptr(%rip), %rdi
    movl test_args_count(%rip), %eax
    cmpl $8, %eax                   # test_args_ptrs is full
    jge .lef_next_line              # too many args, skip
    # Store pointer to this arg
    leaq test_args_ptrs(%rip), %rcx
    movq %rdi, (%rcx, %rax, 8)
    incl %eax
    movl %eax, test_args_count(%rip)
    # Copy arg until newline
.lef_copy_arg:
    movzbl (%rbx), %eax
    cmpb $'\n', %al
    je .lef_arg_done
    cmpb $0, %al
    je .lef_arg_done
    movb %al, (%rdi)
    incq %rdi
    incq %rbx
    jmp .lef_copy_arg
.lef_arg_done:
    movb $0, (%rdi)                 # null terminate
    incq %rdi                       # advance past null
    movq %rdi, test_args_buf_ptr(%rip)
    jmp .lef_next_line

.lef_parse_file:
    # Format: "F filename:content"
    leaq test_file_path(%rip), %rdi
    leaq test_file_content(%rip), %rsi
    call parse_path_content
    movq %r12, test_file_len(%rip)
    movb %al, test_has_file(%rip)
    jmp .lef_next_line

.lef_parse_verify:
    # Format: "V filename:content"
    leaq verify_path(%rip), %rdi
    leaq verify_content(%rip), %rsi
    call parse_path_content
    movq %r12, verify_len(%rip)
    movb %al, test_has_verify(%rip)
    jmp .lef_next_line

.lef_parse_cleanup:
    # Format: "C filename"
    movb $1, test_has_cleanup(%rip)
    addq $2, %rbx                   # skip "C "
    leaq test_cleanup_path(%rip), %rdi
.lef_copy_cleanup:
    movzbl (%rbx), %eax
    cmpb $'\n', %al
    je .lef_cleanup_done
    cmpb $0, %al
    je .lef_cleanup_done
    movb %al, (%rdi)
    incq %rdi
    incq %rbx
    jmp .lef_copy_cleanup
.lef_cleanup_done:
    movb $0, (%rdi)                 # null terminate
    jmp .lef_next_line

.lef_parse_timeout:
    # Format: "T 2000" (timeout in milliseconds)
    addq $2, %rbx                   # skip "T "
    movq %rbx, %rdi
    call parse_decimal
    movl %eax, test_timeout(%rip)
    movq %rdi, %rbx                 # update position
    jmp .lef_next_line

.lef_parse_gdb:
    # Format: "D" for GDB, or "D strace"
    movb $1, test_use_gdb(%rip)
    cmpb $' ', 1(%rbx)
    jne .lef_next_line
    movb $2, test_use_gdb(%rip)
    jmp .lef_next_line

.lef_parse_gcc:
    # Format: "G" or "G path/to/file.c"
    movb $1, test_use_gcc(%rip)
    leaq test_c_file(%rip), %rdi
    movb $0, (%rdi)                 # default empty
    incq %rbx                       # skip "G"
    # Check if there's more content (space + path)
    movzbl (%rbx), %eax
    cmpb $' ', %al
    jne .lef_next_line              # just "G", no path
    incq %rbx                       # skip space
.lef_copy_c_file:
    movzbl (%rbx), %eax
    cmpb $'\n', %al
    je .lef_c_file_done
    cmpb $0, %al
    je .lef_c_file_done
    movb %al, (%rdi)
    incq %rdi
    incq %rbx
    jmp .lef_copy_c_file
.lef_c_file_done:
    movb $0, (%rdi)                 # null terminate
    jmp .lef_next_line

.lef_next_line:
    # Find next line
    movzbl (%rbx), %eax
    testb %al, %al
    jz .lef_done
    cmpb $'\n', %al
    je .lef_found_newline
    incq %rbx
    jmp .lef_next_line
.lef_found_newline:
    incq %rbx
    jmp .lef_parse_loop

.lef_done:
    movl $1, %eax
    jmp .lef_return

.lef_not_found:
    xorl %eax, %eax

.lef_return:
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret

# Move on to the next case of the loaded expected file
# Returns: 1 if there was one, 0 if not
load_next_case:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq expected_next_case(%rip), %rbx
    testq %rbx, %rbx
    jnz .lef_parse_case
    xorl %eax, %eax
    jmp .lef_return

# Parse " path:content" at %rbx + 2
# %rdi = path buffer, %rsi = content buffer
# Returns: %al = 1 if well formed, content length in %r12
parse_path_content:
    pushq %rsi
    xorl %r12d, %r12d
    addq $2, %rbx
.ppc_path:
    movzbl (%rbx), %eax
    cmpb $':', %al
    je .ppc_content
    cmpb $'\n', %al
    je .ppc_malformed
    testb %al, %al
    jz .ppc_malformed
    movb %al, (%rdi)
    incq %rdi
    incq %rbx
    jmp .ppc_path
.ppc_content:
    movb $0, (%rdi)
    incq %rbx
    popq %rdi
    call parse_escaped_content
    movl $1, %eax
    ret
.ppc_malformed:
    popq %rsi
    xorl %eax, %eax
    ret

# Parse escaped content from %rbx to buffer at %rdi
# Handles \n and \\ escape sequences
# Updates %rbx to point past content, returns length in %r12
# %rdi = destination buffer, %rbx = source position (global)
parse_escaped_content:
    xorl %r12d, %r12d               # length counter
.pec_loop:
    movzbl (%rbx), %eax
    cmpb $'\n', %al                 # the end
    je .pec_done
    cmpb $0, %al                    # null = end
    je .pec_done
    cmpl $OUTPUT_MAX_LEN, %r12d
    jge .pec_done
    cmpb $'\\', %al
    jne .pec_store
    movzbl 1(%rbx), %ecx
    cmpb $'n', %cl
    jne .pec_check_bs
    movb $'\n', (%rdi, %r12)
    incl %r12d
    addq $2, %rbx
    jmp .pec_loop
.pec_check_bs:
    cmpb $'\\', %cl
    jne .pec_store
    movb $'\\', (%rdi, %r12)        # \\ -> backslash
    incl %r12d
    addq $2, %rbx
    jmp .pec_loop
.pec_store:
    movb %al, (%rdi, %r12)
    incl %r12d
    incq %rbx
    jmp .pec_loop
.pec_done:
    movb $0, (%rdi, %r12)           # null terminate
    ret
