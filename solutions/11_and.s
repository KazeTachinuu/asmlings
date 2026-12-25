# ----------------------------------------------------------------------
# Exercise 11: Bitwise AND
# ----------------------------------------------------------------------
#
# AND compares two values bit by bit.
# The result has a 1 only where both have a 1:
#
#     1010 1011    value, 0xAB
#     0000 1111    mask, 0x0F
#     0000 1011    result, 0x0B
#
# A mask keeps the bits you want and clears the others.
#
#     andq SOURCE, DESTINATION
#
# TASK
#
# Keep only the lowest 4 bits of 0xAB. The result is 0x0B, or 11.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $0xAB, %rdi

    andq $0x0F, %rdi

    movq $SYS_exit, %rax
    syscall
