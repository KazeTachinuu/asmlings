.section .text

# %rdi = index
# Returns: the exercise
get_exercise_ptr:
    leaq exercises(%rip), %rax
    imulq $EXERCISE_SIZE, %rdi, %rdi
    addq %rdi, %rax
    ret

# %rdi = exercise
# Returns: its index
get_exercise_index:
    leaq exercises(%rip), %rax
    subq %rax, %rdi
    movq %rdi, %rax
    xorl %edx, %edx
    movl $EXERCISE_SIZE, %ecx
    divq %rcx
    ret
