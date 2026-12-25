# ----------------------------------------------------------------------
# Exercise 12: The Remainder
# ----------------------------------------------------------------------
#
# One division gives two results, and often both are useful.
#
# A film lasts 135 minutes. How long is it in hours and minutes?
# Divide by 60:
#
#     %rax    the quotient: hours
#     %rdx    the remainder: minutes
#
# An exit code is a single number, so we put the two side by side:
# hours x 100 + minutes. For 1 hour and 20 minutes, it is 120.
#
# TASK
#
# Exit with the length of the film, written this way: 215.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $135, %rax             # minutes
    movq $5, %rdx               # an old value: keep this line

    movq $0, %rdx               # upper half of the number to divide
    movq $60, %rcx
    divq %rcx                   # rax = 2 hours, rdx = 15 minutes

    imulq $100, %rax            # 200
    addq %rdx, %rax             # 215
    movq %rax, %rdi

    movq $SYS_exit, %rax        # exit reads its code from %rdi
    syscall
