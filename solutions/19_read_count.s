# ----------------------------------------------------------------------
# Exercise 19: Reading Input
# ----------------------------------------------------------------------
#
# read waits for input, and Linux stores the bytes in your memory:
#
#     %rax    SYS_read, number 0
#     %rdi    0, the standard input: your keyboard
#     %rsi    the address where to store the bytes
#     %rdx    the maximum number of bytes
#
# After it, %rax is how many bytes it really got.
# First reserve the memory, in the .bss section:
#
#     buffer: .skip SIZE    SIZE bytes, all 0 at the start
#
# TASK
#
# Read as much as the buffer can hold,
# and exit with the number of bytes.
# Type the word test: is the answer 4?
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_exit = 60
STDIN = 0
SIZE = 64

.section .bss
buffer: .skip SIZE

.section .text
_start:
    movq $SYS_read, %rax
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $SIZE, %rdx
    syscall                     # %rax becomes the number of bytes

    movq %rax, %rdi             # the number of bytes
    movq $SYS_exit, %rax
    syscall
