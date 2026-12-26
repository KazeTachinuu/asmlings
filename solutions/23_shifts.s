# ----------------------------------------------------------------------
# Exercise 23: Shifting Bits
# ----------------------------------------------------------------------
#
# A shift moves all the bits to the left or to the right:
#
#     0000 0110     6
#     0000 1100    12    after shlq $1, one place to the left
#     0000 0011     3    after shrq $1, one place to the right
#
# TASK
#
# Two small numbers can share one byte:
#
#     0011 0101    3, then 5, together 53
#
# This program puts them together with OR, but gets 7.
# Write the three numbers in bits, find what happened,
# then add one line.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
high: .quad 3
low:  .quad 5

.section .text
_start:
    movq high(%rip), %rdi
    shlq $4, %rdi               # make room for 4 bits
    orq low(%rip), %rdi         # put low next to it

    movq $SYS_exit, %rax
    syscall
