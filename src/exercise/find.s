.section .text

# Find the first exercise that does not pass, running them in order
# Returns: pointer or 0
find_incomplete:
    push rbx
    xor ebx, ebx
.fi_loop:
    cmp rbx, [rip + exercise_count]
    jge .fi_none
    mov rdi, rbx
    call get_exercise_ptr
    push rax
    mov rdi, rax
    call check_exercise
    pop rdi
    cmp eax, STATE_PASSED
    jne .fi_found
    inc rbx
    jmp .fi_loop
.fi_found:
    mov rax, rdi
    pop rbx
    ret
.fi_none:
    xor eax, eax
    pop rbx
    ret

# "Checking your progress   12/48". rbx = exercises already checked
print_scanning:
    cmp byte ptr [rip + stdout_is_tty], 0
    je .psc_done
    lea rdi, [rip + clear_line]
    call print_str
    lea rdi, [rip + msg_scanning]
    call print_str
    mov rdi, rbx
    call print_number
    lea rdi, [rip + msg_slash]
    call print_str
    mov rdi, [rip + exercise_count]
    jmp print_number
.psc_done:
    ret

# Check every exercise and record the states
check_all:
    push rbx
    push r12
    xor ebx, ebx
.ca_loop:
    cmp rbx, [rip + exercise_count]
    jge .ca_done
    call print_scanning
    mov rdi, rbx
    call get_exercise_ptr
    mov rdi, rax
    call check_exercise
    inc rbx
    jmp .ca_loop
.ca_done:
    lea rdi, [rip + clear_line]
    cmp byte ptr [rip + stdout_is_tty], 0
    je .ca_quiet
    call print_str
.ca_quiet:
    call remove_exe
    pop r12
    pop rbx
    ret

# Returns: number of exercises whose recorded state is "passed"
count_passed:
    xor eax, eax
    lea rdi, [rip + exercises + MAX_PATH]
    mov rcx, [rip + exercise_count]
.cp_loop:
    test rcx, rcx
    jz .cp_done
    cmp byte ptr [rdi], STATE_PASSED
    jne .cp_next
    inc rax
.cp_next:
    add rdi, EXERCISE_SIZE
    dec rcx
    jmp .cp_loop
.cp_done:
    ret

# First exercise not recorded as passed, searching from index rdi and wrapping
# Returns: pointer, or 0 if all passed
next_unsolved:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, [rip + exercise_count]
.nu_loop:
    test r12, r12
    jz .nu_none
    cmp rbx, [rip + exercise_count]
    jl .nu_check
    xor ebx, ebx
.nu_check:
    mov rdi, rbx
    call get_exercise_ptr
    cmp byte ptr [rax + MAX_PATH], STATE_PASSED
    jne .nu_done
    inc rbx
    dec r12
    jmp .nu_loop
.nu_none:
    xor eax, eax
.nu_done:
    pop r12
    pop rbx
    ret

# Find exercise by name: "05_registers.s", with or without the folder, the
# number and the ".s"
# rdi = name, Returns: pointer or 0
find_exercise_by_name:
    push rbx
    push r12
    push r13
    call get_filename_ptr
    mov r12, rax
    xor ebx, ebx
.febn_name_loop:
    cmp rbx, [rip + exercise_count]
    jge .febn_name_none
    mov rdi, rbx
    call get_exercise_ptr
    mov rdi, rax
    call get_filename_ptr
    mov r13, rax
    mov rdi, rax
    call name_matches
    test eax, eax
    jnz .febn_name_found
    lea rdi, [r13 + 3]              # after "05_"
    call name_matches
    test eax, eax
    jnz .febn_name_found
    inc rbx
    jmp .febn_name_loop
.febn_name_none:
    xor eax, eax
    jmp .febn_name_done
.febn_name_found:
    mov rdi, rbx
    call get_exercise_ptr
.febn_name_done:
    pop r13
    pop r12
    pop rbx
    ret

# Compare a file name (rdi) with the name searched (r12). ".s" is optional.
# Returns: 1 if they match
name_matches:
    mov rsi, r12
.nm_loop:
    mov al, [rsi]
    test al, al
    jz .nm_end
    cmp al, [rdi]
    jne .nm_differ
    inc rdi
    inc rsi
    jmp .nm_loop
.nm_differ:
    xor eax, eax
    ret
.nm_end:
    cmp rsi, r12
    je .nm_differ                   # empty name
    cmp byte ptr [rdi], 0
    mov eax, 1
    je .nm_done
    lea rsi, [rip + ext_s]          # is only ".s" left?
    jmp str_equals
.nm_done:
    ret

# Find exercise by number: "5" and "05" both work
# rdi = number string, Returns: pointer or 0
find_exercise_by_num:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    call parse_decimal
    cmp rdi, rbx
    je .febn_none                   # no digit
    cmp byte ptr [rdi], 0
    jne .febn_none                  # something after the digits
    mov r12d, eax
    xor ebx, ebx
.febn_loop:
    cmp rbx, [rip + exercise_count]
    jge .febn_none
    mov rdi, rbx
    call get_exercise_ptr
    mov r13, rax
    mov rdi, rax
    call get_filename_ptr
    mov rdi, rax
    call parse_decimal
    cmp eax, r12d
    mov rax, r13
    je .febn_done
    inc rbx
    jmp .febn_loop
.febn_none:
    xor eax, eax
.febn_done:
    pop r13
    pop r12
    pop rbx
    ret
