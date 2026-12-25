# ----------------------------------------------------------------------
# Exercise 18: Reading Memory
# ----------------------------------------------------------------------
#
# Registers are few. Most data lives in memory,
# where a label gives a name to an address.
# The .data section holds values that exist when the program starts.
#
# To read the value stored at a label:
#
#     movq label(%rip), %rax
#
# %rip is the address of the next instruction.
# The label is found by its distance from there,
# so the program works wherever Linux loads it.
#
# TASK
#
# Load the value stored at secret into %rdi.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
secret: .quad 42

.section .text
_start:
    movq secret(%rip), %rdi

    movq $SYS_exit, %rax
    syscall
