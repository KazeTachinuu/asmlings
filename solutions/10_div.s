# ----------------------------------------------------------------------
# Exercise 10: Division
# ----------------------------------------------------------------------
#
# Division is unusual. You give divq only the divisor,
# and it uses fixed registers for everything else:
#
#     divq DIVISOR
#
#     %rdx and %rax    before: the number to divide, in two halves
#     %rax             after: the quotient
#     %rdx             after: the remainder
#
# For a number that fits in %rax, the upper half must be 0.
# So always clear %rdx first. The divisor must be in another register.
#
# TASK
#
# Calculate 100 / 4. The code already copies the quotient to %rdi.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $100, %rax             # dividend
    movq $0, %rdx               # upper half of the dividend
    movq $4, %rcx               # divisor
    divq %rcx                   # rax = 25, rdx = 0

    movq %rax, %rdi
    movq $SYS_exit, %rax
    syscall
