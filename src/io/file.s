.section .text

# Read a file into a buffer and null-terminate it
# %rdi = path, %rsi = buffer, %rdx = buffer size
# Returns: length, or negative on error (the buffer is then empty)
read_file:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rsi, %r12
    leaq -1(%rdx), %r13
    movb $0, (%r12)

    movq $SYS_OPEN, %rax
    xorl %esi, %esi                 # O_RDONLY
    xorl %edx, %edx
    syscall
    testq %rax, %rax
    js .rf_done
    movq %rax, %rbx

    movq $SYS_READ, %rax
    movq %rbx, %rdi
    movq %r12, %rsi
    movq %r13, %rdx
    syscall
    movq %rax, %r13
    testq %rax, %rax
    js .rf_close
    movb $0, (%r12, %rax)
.rf_close:
    movq %rbx, %rdi
    call close_fd
    movq %r13, %rax
.rf_done:
    popq %r13
    popq %r12
    popq %rbx
    ret

# %rdi = path, %rsi = bytes, %rdx = length
# Returns: 1 if it worked, 0 otherwise
write_file:
    pushq %rsi
    pushq %rdx
    movq $SYS_OPEN, %rax
    movl $O_WRONLY_CREAT_TRUNC, %esi
    movl $FILE_PERM_RW, %edx
    syscall
    popq %rdx
    popq %rsi
    testq %rax, %rax
    js .wf_failed
    movq %rax, %rdi
    movq $SYS_WRITE, %rax
    syscall
    call close_fd
    movl $1, %eax
    ret
.wf_failed:
    xorl %eax, %eax
    ret

# Build "<dir>NN.txt" in path_buf from an exercise path
# %rdi = exercise path, %rsi = directory with its trailing slash
build_numbered_path:
    pushq %rbx
    pushq %r12
    movq %rsi, %r12
    call get_filename_ptr
    movq %rax, %rbx
    leaq path_buf(%rip), %rdi
    movq %r12, %rsi
    call str_copy
    call str_len_path
    movw (%rbx), %cx                # the two digits
    movw %cx, (%rax)
    movb $0, 2(%rax)
    movq %rax, %rdi
    leaq ext_txt(%rip), %rsi
    call str_append
    popq %r12
    popq %rbx
    ret

# Build "<dir><filename>" in path_buf
# %rdi = exercise path, %rsi = directory with its trailing slash
build_named_path:
    pushq %rbx
    pushq %r12
    movq %rsi, %r12
    call get_filename_ptr
    movq %rax, %rbx
    leaq path_buf(%rip), %rdi
    movq %r12, %rsi
    call str_copy
    leaq path_buf(%rip), %rdi
    movq %rbx, %rsi
    call str_append
    popq %r12
    popq %rbx
    ret

# Returns: pointer to the end of path_buf
str_len_path:
    leaq path_buf(%rip), %rdi
    call str_len
    addq %rdi, %rax
    ret

# %edi = file descriptor
close_fd:
    movq $SYS_CLOSE, %rax
    syscall
    ret
