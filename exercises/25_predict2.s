# ----------------------------------------------------------------------
# Exercise 25: Predict the Color
# ----------------------------------------------------------------------
#
# A color on a screen is three bytes in one value:
#
#     0x802A10    red is 0x80, green is 0x2A, blue is 0x10
#
# 0x means hexadecimal. It is a short way to write bits:
# one digit stands for 4 bits. After 9 come A to F, for 10 to 15.
#
#     0x3C  =  0011 1100  =  3 x 16 + 12  =  60
#
# The program below takes one of the three bytes.
#
# TASK
#
# Without running it, find the exit code.
# Write it in decimal, in place of the question marks.
#
#     Prediction: ???
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
color: .quad 0x802A10

.section .text
_start:
    movq color(%rip), %rdi
    shrq $8, %rdi
    andq $0xFF, %rdi

    movq $SYS_exit, %rax
    syscall
