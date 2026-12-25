# ----------------------------------------------------------------------
# Exercise 07: Subtraction
# ----------------------------------------------------------------------
#
# subq subtracts the source from the destination:
#
#     subq SOURCE, DESTINATION
#
# Mind the order:
#
#     subq $10, %rax    %rax becomes %rax - 10
#
# TASK
#
# %rdi contains 100. Make it 77 by subtracting from it.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $100, %rdi

    subq $23, %rdi              # 100 - 23 = 77

    movq $SYS_exit, %rax
    syscall
