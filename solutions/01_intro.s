# ----------------------------------------------------------------------
# Exercise 01: Your First Program
# ----------------------------------------------------------------------
#
# This is a complete program. It asks Linux to do one thing: exit.
#
# %rax and %rdi are registers, small storage slots inside the CPU.
# The program fills them, then calls Linux.
#
#     SYS_exit = 60           give the number 60 a name
#     movq $SYS_exit, %rax    choose the service: exit
#     movq $1, %rdi           choose the exit code
#     syscall                 call Linux, which reads both registers
#
# An exit code of 0 means success. Anything else means failure.
#
# TASK
#
# This program reports a failure. Make it report success, then save.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $SYS_exit, %rax
    movq $0, %rdi               # its argument: 0 means success
    syscall
