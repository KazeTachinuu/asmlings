# ----------------------------------------------------------------------
# Exercise 37: The Stack
# ----------------------------------------------------------------------
#
# There are only 16 registers. When you need more room,
# you can put values on the stack, a place in memory:
#
#     pushq %rbx    puts a copy of %rbx on the stack
#     popq %rbx     takes one value back, into %rbx
#
# %rsp holds the address of the next value that popq will take.
#
# TASK
#
# The program pushes 42, then 99. Then it takes both back,
# to exit with 99 - 42, which is 57. But it does not.
#
# What did each popq really take? Fix the program.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    pushq $42
    pushq $99

    popq %rdi                   # 99, the last one pushed
    popq %rbx                   # 42
    subq %rbx, %rdi             # 99 - 42

    movq $SYS_exit, %rax
    syscall
