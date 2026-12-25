# ----------------------------------------------------------------------
# Exercise 43: Counting Arguments
# ----------------------------------------------------------------------
#
# When a program starts, Linux has already filled the stack:
#
#     (%rsp)      argc, the number of arguments
#     8(%rsp)     argv[0], the name of the program
#     16(%rsp)    argv[1], the first argument
#
# argc counts the name of the program too.
#
# TASK
#
# Exit with argc.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .text
_start:
    movq (%rsp), %rdi

    movq $SYS_exit, %rax
    syscall
