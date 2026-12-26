# ----------------------------------------------------------------------
# Exercise 15: Reading Memory
# ----------------------------------------------------------------------
#
# Registers are few, so most data lives in memory.
# The .data section holds values that can change:
#
#     age: .quad 30              one number of 8 bytes
#
# Two instructions can use its label, but not for the same thing:
#
#     leaq age(%rip), %rcx
#     movq age(%rip), %rcx
#
# TASK
#
# You buy 3 tickets at the price in memory, 14.
# The program should exit with 42.
# Find what %rbx really holds, then fix it.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
price: .quad 14

.section .text
_start:
    movq price(%rip), %rbx      # the price
    movq $3, %rdi               # how many tickets
    imulq %rbx, %rdi

    movq $SYS_exit, %rax
    syscall
