# ----------------------------------------------------------------------
# Exercise 63: Writing a File
# ----------------------------------------------------------------------
#
# To write in a file, open it first with a new system call:
#
#     %rax    SYS_openat, number 257
#     %rdi    AT_FDCWD: start from the current folder
#     %rsi    the address of the file name
#     %rdx    OPTIONS: what you want to do with the file
#     %r10    MODE: who may use the file, if it is new
#
# It returns a number in %rax, the file descriptor.
# Give it to write in place of STDOUT,
# and the text goes to the file.
#
# TASK
#
# Write the message to the file named by the first argument.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
SYS_openat = 257

AT_FDCWD = -100
O_WRONLY = 1                    # open for writing
O_CREAT = 64                    # create the file if it is missing
O_TRUNC = 512                   # empty it if it exists
# The three options together. The sign | is OR.
OPTIONS = O_WRONLY | O_CREAT | O_TRUNC

MODE = 0644                     # you can write it, others only read it

.section .rodata
message: .ascii "HELLO\n"
message_len = . - message

.section .text
_start:
    movq $SYS_openat, %rax
    movq $AT_FDCWD, %rdi
    movq 16(%rsp), %rsi         # argv[1]
    movq $OPTIONS, %rdx
    movq $MODE, %r10
    syscall
    movq %rax, %r12             # the file descriptor

    movq $SYS_write, %rax
    movq %r12, %rdi
    leaq message(%rip), %rsi
    movq $message_len, %rdx
    syscall

    xorl %edi, %edi
    movq $SYS_exit, %rax
    syscall
