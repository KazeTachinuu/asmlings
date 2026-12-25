# ----------------------------------------------------------------------
# Exercise 10: Multiplication
# ----------------------------------------------------------------------
#
# imulq multiplies the destination by the source:
#
#     imulq SOURCE, DESTINATION
#
# As with addq, the source can be a number or a register:
#
#     imulq $5, %rbx      multiplies %rbx by 5
#     imulq %rcx, %rbx    multiplies %rbx by %rcx
#
# TASK
#
# You have 6 boxes of 8 eggs, and 5 more eggs without a box.
# Exit with the total number of eggs: 53.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $6, %rdi               # boxes
    movq $8, %rax               # eggs in each box

    imulq %rax, %rdi            # 6 x 8 = 48
    addq $5, %rdi               # 48 + 5 = 53

    movq $SYS_exit, %rax
    syscall
