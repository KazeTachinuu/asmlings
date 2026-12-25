# ----------------------------------------------------------------------
# Exercise 41: Reading Input
# ----------------------------------------------------------------------
#
# The read system call waits for input and stores it in memory:
#
#     %rax    SYS_read
#     %rdi    the file descriptor
#     %rsi    the address where to store the bytes
#     %rdx    the maximum number of bytes
#
# It returns in %rax how many bytes it read.
#
# The .bss section reserves memory filled with zeros, like this buffer.
#
# TASK
#
# Read from the standard input.
# The program exits with the number of bytes.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_exit = 60
STDIN = 0
SIZE = 256

.section .bss
buffer: .skip SIZE

.section .text
_start:
    movq $SYS_read, %rax
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $SIZE, %rdx
    syscall

    movq %rax, %rdi             # the number of bytes
    movq $SYS_exit, %rax
    syscall
