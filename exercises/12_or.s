# ----------------------------------------------------------------------
# Exercise 12: Bitwise OR
# ----------------------------------------------------------------------
#
# The result of OR has a 1 where at least one of the values has a 1:
#
#     0011 0000    0x30
#     0000 0101    0x05
#     0011 0101    result, 0x35
#
# It is used to combine values, or to set chosen bits.
#
#     orq SOURCE, DESTINATION
#
# TASK
#
# Combine 0x30 and 0x05. The result is 0x35, or 53.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $0x30, %rdi
    movq $0x05, %rsi

    # YOUR CODE HERE

    movq $SYS_exit, %rax
    syscall
