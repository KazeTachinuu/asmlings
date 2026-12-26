.section .text

# Get pointer to exercise at index %rdi
# Returns pointer in %rax
get_exercise_ptr:
    leaq exercises(%rip), %rax
    imulq $EXERCISE_SIZE, %rdi, %rdi
    addq %rdi, %rax
    ret

# Get index of exercise %rdi
get_exercise_index:
    leaq exercises(%rip), %rax
    subq %rax, %rdi
    movq %rdi, %rax
    xorl %edx, %edx
    movl $EXERCISE_SIZE, %ecx
    divq %rcx
    ret
