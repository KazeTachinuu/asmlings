# ----------------------------------------------------------------------
# Exercise 46: Writing a File
# ----------------------------------------------------------------------
#
# To use a file, open it first.
# Linux gives you a file descriptor, and write works as before.
#
#     %rax    SYS_openat
#     %rdi    AT_FDCWD: the name starts from the current folder
#     %rsi    the address of the file name
#     %rdx    the options, combined with |
#     %r10    the permissions of a new file: 0644
#
# openat returns the file descriptor in %rax,
# or a negative number if it fails. To find out, test it, then use js:
#
#     js label    jumps if the tested value is negative
#
# When you are done, close the file:
#
#     %rax    SYS_close
#     %rdi    the file descriptor
#
# TASK
#
# Write HELLO to output.txt. If the file cannot be opened,
# jump to failed. asmlings then checks the file.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_close = 3
SYS_exit = 60
SYS_openat = 257

AT_FDCWD = -100                 # start from the current folder
O_WRONLY = 1                    # open for writing
O_CREAT = 64                    # create the file if needed
O_TRUNC = 512                   # empty it first

.section .rodata
filename: .asciz "output.txt"
message: .ascii "HELLO"
message_len = . - message

.section .text
_start:
    movq $SYS_openat, %rax
    movq $AT_FDCWD, %rdi
    leaq filename(%rip), %rsi
    movq $(O_WRONLY | O_CREAT | O_TRUNC), %rdx
    movq $0644, %r10
    syscall
    testq %rax, %rax
    js failed
    movq %rax, %r12             # file descriptor

    movq $SYS_write, %rax
    movq %r12, %rdi
    leaq message(%rip), %rsi
    movq $message_len, %rdx
    syscall

    movq $SYS_close, %rax
    movq %r12, %rdi
    syscall

    xorl %edi, %edi
    jmp exit

failed:
    movq $1, %rdi

exit:
    movq $SYS_exit, %rax
    syscall
