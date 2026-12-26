# ----------------------------------------------------------------------
# Exercise 59: Counting Arguments
# ----------------------------------------------------------------------
#
# The words you type after the name of a command are its arguments.
# How does the program receive them?
#
# Before your first instruction, Linux puts them on the stack:
#
#     +------------------+
#     |  argv[2]         |  24(%rsp)   address of the 2nd argument
#     +------------------+
#     |  argv[1]         |  16(%rsp)   address of the 1st argument
#     +------------------+
#     |  argv[0]         |   8(%rsp)   address of the program name
#     +------------------+
#     |  argc            |    (%rsp)   how many there are
#     +------------------+
#
# TASK
#
# Exit with the number of words typed after the program name:
#
#     ./build/argc one two three    should exit with 3
#
# This program answers 4. Which word is the fourth?
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .text
_start:
    movq (%rsp), %rdi           # argc
    decq %rdi                   # without the program name

    movq $SYS_exit, %rax        # exit reads its code from %rdi
    syscall
