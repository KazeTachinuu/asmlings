# ----------------------------------------------------------------------
# Exercise 12: Division
# ----------------------------------------------------------------------
#
# divq divides the number in %rax by another register:
#
#     divq %rbx
#
#     %rax    after: the quotient, without decimals
#     %rdx    after: the remainder
#
# TASK
#
# You have 100 eggs. How many boxes of 6 can you fill? 16.
# This program does the division, but its quotient is enormous.
#
# 100 is in %rax, and 6 in %rcx. So what else did divq read?
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $1, %rdx               # left here by other code
    movq $100, %rax             # the eggs
    movq $6, %rcx               # the eggs in each box

    movq $0, %rdx               # the upper half of the number
    divq %rcx
    movq %rax, %rdi             # the quotient

    movq $SYS_exit, %rax
    syscall
