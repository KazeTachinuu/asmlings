# ----------------------------------------------------------------------
# Exercise 09: Multiplication
# ----------------------------------------------------------------------
#
# imulq multiplies the destination by the source:
#
#     imulq SOURCE, DESTINATION
#
# As with addq, the source can be a number or a register:
#
#     imulq $5, %rax      multiplies %rax by 5
#     imulq %rbx, %rax    multiplies %rax by %rbx
#
# TASK
#
# Calculate 7 x 8. Both values are already in registers.
# The result must end up in %rdi.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $7, %rdi
    movq $8, %rax

    imulq %rax, %rdi            # rdi = 7 * 8

    movq $SYS_exit, %rax
    syscall
