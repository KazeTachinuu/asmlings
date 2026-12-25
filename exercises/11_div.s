# ----------------------------------------------------------------------
# Exercise 11: Division
# ----------------------------------------------------------------------
#
# Division is unusual. You give divq only the divisor,
# and it uses fixed registers for everything else:
#
#     divq DIVISOR
#
#     %rdx and %rax    before: the number to divide, in two halves
#     %rax             after: the quotient, without decimals
#     %rdx             after: the remainder
#
# For a number that fits in %rax, the upper half must be 0.
# So always put 0 in %rdx first.
# The divisor cannot be a number: put it in another register.
#
# TASK
#
# You have 100 eggs. Calculate how many boxes of 6 you can fill: 16.
# The code already copies the quotient to %rdi.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $9, %rdx               # an old value: keep this line

    # YOUR CODE HERE

    movq %rax, %rdi             # the quotient
    movq $SYS_exit, %rax
    syscall
