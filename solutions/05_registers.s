# ----------------------------------------------------------------------
# Exercise 05: Know Your Registers
# ----------------------------------------------------------------------
#
# The CPU has 16 general-purpose registers.
# System calls use these first:
#
#     %rax    the system call number
#     %rdi    1st argument
#     %rsi    2nd argument
#     %rdx    3rd argument
#
# TASK
#
# Make the program exit with code 99.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $SYS_exit, %rax
    movq $99, %rdi              # first argument
    syscall
