.section .text

# Collect what the exercise prints. %r12 = child pid

# Read whatever the exercise printed so far
# %edi = how long to wait for something, in ms
# Returns: number of streams that had data or closed
drain_output:
    pushq %rbx
    movl %edi, %edx
    movq $SYS_POLL, %rax
    leaq run_fds(%rip), %rdi
    movl $2, %esi
    syscall
    movq %rax, %rbx
    testq %rax, %rax
    jle .do_done
    leaq run_fds(%rip), %rdi
    leaq actual_output(%rip), %rsi
    leaq actual_out_len(%rip), %rdx
    call drain_stream
    leaq run_fds+8(%rip), %rdi
    leaq actual_stderr(%rip), %rsi
    leaq actual_err_len(%rip), %rdx
    call drain_stream
.do_done:
    movq %rbx, %rax
    popq %rbx
    ret

# %rdi = pollfd, %rsi = buffer, %rdx = pointer to its length
drain_stream:
    pushq %rbx
    pushq %r12
    cmpw $0, 6(%rdi)                # revents
    je .ds_done
    movq %rdi, %rbx
    movq %rdx, %r12
    movq (%r12), %rcx
    addq %rcx, %rsi
    movl $OUTPUT_MAX_LEN, %edx
    subq %rcx, %rdx
    jnz .ds_read
    leaq discard_buffer(%rip), %rsi # full: keep the pipe moving, drop the rest
    movl $4096, %edx
    leaq run_time(%rip), %r12       # scratch, the count is not wanted
.ds_read:
    movq $SYS_READ, %rax
    movl (%rbx), %edi
    syscall
    cmpq $-EAGAIN, %rax
    je .ds_done                     # nothing, see watch_pipe
    testq %rax, %rax
    jle .ds_eof
    addq %rax, (%r12)
    jmp .ds_done
.ds_eof:
    movl (%rbx), %edi
    call close_fd
    movl $-1, (%rbx)                # poll ignores negative fds
.ds_done:
    popq %r12
    popq %rbx
    ret

# The exercise is dead: read what is left in the pipes and close them
finish_output:
    movq $SYS_KILL, %rax
    movq %r12, %rdi
    negq %rdi                       # the whole group
    movl $SIGKILL, %esi
    syscall
    xorl %edi, %edi
    call drain_output
    testq %rax, %rax
    jg finish_output
    movl run_fds(%rip), %edi
    call close_fd
    movl run_fds+8(%rip), %edi
    jmp close_fd
