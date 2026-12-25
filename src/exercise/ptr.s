.section .text

# Get pointer to exercise at index rdi
# Returns pointer in rax
get_exercise_ptr:
    lea rax, [rip + exercises]
    imul rdi, rdi, EXERCISE_SIZE
    add rax, rdi
    ret

# Get index of exercise rdi
get_exercise_index:
    lea rax, [rip + exercises]
    sub rdi, rax
    mov rax, rdi
    xor edx, edx
    mov ecx, EXERCISE_SIZE
    div rcx
    ret
