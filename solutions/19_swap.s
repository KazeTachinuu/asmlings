# ----------------------------------------------------------------------
# Exercise 19: Writing Memory
# ----------------------------------------------------------------------
#
# With a label as the destination, movq writes to memory:
#
#     movq %rax, label(%rip)
#
# It cannot copy from memory to memory: go through a register.
#
# TASK
#
# Swap the values of a and b. The program then exits with a - b,
# which is 10 only if both have changed.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
a: .quad 10
b: .quad 20

.section .text
_start:
    movq a(%rip), %rax
    movq b(%rip), %rcx
    movq %rcx, a(%rip)
    movq %rax, b(%rip)

    movq a(%rip), %rdi
    subq b(%rip), %rdi
    movq $SYS_exit, %rax
    syscall
