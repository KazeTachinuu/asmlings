.section .text

# Compile exercise using scripts/compile.sh
# rdi = path
# Returns: 1 on success, 0 on failure. See print_log for the errors
compile_exercise:
    mov rsi, rdi
    lea rdi, [rip + compile_script]
    lea rdx, [rip + tmp_exe]
    xor ecx, ecx                    # no mode: plain as + ld
    cmp byte ptr [rip + test_use_gcc], 0
    je run_script
    lea rcx, [rip + test_c_file]    # G with a C file
    cmp byte ptr [rcx], 0
    jne run_script
    lea rcx, [rip + gcc_mode_str]   # G alone
    jmp run_script

# Keep the compiled exercise: exercises/35_shout.s -> build/shout
# rdi = exercise path
# Returns: 1 if it was kept, with its new path in path_buf. 0 if there is none
keep_exe:
    push rbx
    call get_filename_ptr
    lea rbx, [rax + 3]              # skip the number
    mov rax, SYS_MKDIR              # fails if it is there already: fine
    lea rdi, [rip + build_dir]
    mov esi, DIR_PERM
    syscall
    lea rdi, [rip + path_buf]
    lea rsi, [rip + build_dir]
    call str_copy
    lea rdi, [rip + path_buf]
    mov rsi, rbx
    call str_append
    call str_len_path
    mov byte ptr [rax - 2], 0       # drop ".s"
    mov rax, SYS_RENAME
    lea rdi, [rip + tmp_exe]
    lea rsi, [rip + path_buf]
    syscall
    test rax, rax
    setz al
    movzx eax, al
    pop rbx
    ret

# Delete the compiled exercise and the log
remove_exe:
    mov rax, SYS_UNLINK
    lea rdi, [rip + tmp_exe]
    syscall
    mov rax, SYS_UNLINK
    lea rdi, [rip + tmp_log]
    syscall
    ret

# Print the table a script left in the log
print_log:
    lea rdi, [rip + tmp_log]
    lea rsi, [rip + discard_buffer]
    mov edx, 4096
    call read_file
    lea rdi, [rip + tip_no_log]
    test rax, rax
    jle print_tip
    lea rdi, [rip + discard_buffer]
    mov esi, LABEL_WIDTH
    jmp render_text
