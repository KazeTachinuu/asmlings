.section .text

# Create test file if F directive was parsed
# Returns: 1 on success, 0 on failure
create_test_file:
    push rbx
    movzx eax, byte ptr [rip + test_has_file]
    test al, al
    jz .ctf_no_file

    # Create/truncate file
    mov rax, SYS_OPEN
    lea rdi, [rip + test_file_path]
    mov rsi, O_WRONLY_CREAT_TRUNC
    mov rdx, FILE_PERM_RW
    syscall
    test rax, rax
    js .ctf_fail
    mov rbx, rax                    # fd

    # Write content
    mov rax, SYS_WRITE
    mov rdi, rbx
    lea rsi, [rip + test_file_content]
    mov rdx, [rip + test_file_len]
    syscall

    # Close
    mov rax, SYS_CLOSE
    mov rdi, rbx
    syscall

.ctf_no_file:
    mov eax, 1
    pop rbx
    ret
.ctf_fail:
    xor eax, eax
    pop rbx
    ret

# Cleanup test file if C directive was parsed
cleanup_test_file:
    movzx eax, byte ptr [rip + test_has_cleanup]
    test al, al
    jz .clf_done

    mov rax, SYS_UNLINK
    lea rdi, [rip + test_cleanup_path]
    syscall

.clf_done:
    ret

# Compare a file written by the exercise with the V directive
# Returns: 1 if it matches (or nothing to verify), 0 otherwise
verify_test_file:
    push rbx
    cmp byte ptr [rip + test_has_verify], 0
    je .vtf_ok
    mov qword ptr [rip + verify_actual_len], -1
    mov rax, SYS_OPEN
    lea rdi, [rip + verify_path]
    xor esi, esi
    xor edx, edx
    syscall
    test rax, rax
    js .vtf_missing
    mov rbx, rax
    mov rax, SYS_READ
    mov rdi, rbx
    lea rsi, [rip + verify_actual]
    mov edx, TEXT_BUF_SIZE
    syscall
    mov [rip + verify_actual_len], rax
    mov rdi, rbx
    call close_fd
    mov rcx, [rip + verify_len]
    cmp rcx, [rip + verify_actual_len]
    jne .vtf_bad
    lea rdi, [rip + verify_actual]
    lea rsi, [rip + verify_content]
    call memcmp
    test eax, eax
    jnz .vtf_bad
.vtf_ok:
    mov eax, 1
    pop rbx
    ret
.vtf_missing:
    mov [rip + verify_actual_len], rax
.vtf_bad:
    xor eax, eax
    pop rbx
    ret
