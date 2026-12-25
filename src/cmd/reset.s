.section .text

# Reset command - restore the original version of an exercise
# rdi = argc, rsi = argv
# Returns: exit status
cmd_reset:
    push rbx
    lea rdx, [rip + msg_reset_usage]
    call exercise_from_args
    mov rsi, rax
    test rax, rax
    jz .rst_done
    lea rdi, [rip + reset_script]
    xor edx, edx
    call run_script
.rst_done:
    xor eax, 1                      # success 1 -> status 0
    pop rbx
    ret
