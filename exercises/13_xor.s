# ----------------------------------------------------------------------
# Exercise 13: Bitwise XOR
# ----------------------------------------------------------------------
#
# The result of XOR has a 1 where the two values are different:
#
#     0000 1100    first value
#     0000 1010    second value
#     0000 0110    result
#
#     xorq SOURCE, DESTINATION
#
# One trick is everywhere in real programs:
# a value XOR itself is always 0. Compilers clear a register this way:
#
#     xorl %eax, %eax
#
# Writing to %eax, the lower half of %rax, clears the upper half too.
# The instruction is also shorter than with %rax.
#
# TASK
#
# Set %rdi to 0 with xorl. Its lower half is %edi.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $12345, %rdi

    # YOUR CODE HERE

    movq $SYS_exit, %rax
    syscall
