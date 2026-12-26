.section .text

# Create test file if F directive was parsed
# Returns: 1 on success, 0 on failure
create_test_file:
    pushq %rbx
    movzbl test_has_file(%rip), %eax
    testb %al, %al
    jz .ctf_no_file

    # Create/truncate file
    movq $SYS_OPEN, %rax
    leaq test_file_path(%rip), %rdi
    movq $O_WRONLY_CREAT_TRUNC, %rsi
    movq $FILE_PERM_RW, %rdx
    syscall
    testq %rax, %rax
    js .ctf_fail
    movq %rax, %rbx                 # fd

    # Write content
    movq $SYS_WRITE, %rax
    movq %rbx, %rdi
    leaq test_file_content(%rip), %rsi
    movq test_file_len(%rip), %rdx
    syscall

    # Close
    movq $SYS_CLOSE, %rax
    movq %rbx, %rdi
    syscall

.ctf_no_file:
    movl $1, %eax
    popq %rbx
    ret
.ctf_fail:
    xorl %eax, %eax
    popq %rbx
    ret

# Cleanup test file if C directive was parsed
cleanup_test_file:
    movzbl test_has_cleanup(%rip), %eax
    testb %al, %al
    jz .clf_done

    movq $SYS_UNLINK, %rax
    leaq test_cleanup_path(%rip), %rdi
    syscall

.clf_done:
    ret

# Compare a file written by the exercise with the V directive
# Returns: 1 if it matches (or nothing to verify), 0 otherwise
verify_test_file:
    pushq %rbx
    cmpb $0, test_has_verify(%rip)
    je .vtf_ok
    movq $-1, verify_actual_len(%rip)
    movq $SYS_OPEN, %rax
    leaq verify_path(%rip), %rdi
    xorl %esi, %esi
    xorl %edx, %edx
    syscall
    testq %rax, %rax
    js .vtf_missing
    movq %rax, %rbx
    movq $SYS_READ, %rax
    movq %rbx, %rdi
    leaq verify_actual(%rip), %rsi
    movl $TEXT_BUF_SIZE, %edx
    syscall
    movq %rax, verify_actual_len(%rip)
    movq %rbx, %rdi
    call close_fd
    movq verify_len(%rip), %rcx
    cmpq verify_actual_len(%rip), %rcx
    jne .vtf_bad
    leaq verify_actual(%rip), %rdi
    leaq verify_content(%rip), %rsi
    call memcmp
    testl %eax, %eax
    jnz .vtf_bad
.vtf_ok:
    movl $1, %eax
    popq %rbx
    ret
.vtf_missing:
    movq %rax, verify_actual_len(%rip)
.vtf_bad:
    xorl %eax, %eax
    popq %rbx
    ret
