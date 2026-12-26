# ----------------------------------------------------------------------
# Exercise 13: Find the Bug
# ----------------------------------------------------------------------
#
# This program should calculate (10 + 5) x 3 and exit with 45,
# but it does not.
#
# To find a bug, do not change lines until it works.
# Ask three questions:
#
#     1. What did I expect?                 45 in %rdi
#     2. What do I see?                     look at the registers
#     3. Which line makes the difference?   follow the values
#
# TASK
#
# Find the line that is wrong, and fix it.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $10, %rdi
    movq $5, %rsi
    movq $3, %rdx

    addq %rsi, %rdi
    imulq %rdx, %rdi            # the result goes to the destination

    movq $SYS_exit, %rax
    syscall
