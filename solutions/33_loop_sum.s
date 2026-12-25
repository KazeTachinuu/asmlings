# ----------------------------------------------------------------------
# Exercise 33: Looping over an Array
# ----------------------------------------------------------------------
#
# Four numbers are side by side in memory: this is an array.
# Each .quad takes 8 bytes, so they are at distance 0, 8, 16 and 24.
#
# The form you used with leaq finds the right one.
# With movq, it reads the memory there:
#
#     movq (%rbx, %rdx, 8), %rax
#
#     %rbx    the address of the array
#     %rdx    the index, which counts the numbers: 0, 1, 2...
#     8       the size of one number, in bytes
#
# To go to the next number, add 1 to the index:
#
#     incq %rdx          adds 1 to %rdx, and sets the flags
#
# Add 1, not 8: the scale already multiplies by 8.
#
# TASK
#
# Add up the four numbers in %rdi. The exit code must be 50.
# The registers are ready: write the loop.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
numbers: .quad 10, 20, 15, 5    # 8 bytes each
count:   .quad 4

.section .text
_start:
    leaq numbers(%rip), %rsi    # the address of the array
    movq count(%rip), %rcx      # how many are left
    xorl %edi, %edi             # the sum
    xorl %r8d, %r8d             # the index (lower half of %r8)

next_number:
    movq (%rsi, %r8, 8), %rax
    addq %rax, %rdi
    incq %r8
    decq %rcx                   # last: jnz looks at its result
    jnz next_number

    movq $SYS_exit, %rax
    syscall
