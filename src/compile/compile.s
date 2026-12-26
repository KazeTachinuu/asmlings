.section .text

# Compile exercise using scripts/compile.sh
# %rdi = path
# Returns: 1 on success, 0 on failure. See print_log for the errors
compile_exercise:
    movq %rdi, %rsi
    leaq compile_script(%rip), %rdi
    leaq tmp_exe(%rip), %rdx
    xorl %ecx, %ecx                 # no mode: plain as + ld
    cmpb $0, test_use_gcc(%rip)
    je run_script
    leaq test_c_file(%rip), %rcx    # G with a C file
    cmpb $0, (%rcx)
    jne run_script
    leaq gcc_mode_str(%rip), %rcx   # G alone
    jmp run_script

# Keep the compiled exercise: exercises/35_shout.s -> build/shout
# %rdi = exercise path
# Returns: 1 if it was kept, with its new path in path_buf. 0 if there is none
keep_exe:
    pushq %rbx
    call get_filename_ptr
    leaq 3(%rax), %rbx              # skip the number
    movq $SYS_MKDIR, %rax           # fails if it is there already: fine
    leaq build_dir(%rip), %rdi
    movl $DIR_PERM, %esi
    syscall
    leaq path_buf(%rip), %rdi
    leaq build_dir(%rip), %rsi
    call str_copy
    leaq path_buf(%rip), %rdi
    movq %rbx, %rsi
    call str_append
    call str_len_path
    movb $0, -2(%rax)               # drop ".s"
    movq $SYS_RENAME, %rax
    leaq tmp_exe(%rip), %rdi
    leaq path_buf(%rip), %rsi
    syscall
    testq %rax, %rax
    setz %al
    movzbl %al, %eax
    popq %rbx
    ret

# Delete the compiled exercise and the log
remove_exe:
    movq $SYS_UNLINK, %rax
    leaq tmp_exe(%rip), %rdi
    syscall
    movq $SYS_UNLINK, %rax
    leaq tmp_log(%rip), %rdi
    syscall
    ret

# Print the table a script left in the log
print_log:
    leaq tmp_log(%rip), %rdi
    leaq discard_buffer(%rip), %rsi
    movl $4096, %edx
    call read_file
    leaq tip_no_log(%rip), %rdi
    testq %rax, %rax
    jle print_tip
    leaq discard_buffer(%rip), %rdi
    movl $LABEL_WIDTH, %esi
    jmp render_text
