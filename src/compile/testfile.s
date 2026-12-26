.section .text

# Create the file of the F directive, if there is one
# Returns: 1 on success, 0 on failure
create_test_file:
    movl $1, %eax
    cmpb $0, test_has_file(%rip)
    je .ctf_done
    leaq test_file_path(%rip), %rdi
    leaq test_file_content(%rip), %rsi
    movq test_file_len(%rip), %rdx
    jmp write_file
.ctf_done:
    ret

# Delete the file of the C directive, if there is one
cleanup_test_file:
    cmpb $0, test_has_cleanup(%rip)
    je .clf_done
    movq $SYS_UNLINK, %rax
    leaq test_cleanup_path(%rip), %rdi
    syscall
.clf_done:
    ret

# Compare a file written by the exercise with the V directive
# Returns: 1 if it matches (or nothing to verify), 0 otherwise
verify_test_file:
    movl $1, %eax
    cmpb $0, test_has_verify(%rip)
    je .vtf_done
    leaq verify_path(%rip), %rdi
    leaq verify_actual(%rip), %rsi
    movl $(TEXT_BUF_SIZE + 1), %edx # to notice a file that is too long
    call read_file
    movq %rax, verify_actual_len(%rip)
    movq verify_len(%rip), %rcx
    cmpq %rcx, %rax
    jne .vtf_differs
    leaq verify_actual(%rip), %rdi
    leaq verify_content(%rip), %rsi
    call memcmp
    testl %eax, %eax
    setz %al
    ret
.vtf_differs:
    xorl %eax, %eax
.vtf_done:
    ret
