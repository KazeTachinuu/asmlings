# ----------------------------------------------------------------------
# Exercise 28: Predict the Path
# ----------------------------------------------------------------------
#
# A conditional jump splits the program in two paths.
# Only one of them runs.
#
# TASK
#
# Without running it, what will the exit code be?
#
#     Prediction: ???
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $10, %rax
    movq $20, %rbx

    cmpq %rbx, %rax
    jge greater_or_equal

    addq %rbx, %rax
    jmp done

greater_or_equal:
    subq %rbx, %rax

done:
    movq %rax, %rdi
    movq $SYS_exit, %rax
    syscall
