.section .text

# Look inside an exercise that ptrace has stopped. %r12 = child pid

# %edi = request, %r10 = data
ptrace_child:
    movq $SYS_PTRACE, %rax
    movq %r12, %rsi
    xorl %edx, %edx
    syscall
    ret

save_regs:
    movl $PTRACE_GETREGS, %edi
    leaq run_regs(%rip), %r10
    call ptrace_child
    testq %rax, %rax
    js .sr_done
    movq $1, run_has_regs(%rip)
.sr_done:
    ret

# Remember the first system call that fails, and why
save_syscall:
    movq $SYS_PTRACE, %rax
    movl $PTRACE_SYSCALL_INFO, %edi
    movq %r12, %rsi
    movl $SYSCALL_INFO_SIZE, %edx
    leaq run_syscall_info(%rip), %r10
    syscall
    testq %rax, %rax
    jle .sy_done
    # struct ptrace_syscall_info: what at 0, then number or result at 24
    movq run_syscall_info+24(%rip), %rax
    cmpb $1, run_syscall_info(%rip)
    jne .sy_result
    movq %rax, run_syscall(%rip)
    cmpq $SYS_WRITE, %rax
    jne .sy_done
    movq $1, run_did_write(%rip)
    ret
.sy_result:
    cmpb $0, run_syscall_info+32(%rip)              # is_error
    je .sy_done
    cmpq $0, run_failed_error(%rip)
    jne .sy_done
    negq %rax
    movq %rax, run_failed_error(%rip)
    movq run_syscall(%rip), %rax
    movq %rax, run_failed_syscall(%rip)
.sy_done:
    ret

# Copy the variables of the exercise: the writable part of the program
save_data:
    cmpb $0, test_use_gcc(%rip)
    jne .sd_done
    movq exe_path(%rip), %rdi
    leaq discard_buffer(%rip), %rsi
    movl $1024, %edx
    call read_file
    cmpq $64, %rax
    jl .sd_done
    # ELF program headers: 56 bytes each, their number at 56, first one at 64
    movzwl discard_buffer+56(%rip), %ecx
    leaq discard_buffer+64(%rip), %rdx
.sd_header:
    decl %ecx
    js .sd_done
    cmpl $1, (%rdx)                 # PT_LOAD
    jne .sd_next
    testl $2, 4(%rdx)               # PF_W
    jnz .sd_found
.sd_next:
    addq $56, %rdx
    jmp .sd_header
.sd_found:
    movq 16(%rdx), %rsi             # address
    movq 40(%rdx), %rcx             # size
    movq %rsi, run_data_address(%rip)
    movq %rcx, run_data_size(%rip)
    movl $DATA_MAX, %eax
    cmpq %rax, %rcx
    cmova %rax, %rcx
    leaq run_data(%rip), %rdi
    call copy_from_child
    jne .sd_done
    movq %rcx, run_data_len(%rip)
.sd_done:
    ret

# Copy the last values the exercise pushed and did not pop
save_stack:
    cmpq $0, run_has_regs(%rip)
    je .ss_done
    movq run_regs+REG_RSP(%rip), %rsi
    movq run_start_rsp(%rip), %r9
    subq %rsi, %r9
    jle .ss_done                    # empty, or popped too much
    testq $7, %r9
    jnz .ss_done
    shrq $3, %r9                    # values in all
    movl $STACK_MAX, %ecx
    cmpq %rcx, %r9
    cmovb %r9, %rcx
    shlq $3, %rcx

    leaq run_stack(%rip), %rdi
    call copy_from_child
    jne .ss_done
    movq %r9, run_stack_count(%rip)
.ss_done:
    ret

# Copy 8 bytes at a time: every kernel allows it, unlike process_vm_readv
# %rdi = our buffer, %rsi = address in the child, %rcx = length
# Keeps %r9 and %rcx
# Returns: ZF set if everything was copied
copy_from_child:
    pushq %rbx
    pushq %rcx                      # syscall overwrites it
    movq %rcx, %rbx                 # bytes left
    movq %rdi, %r10                 # to
    movq %rsi, %rdx                 # from
    movq %r12, %rsi
.cfc_next:
    movq $SYS_PTRACE, %rax
    movl $PTRACE_PEEKDATA, %edi
    syscall
    testq %rax, %rax
    jnz .cfc_done
    addq $8, %rdx
    addq $8, %r10
    subq $8, %rbx
    ja .cfc_next
    xorl %eax, %eax
.cfc_done:
    popq %rcx
    popq %rbx
    ret
