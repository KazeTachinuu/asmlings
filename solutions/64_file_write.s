# ----------------------------------------------------------------------
# Exercise 64: Writing a File
# ----------------------------------------------------------------------
#
# What you print is lost when the terminal closes. A file stays.
#
# Before you write in a file, open it with a new system call:
#
#     %rax    SYS_openat, number 257
#     %rdi    AT_FDCWD: start from the current folder
#     %rsi    the address of the file name
#     %rdx    OPTIONS: what you want to do with the file
#     %r10    MODE: who may use the file, if it is a new one
#
# openat returns a number in %rax, the file descriptor.
# Give it to write in place of STDOUT,
# and the text goes to the file. If openat fails, %rax is negative.
#
# A good program then says what is wrong. Errors go to STDERR, 2:
# it is the screen too, but separate from the normal output.
# The code at failed does it for you: read it, you will need it soon.
#
# TASK
#
# Write the message to the file named by the first argument.
# If openat fails, jump to failed.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
SYS_openat = 257
STDERR = 2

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
error: .ascii "Cannot open the file\n"
error_len = . - error

.section .text
_start:
    movq $SYS_openat, %rax
    movq $AT_FDCWD, %rdi
    movq 16(%rsp), %rsi         # argv[1]
    movq $OPTIONS, %rdx
    movq $MODE, %r10
    syscall
    cmpq $0, %rax
    jl failed
    movq %rax, %r12             # the file descriptor

    movq $SYS_write, %rax
    movq %r12, %rdi
    leaq message(%rip), %rsi
    movq $message_len, %rdx
    syscall

    xorl %edi, %edi
    jmp exit

failed:
    movq $SYS_write, %rax
    movq $STDERR, %rdi
    leaq error(%rip), %rsi
    movq $error_len, %rdx
    syscall
    movq $1, %rdi

exit:
    movq $SYS_exit, %rax
    syscall
