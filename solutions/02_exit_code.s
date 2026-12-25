# ----------------------------------------------------------------------
# Exercise 02: Exit Codes
# ----------------------------------------------------------------------
#
# When a program ends, it gives the system a number from 0 to 255:
# its exit code. Other programs use it to know what happened.
#
#     0           success
#     1 to 255    an error, whose meaning is up to the program
#
# TASK
#
# Make this program exit with code 42.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $SYS_exit, %rax
    movq $42, %rdi
    syscall
