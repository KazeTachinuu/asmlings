# ----------------------------------------------------------------------
# Exercise 17: Working with Bytes
# ----------------------------------------------------------------------
#
# Text is made of bytes: H is 72, or 0x48 in hexadecimal.
# A register with parentheses means the memory at its address:
#
#     (%rbx)     what is at the address in %rbx
#     2(%rbx)    what is two bytes further
#
# This loads one byte, and fills the rest of %rdx with zeros.
# %edx is the lower half of %rdx:
#
#     movzbl (%rbx), %edx
#
# TASK
#
# Exit with the average of the first and the third letter:
# (72 + 76) / 2 is 74. This program loads them with movq.
# What did %rbx really receive?
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .rodata
word: .ascii "HELP"             # the bytes 72, 69, 76, 80

.section .text
_start:
    leaq word(%rip), %rsi
    movzbl (%rsi), %ebx         # the first letter, H
    movzbl 2(%rsi), %r9d        # the third letter, L

    # The average
    movq %rbx, %rax
    addq %r9, %rax
    movq $0, %rdx
    movq $2, %rcx
    divq %rcx
    movq %rax, %rdi

    movq $SYS_exit, %rax
    syscall
