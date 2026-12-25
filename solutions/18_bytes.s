# ----------------------------------------------------------------------
# Exercise 18: Working with Bytes
# ----------------------------------------------------------------------
#
# Text is made of bytes. The letter A is the number 65, B is 66.
# movq reads 8 bytes, so 8 letters at once. To read only one:
#
#     movzbl (%rbx), %edx
#
#     (%rbx)    the memory at the address in %rbx
#     %edx      the lower half of %rdx, 32 bits
#
# movzbl fills the rest of the register with zeros.
# So after it, all of %rdx is that one byte.
#
# A number before the parenthesis moves further in memory:
#
#     movzbl 1(%rbx), %edx    the next byte
#
# TASK
#
# Read the first letter of word into %eax, and the third into %ecx.
# The program exits with their average: (72 + 76) / 2 is 74.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .rodata
word: .ascii "HELP"             # the bytes 72, 69, 76, 80

.section .text
_start:
    leaq word(%rip), %rsi

    movzbl (%rsi), %eax         # H, 72
    movzbl 2(%rsi), %ecx        # L, 76

    # The average, which is wrong if you read more than one byte
    addq %rcx, %rax
    movq $0, %rdx
    movq $2, %rcx
    divq %rcx

    movq %rax, %rdi
    movq $SYS_exit, %rax
    syscall
