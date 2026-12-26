# ----------------------------------------------------------------------
# Exercise 01: Your First Program
# ----------------------------------------------------------------------
#
# A program cannot even stop by itself. It asks Linux,
# with syscall. Linux looks at two registers, slots in the CPU:
#
#     %rax    what you want, as a number: 60 is exit
#     %rdi    a detail: here, the exit code
#
# Line by line:
#
#     .global _start          visible outside
#     SYS_exit = 60           a name for 60
#     .text                   what follows is code
#     _start:                 the start
#     movq $SYS_exit, %rax    put 60 in %rax
#     movq $1, %rdi           put 1 in %rdi
#     syscall                 ask Linux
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
