.section .text

# Find the first exercise that does not pass, running them in order
# Returns: pointer or 0
find_incomplete:
    pushq %rbx
    xorl %ebx, %ebx
.fi_loop:
    cmpq exercise_count(%rip), %rbx
    jge .fi_none
    movq %rbx, %rdi
    call get_exercise_ptr
    pushq %rax
    movq %rax, %rdi
    call check_exercise
    popq %rdi
    cmpl $STATE_PASSED, %eax
    jne .fi_found
    incq %rbx
    jmp .fi_loop
.fi_found:
    movq %rdi, %rax
    popq %rbx
    ret
.fi_none:
    xorl %eax, %eax
    popq %rbx
    ret

# "Checking your progress   12/48". %rbx = exercises already checked
print_scanning:
    cmpb $0, stdout_is_tty(%rip)
    je .psc_done
    leaq clear_line(%rip), %rdi
    call print_str
    leaq msg_scanning(%rip), %rdi
    call print_str
    movq %rbx, %rdi
    call print_number
    leaq msg_slash(%rip), %rdi
    call print_str
    movq exercise_count(%rip), %rdi
    jmp print_number
.psc_done:
    ret

# Check every exercise and record the states
check_all:
    pushq %rbx
    pushq %r12
    xorl %ebx, %ebx
.ca_loop:
    cmpq exercise_count(%rip), %rbx
    jge .ca_done
    call print_scanning
    movq %rbx, %rdi
    call get_exercise_ptr
    movq %rax, %rdi
    call check_exercise
    incq %rbx
    jmp .ca_loop
.ca_done:
    leaq clear_line(%rip), %rdi
    cmpb $0, stdout_is_tty(%rip)
    je .ca_quiet
    call print_str
.ca_quiet:
    call remove_exe
    popq %r12
    popq %rbx
    ret

# Returns: number of exercises whose recorded state is "passed"
count_passed:
    xorl %eax, %eax
    leaq exercises+MAX_PATH(%rip), %rdi
    movq exercise_count(%rip), %rcx
.cp_loop:
    testq %rcx, %rcx
    jz .cp_done
    cmpb $STATE_PASSED, (%rdi)
    jne .cp_next
    incq %rax
.cp_next:
    addq $EXERCISE_SIZE, %rdi
    decq %rcx
    jmp .cp_loop
.cp_done:
    ret

# First exercise not recorded as passed, searching from index %rdi and wrapping
# Returns: pointer, or 0 if all passed
next_unsolved:
    pushq %rbx
    pushq %r12
    movq %rdi, %rbx
    movq exercise_count(%rip), %r12
.nu_loop:
    testq %r12, %r12
    jz .nu_none
    cmpq exercise_count(%rip), %rbx
    jl .nu_check
    xorl %ebx, %ebx
.nu_check:
    movq %rbx, %rdi
    call get_exercise_ptr
    cmpb $STATE_PASSED, MAX_PATH(%rax)
    jne .nu_done
    incq %rbx
    decq %r12
    jmp .nu_loop
.nu_none:
    xorl %eax, %eax
.nu_done:
    popq %r12
    popq %rbx
    ret

# Find exercise by name: "05_registers.s", with or without the folder, the
# number and the ".s"
# %rdi = name, Returns: pointer or 0
find_exercise_by_name:
    pushq %rbx
    pushq %r12
    pushq %r13
    call get_filename_ptr
    movq %rax, %r12
    xorl %ebx, %ebx
.febn_name_loop:
    cmpq exercise_count(%rip), %rbx
    jge .febn_name_none
    movq %rbx, %rdi
    call get_exercise_ptr
    movq %rax, %rdi
    call get_filename_ptr
    movq %rax, %r13
    movq %rax, %rdi
    call name_matches
    testl %eax, %eax
    jnz .febn_name_found
    leaq 3(%r13), %rdi              # after "05_"
    call name_matches
    testl %eax, %eax
    jnz .febn_name_found
    incq %rbx
    jmp .febn_name_loop
.febn_name_none:
    xorl %eax, %eax
    jmp .febn_name_done
.febn_name_found:
    movq %rbx, %rdi
    call get_exercise_ptr
.febn_name_done:
    popq %r13
    popq %r12
    popq %rbx
    ret

# Compare a file name (%rdi) with the name searched (%r12). ".s" is optional.
# Returns: 1 if they match
name_matches:
    movq %r12, %rsi
.nm_loop:
    movb (%rsi), %al
    testb %al, %al
    jz .nm_end
    cmpb (%rdi), %al
    jne .nm_differ
    incq %rdi
    incq %rsi
    jmp .nm_loop
.nm_differ:
    xorl %eax, %eax
    ret
.nm_end:
    cmpq %r12, %rsi
    je .nm_differ                   # empty name
    cmpb $0, (%rdi)
    movl $1, %eax
    je .nm_done
    leaq ext_s(%rip), %rsi          # is only ".s" left?
    jmp str_equals
.nm_done:
    ret

# Find exercise by number: "5" and "05" both work
# %rdi = number string, Returns: pointer or 0
find_exercise_by_num:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rdi, %rbx
    call parse_decimal
    cmpq %rbx, %rdi
    je .febn_none                   # no digit
    cmpb $0, (%rdi)
    jne .febn_none                  # something after the digits
    movl %eax, %r12d
    xorl %ebx, %ebx
.febn_loop:
    cmpq exercise_count(%rip), %rbx
    jge .febn_none
    movq %rbx, %rdi
    call get_exercise_ptr
    movq %rax, %r13
    movq %rax, %rdi
    call get_filename_ptr
    movq %rax, %rdi
    call parse_decimal
    cmpl %r12d, %eax
    movq %r13, %rax
    je .febn_done
    incq %rbx
    jmp .febn_loop
.febn_none:
    xorl %eax, %eax
.febn_done:
    popq %r13
    popq %r12
    popq %rbx
    ret
