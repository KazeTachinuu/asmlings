# ----------------------------------------------------------------------
# Exercise 16: Writing Memory
# ----------------------------------------------------------------------
#
# With a label as the destination, movq writes to memory:
#
#     movq %rbx, label(%rip)
#
# TASK
#
# This program should swap a and b, then exit with a - b,
# which must be 10. But it exits with 0.
#
# asmlings shows the two variables at the end.
# Find when things go wrong, then fix it.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
a: .quad 10
b: .quad 20

.section .text
_start:
    # Swap a and b
    movq a(%rip), %rcx          # read both values first
    movq b(%rip), %rax
    movq %rax, a(%rip)
    movq %rcx, b(%rip)

    # Exit with a - b (this part is correct)
    movq a(%rip), %rdi
    movq b(%rip), %rax
    subq %rax, %rdi
    movq $SYS_exit, %rax
    syscall
