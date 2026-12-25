# ----------------------------------------------------------------------
# Exercise 16: Reading Memory
# ----------------------------------------------------------------------
#
# Registers are few, so most data lives in memory.
# The .data section holds values that the program can read and change:
#
#     age: .quad 30    one number of 8 bytes, the size of a register
#
# You know how to get an address. This reads the value stored there:
#
#     leaq age(%rip), %rbx    %rbx = the address of age
#     movq age(%rip), %rbx    %rbx = 30
#
# TASK
#
# A ticket has a price, and you buy several of them.
# Both numbers are in memory. Exit with the total cost: 42.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
price: .quad 14
count: .quad 3

.section .text
_start:
    movq price(%rip), %rdi
    movq count(%rip), %rax
    imulq %rax, %rdi            # 14 x 3 = 42

    movq $SYS_exit, %rax        # exit reads its code from %rdi
    syscall
