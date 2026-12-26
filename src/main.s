.section .text
.global _start

_start:
    movq %rsp, %rbp                 # (%rbp) = argc, 8(%rbp) = argv[0]
    movq (%rbp), %rdi
    leaq 16(%rbp, %rdi, 8), %rax    # envp comes after argv and its NULL
    movq %rax, saved_envp(%rip)

    call init_output

    # A file name per process, so that two asmlings can run side by side
    movq $SYS_GETPID, %rax
    syscall
    movq %rax, %rdi
    call format_hex
    leaq tmp_exe_pid(%rip), %rdi
    leaq 2(%rax), %rsi              # without "0x"
    call str_copy

    leaq tmp_log(%rip), %rdi
    leaq tmp_exe(%rip), %rsi
    call str_copy
    leaq tmp_log(%rip), %rdi
    leaq ext_log(%rip), %rsi
    call str_append
    leaq tmp_dir(%rip), %rdi
    leaq tmp_exe(%rip), %rsi
    call str_copy
    leaq tmp_dir(%rip), %rdi
    leaq ext_dir(%rip), %rsi
    call str_append

    call catch_signals

    leaq commands(%rip), %rbx
    cmpq $1, (%rbp)
    jle .main_run                   # no command: the first one, watch

.main_find:
    movq (%rbx), %rdi
    testq %rdi, %rdi
    jz .main_unknown
    movq 16(%rbp), %rsi
    call str_equals
    testl %eax, %eax
    jnz .main_run
    addq $16, %rbx
    jmp .main_find

.main_run:
    movq (%rbp), %rdi
    leaq 8(%rbp), %rsi
    call *8(%rbx)
    movl %eax, %edi
    jmp .main_exit

.main_unknown:
    leaq msg_unknown_cmd(%rip), %rdi
    call print_problem
    call cmd_help
    movl $1, %edi
.main_exit:
    movq $SYS_EXIT, %rax
    syscall

.main_help:
    call cmd_help
    xorl %eax, %eax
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
