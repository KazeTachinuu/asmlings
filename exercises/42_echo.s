# ----------------------------------------------------------------------
# Exercise 42: Echo
# ----------------------------------------------------------------------
#
# Read, then write what you read.
#
# There is one trap: read returns the number of bytes in %rax,
# but write needs %rax for its own number.
#
# TASK
#
# Print exactly what comes from the standard input.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
STDIN = 0
STDOUT = 1
SIZE = 256

.section .bss
buffer: .skip SIZE

.section .text
_start:
    # YOUR CODE HERE

    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall
