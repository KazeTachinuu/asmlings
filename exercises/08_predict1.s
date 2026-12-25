# ----------------------------------------------------------------------
# Exercise 08: Predict the Result
# ----------------------------------------------------------------------
#
# Reading code matters as much as writing it.
# Follow the program line by line, and note the value of each register.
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
    movq $50, %rdi
    movq $30, %rax
    addq %rax, %rdi
    subq $15, %rdi
    addq $2, %rdi

    movq $SYS_exit, %rax
    syscall
