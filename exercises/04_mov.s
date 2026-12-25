# ----------------------------------------------------------------------
# Exercise 04: Moving Data
# ----------------------------------------------------------------------
#
# mov copies a value. The source comes first, then the destination:
#
#     movq SOURCE, DESTINATION
#
# The last letter gives the size:
#
#     movb    8 bits
#     movw    16 bits
#     movl    32 bits
#     movq    64 bits
#
# TASK
#
# The value 25 is in %rax, but exit reads %rdi.
# Add one instruction to copy it.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $25, %rax

    # YOUR CODE HERE

    movq $SYS_exit, %rax
    syscall
