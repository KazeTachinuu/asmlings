# ----------------------------------------------------------------------
# Exercise 24: Shifting Bits
# ----------------------------------------------------------------------
#
# A shift moves all the bits to the left or to the right.
# Zeros fill the empty places:
#
#     0000 0110     6
#     0000 1100    12    6 after shlq $1, one place to the left
#     0000 0011     3    6 after shrq $1, one place to the right
#
#     shlq $PLACES, DESTINATION
#     shrq $PLACES, DESTINATION
#
# With shifts, you can pack two small numbers in one byte.
# A number from 0 to 15 needs only 4 bits:
#
#     0011         high, 3
#          0101    low, 5
#     0011 0101    both in one byte, 53
#
# TASK
#
# Pack high and low together in %rdi, as in the picture.
# The exit code must be 53.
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
    orq low(%rip), %rdi         # the 4 free bits become low

    movq $SYS_exit, %rax
    syscall
