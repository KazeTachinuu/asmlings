# ----------------------------------------------------------------------
# Exercise 21: Bits and Masks
# ----------------------------------------------------------------------
#
# A number is a row of bits, each 0 or 1.
# A bit is worth twice the one on its right:
#
#     128  64  32  16   8   4   2   1
#       0   0   1   1   0   1   1   0      32 + 16 + 4 + 2 = 54
#
# AND keeps the bits where the second number, the mask, has a 1:
#
#     0011 0110    the number, 54
#     0000 1111    the mask
#     0000 0110    the result
#
#     andq $0b00001111, %rbx
#
# TASK
#
# Load the digit at %rsi, then use a mask:
# exit with 1 if it is odd, or 0 if it is even.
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
