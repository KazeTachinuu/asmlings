# ----------------------------------------------------------------------
# Exercise 14: Bit Shifting
# ----------------------------------------------------------------------
#
# A shift moves all the bits to the left or to the right.
# Each step to the left doubles the number,
# each step to the right halves it:
#
#     shlq $1, %rax    multiplies by 2
#     shlq $2, %rax    multiplies by 4
#     shrq $1, %rax    divides by 2
#
# TASK
#
# Calculate 5 x 8 with a left shift.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $5, %rdi

    shlq $3, %rdi               # 5 * 2^3

    movq $SYS_exit, %rax
    syscall
