.section .text

# Run a bash script and wait for it
# rdi = script path, rsi/rdx/rcx = arguments (0 ends the list early)
# Returns: 1 if the script succeeded, 0 otherwise
run_script:
    push rbx
    lea rbx, [rip + script_argv]
    lea rax, [rip + cmd_env]
    mov [rbx], rax
    lea rax, [rip + cmd_bash]
    mov [rbx + 8], rax
    mov [rbx + 16], rdi
    mov [rbx + 24], rsi
    mov [rbx + 32], rdx
    mov [rbx + 40], rcx
    mov qword ptr [rbx + 48], 0

    mov rax, SYS_FORK
    syscall
    test rax, rax
    js .script_failed
    jnz .script_wait

    mov edi, SIG_UNBLOCK
    call mask_resize
    lea rdi, [rip + cmd_env]
    mov rsi, rbx
    mov rdx, [rip + saved_envp]
    mov rax, SYS_EXECVE
    syscall
    mov rax, SYS_EXIT
    mov rdi, 1
    syscall

.script_wait:
    mov rdi, rax
    lea rsi, [rip + run_status]
    xor edx, edx
    xor r10d, r10d
    mov rax, SYS_WAIT4
    syscall
    test rax, rax
    js .script_failed
    cmp dword ptr [rip + run_status], 0
    jne .script_failed
    mov eax, 1
    pop rbx
    ret

.script_failed:
    xor eax, eax
    pop rbx
    ret
