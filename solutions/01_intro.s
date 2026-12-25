# ----------------------------------------------------------------------
# Exercise 01: Your First Program
# ----------------------------------------------------------------------
#
# A program cannot print, or even stop, by itself. It asks Linux.
# syscall is the special instruction that does this.
# When it runs, Linux looks at the registers, small slots in the CPU:
#
#     %rax    which service you want, as a number: 60 is exit
#     %rdi    a detail for this service: here, the exit code
#
# So first fill the registers, then run syscall.
# This is the whole program below, line by line:
#
#     .global _start          make _start visible outside this file
#     SYS_exit = 60           give the number 60 a name
#     .text                   what follows is code
#     _start:                 the program starts here
#     movq $SYS_exit, %rax    which service: 60, exit
#     movq $1, %rdi           its detail: the exit code
#     syscall                 Linux looks at both, and does it
#
# An exit code of 0 means success. Anything else means failure.
#
# TASK
#
# This program reports a failure: it exits with 1.
# Make it exit with 0, then save the file.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $SYS_exit, %rax
    movq $0, %rdi               # its argument: 0 means success
    syscall
