.section .text

# Collect what the exercise prints. r12 = child pid

# Read whatever the exercise printed so far
# edi = how long to wait for something, in ms
# Returns: number of streams that had data or closed
drain_output:
    push rbx
    mov edx, edi
    mov rax, SYS_POLL
    lea rdi, [rip + run_fds]
    mov esi, 2
    syscall
    mov rbx, rax
    test rax, rax
    jle .do_done
    lea rdi, [rip + run_fds]
    lea rsi, [rip + actual_output]
    lea rdx, [rip + actual_out_len]
    call drain_stream
    lea rdi, [rip + run_fds + 8]
    lea rsi, [rip + actual_stderr]
    lea rdx, [rip + actual_err_len]
    call drain_stream
.do_done:
    mov rax, rbx
    pop rbx
    ret

# rdi = pollfd, rsi = buffer, rdx = pointer to its length
drain_stream:
    push rbx
    push r12
    cmp word ptr [rdi + 6], 0       # revents
    je .ds_done
    mov rbx, rdi
    mov r12, rdx
    mov rcx, [r12]
    add rsi, rcx
    mov edx, OUTPUT_MAX_LEN
    sub rdx, rcx
    jnz .ds_read
    lea rsi, [rip + discard_buffer] # full: keep the pipe moving, drop the rest
    mov edx, 4096
    lea r12, [rip + run_time]       # scratch, the count is not wanted
.ds_read:
    mov rax, SYS_READ
    mov edi, [rbx]
    syscall
    cmp rax, -EAGAIN
    je .ds_done                     # nothing, see watch_pipe
    test rax, rax
    jle .ds_eof
    add [r12], rax
    jmp .ds_done
.ds_eof:
    mov edi, [rbx]
    call close_fd
    mov dword ptr [rbx], -1         # poll ignores negative fds
.ds_done:
    pop r12
    pop rbx
    ret

# The exercise is dead: read what is left in the pipes and close them
finish_output:
    mov rax, SYS_KILL
    mov rdi, r12
    neg rdi                         # the whole group
    mov esi, SIGKILL
    syscall
    xor edi, edi
    call drain_output
    test rax, rax
    jg finish_output
    mov edi, [rip + run_fds]
    call close_fd
    mov edi, [rip + run_fds + 8]
    jmp close_fd
