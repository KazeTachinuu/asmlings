# ----------------------------------------------------------------------
# Exercise 16: Find the Bug
# ----------------------------------------------------------------------
#
# This program should calculate (10 + 5) x 4 and exit with 60,
# but it does not.
#
# When it fails, asmlings shows the registers at exit.
# Is the right value there, but in an unexpected place?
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
    movq $4, %rdx

    addq %rsi, %rdi
    imulq %rdx, %rdi            # the result goes to the second operand

    movq $SYS_exit, %rax
    syscall
