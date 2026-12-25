.section .text
.global _start

_start:
    mov rbp, rsp                    # [rbp] = argc, [rbp + 8] = argv[0]
    mov rdi, [rbp]
    lea rax, [rbp + rdi*8 + 16]     # envp comes after argv and its NULL
    mov [rip + saved_envp], rax

    call init_output

    # A file name per process, so that two asmlings can run side by side
    mov rax, SYS_GETPID
    syscall
    mov rdi, rax
    call format_hex
    lea rdi, [rip + tmp_exe_pid]
    lea rsi, [rax + 2]              # without "0x"
    call str_copy

    lea rdi, [rip + tmp_log]
    lea rsi, [rip + tmp_exe]
    call str_copy
    lea rdi, [rip + tmp_log]
    lea rsi, [rip + ext_log]
    call str_append
    lea rdi, [rip + tmp_dir]
    lea rsi, [rip + tmp_exe]
    call str_copy
    lea rdi, [rip + tmp_dir]
    lea rsi, [rip + ext_dir]
    call str_append

    call catch_signals

    lea rbx, [rip + commands]
    cmp qword ptr [rbp], 1
    jle .main_run                   # no command: the first one, watch

.main_find:
    mov rdi, [rbx]
    test rdi, rdi
    jz .main_unknown
    mov rsi, [rbp + 16]
    call str_equals
    test eax, eax
    jnz .main_run
    add rbx, 16
    jmp .main_find

.main_run:
    mov rdi, [rbp]
    lea rsi, [rbp + 8]
    call [rbx + 8]
    mov edi, eax
    jmp .main_exit

.main_unknown:
    lea rdi, [rip + msg_unknown_cmd]
    call print_problem
    call cmd_help
    mov edi, 1
.main_exit:
    mov rax, SYS_EXIT
    syscall

.main_help:
    call cmd_help
    xor eax, eax
    ret

.section .data
.align 8
commands:
    .quad cmd_watch_str, cmd_watch
    .quad cmd_list_str, cmd_list
    .quad cmd_hint_str, cmd_hint
    .quad cmd_run_str, cmd_run
    .quad cmd_check_str, cmd_check
    .quad cmd_reset_str, cmd_reset
    .quad cmd_help_str, .main_help
    .quad cmd_h_str, .main_help
    .quad cmd_help_long_str, .main_help
    .quad 0
