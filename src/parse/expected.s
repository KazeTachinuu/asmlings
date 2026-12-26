.section .text

# Read how an exercise is checked. See expected/README.md for the format
# %rdi = exercise path
# Returns: 1, or 0 if it has no expected file
load_expected_file:
    # These apply to every case
    movb $0, test_is_predict(%rip)
    movb $0, test_use_gcc(%rip)
    movb $0, test_use_gdb(%rip)
    movb $0, test_c_file(%rip)
    movl $DEFAULT_TIMEOUT, test_timeout(%rip)

    leaq expected_dir(%rip), %rsi
    call build_numbered_path
    leaq path_buf(%rip), %rdi
    leaq expected_buffer(%rip), %rsi
    movl $EXPECTED_BUF_SIZE, %edx
    call read_file
    leaq expected_buffer(%rip), %rdi
    testq %rax, %rax
    jg load_case
    xorl %eax, %eax
    ret

# Returns: 1 if there was another case, 0 if not
load_next_case:
    movq expected_next_case(%rip), %rdi
    testq %rdi, %rdi
    jnz load_case
    xorl %eax, %eax
    ret

# Read one case, up to "---" or the end of the file. %rdi = its first line
# Returns: 1
load_case:
    pushq %rbx
    movq %rdi, %rbx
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

.lc_line:
    movzbl (%rbx), %eax
    cmpb $'-', %al
    je .lc_separator
    leaq directives-16(%rip), %rcx
.lc_find:
    addq $16, %rcx
    cmpq $0, (%rcx)
    je .lc_skip                     # a comment, a question, an empty line
    cmpq %rax, (%rcx)
    jne .lc_find
    incq %rbx
    cmpb $' ', (%rbx)
    jne .lc_parse
    incq %rbx
.lc_parse:
    call *8(%rcx)
.lc_skip:
    movb (%rbx), %al
    testb %al, %al
    jz .lc_done
    incq %rbx
    cmpb $'\n', %al
    jne .lc_skip
    jmp .lc_line
.lc_separator:
    incq %rbx
    cmpb $0, (%rbx)
    je .lc_done
    cmpb $'\n', (%rbx)
    jne .lc_separator
    incq %rbx
    movq %rbx, expected_next_case(%rip)
.lc_done:
    movl $1, %eax
    popq %rbx
    ret

.section .data
.align 8
directives:
    .quad 'A', parse_argument
    .quad 'C', parse_cleanup
    .quad 'D', parse_gdb
    .quad 'E', parse_stderr
    .quad 'F', parse_test_file
    .quad 'G', parse_gcc
    .quad 'I', parse_input
    .quad 'O', parse_output
    .quad 'P', parse_prediction
    .quad 'T', parse_timeout
    .quad 'V', parse_verify
    .quad 'X', parse_exit
    .quad 0
.section .text

# One function for each directive. %rbx = what follows the letter, and moves on

parse_argument:
    movl test_args_count(%rip), %eax
    cmpl $MAX_ARGS, %eax
    jge .pa_full
    movq test_args_buf_ptr(%rip), %rdi
    leaq test_args_ptrs(%rip), %rcx
    movq %rdi, (%rcx, %rax, 8)
    incl test_args_count(%rip)
    call parse_line
    movq %rdi, test_args_buf_ptr(%rip)
.pa_full:
    ret

parse_cleanup:
    movb $1, test_has_cleanup(%rip)
    leaq test_cleanup_path(%rip), %rdi
    jmp parse_line

parse_gdb:                          # "D", or "D strace"
    movb $1, test_use_gdb(%rip)
    cmpb $'s', (%rbx)
    jne .pg_done
    movb $2, test_use_gdb(%rip)
.pg_done:
    ret

parse_gcc:
    movb $1, test_use_gcc(%rip)
    leaq test_c_file(%rip), %rdi
    jmp parse_line

parse_input:
    movb $1, test_has_input(%rip)
    leaq expected_input(%rip), %rdi
    call parse_text
    movq %rax, expected_in_len(%rip)
    ret

parse_output:
    leaq expected_output(%rip), %rdi
    call parse_text
    movq %rax, expected_out_len(%rip)
    ret

parse_stderr:
    leaq expected_stderr(%rip), %rdi
    call parse_text
    movq %rax, expected_err_len(%rip)
    ret

parse_test_file:
    leaq test_file_path(%rip), %rdi
    leaq test_file_content(%rip), %rsi
    call parse_path_text
    movq %rax, test_file_len(%rip)
    testq %rax, %rax
    setns test_has_file(%rip)
    ret

parse_verify:
    leaq verify_path(%rip), %rdi
    leaq verify_content(%rip), %rsi
    call parse_path_text
    movq %rax, verify_len(%rip)
    testq %rax, %rax
    setns test_has_verify(%rip)
    ret

parse_exit:
    call parse_number
    movl %eax, test_exit_code(%rip)
    ret

parse_prediction:
    movb $1, test_is_predict(%rip)
    call parse_number
    movl %eax, test_predict_ans(%rip)
    ret

parse_timeout:
    call parse_number
    movl %eax, test_timeout(%rip)
    ret

# What they are made of. They read from %rbx too

parse_number:
    movq %rbx, %rdi
    call parse_decimal
    movq %rdi, %rbx
    ret

# Copy the rest of the line to %rdi
# Returns: %rdi = the byte after its null
parse_line:
    movb (%rbx), %al
    testb %al, %al
    jz .pln_end
    cmpb $'\n', %al
    je .pln_end
    movb %al, (%rdi)
    incq %rbx
    incq %rdi
    jmp parse_line
.pln_end:
    movb $0, (%rdi)
    incq %rdi
    ret

# "path:text". %rdi = where the path goes, %rsi = where the text goes
# Returns: the length of the text, or -1 without a ":"
parse_path_text:
    movb (%rbx), %al
    testb %al, %al
    jz .ppt_malformed
    cmpb $'\n', %al
    je .ppt_malformed
    incq %rbx
    cmpb $':', %al
    je .ppt_text
    movb %al, (%rdi)
    incq %rdi
    jmp parse_path_text
.ppt_text:
    movb $0, (%rdi)
    movq %rsi, %rdi
    jmp parse_text
.ppt_malformed:
    movq $-1, %rax
    ret

# Copy the rest of the line to %rdi, with \n and \\ decoded
# Returns: its length
parse_text:
    xorl %eax, %eax
.ptx_loop:
    movb (%rbx), %cl
    testb %cl, %cl
    jz .ptx_done
    cmpb $'\n', %cl
    je .ptx_done
    cmpl $OUTPUT_MAX_LEN, %eax
    jge .ptx_done
    cmpb $'\\', %cl
    jne .ptx_store
    cmpb $'\\', 1(%rbx)
    je .ptx_escaped
    cmpb $'n', 1(%rbx)
    jne .ptx_store
    movb $'\n', %cl
.ptx_escaped:
    incq %rbx
.ptx_store:
    movb %cl, (%rdi, %rax)
    incq %rbx
    incq %rax
    jmp .ptx_loop
.ptx_done:
    movb $0, (%rdi, %rax)
    ret
