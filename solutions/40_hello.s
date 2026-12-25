# ----------------------------------------------------------------------
# Exercise 40: Printing Text
# ----------------------------------------------------------------------
#
# The write system call sends bytes to a file descriptor,
# a number that stands for an open file. Three are always open:
#
#     0    standard input, the keyboard
#     1    standard output, the screen
#     2    standard error, the screen too
#
# write takes three arguments:
#
#     %rax    SYS_write
#     %rdi    the file descriptor
#     %rsi    the address of the bytes
#     %rdx    how many bytes
#
# TASK
#
# Print the message.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .rodata
message: .ascii "Hello\n"
message_len = . - message       # the assembler counts the bytes

.section .text
_start:
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq message(%rip), %rsi
    movq $message_len, %rdx
    syscall

    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall
