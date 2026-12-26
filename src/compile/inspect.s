.section .text

# Look inside an exercise that ptrace has stopped. r12 = child pid

# edi = request, r10 = data
ptrace_child:
    mov rax, SYS_PTRACE
    mov rsi, r12
    xor edx, edx
    syscall
    ret

save_regs:
    mov edi, PTRACE_GETREGS
    lea r10, [rip + run_regs]
    call ptrace_child
    test rax, rax
    js .sr_done
    mov qword ptr [rip + run_has_regs], 1
.sr_done:
    ret

# Remember the first system call that fails, and why
save_syscall:
    mov rax, SYS_PTRACE
    mov edi, PTRACE_SYSCALL_INFO
    mov rsi, r12
    mov edx, SYSCALL_INFO_SIZE
    lea r10, [rip + run_syscall_info]
    syscall
    test rax, rax
    jle .sy_done
    # struct ptrace_syscall_info: what at 0, then number or result at 24
    mov rax, [rip + run_syscall_info + 24]
    cmp byte ptr [rip + run_syscall_info], 1
    jne .sy_result
    mov [rip + run_syscall], rax
    cmp rax, SYS_WRITE
    jne .sy_done
    mov qword ptr [rip + run_did_write], 1
    ret
.sy_result:
    cmp byte ptr [rip + run_syscall_info + 32], 0   # is_error
    je .sy_done
    cmp qword ptr [rip + run_failed_error], 0
    jne .sy_done
    neg rax
    mov [rip + run_failed_error], rax
    mov rax, [rip + run_syscall]
    mov [rip + run_failed_syscall], rax
.sy_done:
    ret

# Copy the variables of the exercise: the writable part of the program
save_data:
    cmp byte ptr [rip + test_use_gcc], 0
    jne .sd_done
    mov rdi, [rip + exe_path]
    lea rsi, [rip + discard_buffer]
    mov edx, 1024
    call read_file
    cmp rax, 64
    jl .sd_done
    # ELF program headers: 56 bytes each, their number at 56, first one at 64
    movzx ecx, word ptr [rip + discard_buffer + 56]
    lea rdx, [rip + discard_buffer + 64]
.sd_header:
    dec ecx
    js .sd_done
    cmp dword ptr [rdx], 1          # PT_LOAD
    jne .sd_next
    test dword ptr [rdx + 4], 2     # PF_W
    jnz .sd_found
.sd_next:
    add rdx, 56
    jmp .sd_header
.sd_found:
    mov rsi, [rdx + 16]             # address
    mov rcx, [rdx + 40]             # size
    mov [rip + run_data_address], rsi
    mov [rip + run_data_size], rcx
    mov eax, DATA_MAX
    cmp rcx, rax
    cmova rcx, rax
    lea rdi, [rip + run_data]
    call copy_from_child
    jne .sd_done
    mov [rip + run_data_len], rcx
.sd_done:
    ret

# Copy the last values the exercise pushed and did not pop
save_stack:
    cmp qword ptr [rip + run_has_regs], 0
    je .ss_done
    mov rsi, [rip + run_regs + REG_RSP]
    mov r9, [rip + run_start_rsp]
    sub r9, rsi
    jle .ss_done                    # empty, or popped too much
    test r9, 7
    jnz .ss_done
    shr r9, 3                       # values in all
    mov ecx, STACK_MAX
    cmp r9, rcx
    cmovb rcx, r9
    shl rcx, 3

    lea rdi, [rip + run_stack]
    call copy_from_child
    jne .ss_done
    mov [rip + run_stack_count], r9
.ss_done:
    ret

# Copy 8 bytes at a time: every kernel allows it, unlike process_vm_readv
# rdi = our buffer, rsi = address in the child, rcx = length. Keeps r9 and rcx
# Returns: ZF set if everything was copied
copy_from_child:
    push rbx
    push rcx                        # syscall overwrites it
    mov rbx, rcx                    # bytes left
    mov r10, rdi                    # to
    mov rdx, rsi                    # from
    mov rsi, r12
.cfc_next:
    mov rax, SYS_PTRACE
    mov edi, PTRACE_PEEKDATA
    syscall
    test rax, rax
    jnz .cfc_done
    add rdx, 8
    add r10, 8
    sub rbx, 8
    ja .cfc_next
    xor eax, eax
.cfc_done:
    pop rcx
    pop rbx
    ret
