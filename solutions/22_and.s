# ----------------------------------------------------------------------
# Exercise 22: Bits and Masks
# ----------------------------------------------------------------------
#
# Is a number odd or even? You do not need a division:
# in memory a number is a row of bits, and one of them tells you.
# A bit is 0 or 1, and is worth twice the bit on its right:
#
#     128  64  32  16   8   4   2   1
#       0   0   1   1   0   1   1   0      32 + 16 + 4 + 2 = 54
#
# AND keeps some bits, and clears the others.
# A bit stays only where the second number, the mask, has a 1:
#
#     0011 0110    the number, 54
#     0000 1111    the mask, written 0b00001111 in the code
#     0000 0110    the result, 6
#
#     andq $0b00001111, %rbx
#
# To load a character: movzbl (%rbx), %edx reads one byte.
# %edx is the lower half of %rdx, as %edi is for %rdi.
#
# TASK
#
# The program reads one digit, and %rsi holds its address.
# Load the character, then use a mask on it.
# Exit with 1 if the digit is odd, or with 0 if it is even.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_exit = 60
STDIN = 0

.section .bss
buffer: .skip 1

.section .text
_start:
    movq $SYS_read, %rax        # read one character
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $1, %rdx
    syscall

    movzbl (%rsi), %edi
    andq $1, %rdi               # only the last bit is left

    movq $SYS_exit, %rax        # exit reads its code from %rdi
    syscall
