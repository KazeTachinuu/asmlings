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
# exit reads this number from the register %rdi.
#
# In the code, a number takes a $ sign: $5, $60.
# So does a name that stands for a number: $SYS_exit.
# Without the $, it would mean a place in memory.
#
# TASK
#
# One line is missing before syscall.
# Write it, so that the program exits with code 42.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $SYS_exit, %rax
    movq $42, %rdi              # the exit code
    syscall
