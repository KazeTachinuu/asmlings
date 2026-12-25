.section .text

# Read a file into a buffer and null-terminate it
# rdi = path, rsi = buffer, rdx = buffer size
# Returns: length, or negative on error (the buffer is then empty)
read_file:
    push rbx
    push r12
    push r13
    mov r12, rsi
    lea r13, [rdx - 1]
    mov byte ptr [r12], 0

    mov rax, SYS_OPEN
    xor esi, esi                    # O_RDONLY
    xor edx, edx
    syscall
    test rax, rax
    js .rf_done
    mov rbx, rax

    mov rax, SYS_READ
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    syscall
    mov r13, rax
    test rax, rax
    js .rf_close
    mov byte ptr [r12 + rax], 0
.rf_close:
    mov rdi, rbx
    call close_fd
    mov rax, r13
.rf_done:
    pop r13
    pop r12
    pop rbx
    ret

# Build "<dir>NN.txt" in path_buf from an exercise path
# rdi = exercise path, rsi = directory with its trailing slash
build_numbered_path:
    push rbx
    push r12
    mov r12, rsi
    call get_filename_ptr
    mov rbx, rax
    lea rdi, [rip + path_buf]
    mov rsi, r12
    call str_copy
    call str_len_path
    mov cx, [rbx]                   # the two digits
    mov [rax], cx
    mov byte ptr [rax + 2], 0
    mov rdi, rax
    lea rsi, [rip + ext_txt]
    call str_append
    pop r12
    pop rbx
    ret

# Build "<dir><filename>" in path_buf
# rdi = exercise path, rsi = directory with its trailing slash
build_named_path:
    push rbx
    push r12
    mov r12, rsi
    call get_filename_ptr
    mov rbx, rax
    lea rdi, [rip + path_buf]
    mov rsi, r12
    call str_copy
    lea rdi, [rip + path_buf]
    mov rsi, rbx
    call str_append
    pop r12
    pop rbx
    ret

# Returns: pointer to the end of path_buf
str_len_path:
    lea rdi, [rip + path_buf]
    call str_len
    add rax, rdi
    ret

# edi = file descriptor
close_fd:
    mov rax, SYS_CLOSE
    syscall
    ret
