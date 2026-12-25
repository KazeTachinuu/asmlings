# ----------------------------------------------------------------------
# Exercise 22: Comparing Values
# ----------------------------------------------------------------------
#
# cmpq compares two values. It subtracts the first from the second,
# forgets the result, and only sets flags in the CPU:
#
#     Zero Flag     the values are equal
#     Sign Flag     the result is negative
#     Carry Flag    the subtraction needed a borrow
#
# A conditional jump then reads those flags.
# je jumps if the values were equal.
#
# TASK
#
# The program compares %rdi with 50.
# Change its first value so that they are equal.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $50, %rdi
    cmpq $50, %rdi
    je equal

    movq $1, %rdi               # not equal
    jmp exit

equal:
    movq $0, %rdi               # equal

exit:
    movq $SYS_exit, %rax
    syscall
