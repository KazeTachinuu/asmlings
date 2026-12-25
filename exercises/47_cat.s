# ----------------------------------------------------------------------
# Exercise 47: Reading a File
# ----------------------------------------------------------------------
#
# Time to put it all together:
# take the name of a file from the arguments, and print what is inside.
#
# A file can be larger than the buffer, so one read is not enough.
# Real programs read in a loop, and look at the result each time:
#
#     positive    the number of bytes: write them, then read again
#     0           the end of the file
#     negative    an error
#
# To open a file for reading, use O_RDONLY. %r10 is not used.
#
# TASK
#
# Print the file given as first argument.
# If it cannot be opened, exit with code 1.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
SYS_openat = 257

AT_FDCWD = -100
O_RDONLY = 0
STDOUT = 1
SIZE = 16

.section .bss
buffer: .skip SIZE

.section .text
_start:
    # YOUR CODE HERE

finished:
    xorl %edi, %edi
    jmp exit

failed:
    movq $1, %rdi

exit:
    movq $SYS_exit, %rax
    syscall
