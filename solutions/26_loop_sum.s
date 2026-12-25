# ----------------------------------------------------------------------
# Exercise 26: Looping over an Array
# ----------------------------------------------------------------------
#
# An array is a row of values in memory.
# Each .quad takes 8 bytes, so element number i is at base + i x 8.
# The CPU can do that calculation:
#
#     movq (%rsi, %r8, 8), %rax
#
#     %rsi    the address of the array
#     %r8     the number of the element, from 0
#     8       the size of one element
#
# TASK
#
# Add up the four numbers. The sum is 50.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
numbers: .quad 10, 20, 15, 5    # 8 bytes each
count:   .quad 4

.section .text
_start:
    leaq numbers(%rip), %rsi    # address of the array
    movq count(%rip), %rcx      # how many are left
    xorl %edi, %edi             # sum
    xorl %r8d, %r8d             # index

sum_loop:
    movq (%rsi, %r8, 8), %rax   # numbers[r8]
    addq %rax, %rdi
    incq %r8
    decq %rcx                   # last: jnz reads its flags
    jnz sum_loop

    movq $SYS_exit, %rax
    syscall
