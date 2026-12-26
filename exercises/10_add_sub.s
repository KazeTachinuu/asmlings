# ----------------------------------------------------------------------
# Exercise 10: Addition and Subtraction
# ----------------------------------------------------------------------
#
# addq adds, and subq subtracts:
#
#     addq %rcx, %rdx
#     subq $10, %rdx
#
# Each one takes two values, and writes the result
# in one of the two places. But in which one?
#
# TASK
#
# 50 people are on a train. 17 get on, then 25 get off.
# 42 should be left, but this program exits with 25.
#
# Find where the sum went, then fix one line.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $50, %rdi              # on the train
    movq $17, %rbx              # they get on

    addq %rdi, %rbx             # 50 + 17
    subq $25, %rdi              # they get off

    movq $SYS_exit, %rax
    syscall
