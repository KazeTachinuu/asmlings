# ----------------------------------------------------------------------
# Exercise 20: Reading Input
# ----------------------------------------------------------------------
#
# write sends bytes from memory to the screen. read does the opposite:
# it waits for input, and Linux stores the bytes in your memory.
#
#     %rax    SYS_read, number 0
#     %rdi    where to read: 0 is the standard input, your keyboard
#     %rsi    the address where to store the bytes
#     %rdx    the maximum number of bytes
#
# The maximum protects the memory after yours.
# When read is done, %rax contains how many bytes it really got.
#
# You must reserve this memory. The .bss section is made for that:
#
#     buffer: .skip SIZE    SIZE bytes, all 0 when the program starts
#
# TASK
#
# Read from the standard input, as much as the buffer can hold.
# The program then exits with the number of bytes: 5 for the word
# test, because Enter is a byte too.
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
