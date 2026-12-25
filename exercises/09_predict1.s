# ----------------------------------------------------------------------
# Exercise 09: Predict the Result
# ----------------------------------------------------------------------
#
# You can run a program without a computer: follow it line by line,
# and note the value of each register on paper.
#
# TASK
#
# Without running it, find the exit code.
# Write it in place of the question marks.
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
    movq $15, %rax
    subq %rax, %rdi
    addq $2, %rax

    movq $SYS_exit, %rax
    syscall
