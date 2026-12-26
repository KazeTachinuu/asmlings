# ----------------------------------------------------------------------
# Exercise 05: System Calls
# ----------------------------------------------------------------------
#
# A request to Linux is called a system call.
# Each one has a number, and fixed registers for its details:
#
#     number in %rax    %rdi          %rsi            %rdx
#      0  read          where from    where to put    how many bytes
#      1  write         where to      which text      how many bytes
#     60  exit          exit code
#
# This is part of the ABI, the agreement between programs and Linux.
# You do not learn the numbers, you look them up:
# https://x64.syscall.sh
#
# TASK
#
# This program should exit with code 99, but it exits with 0.
# Look at the registers that asmlings shows, then fix it.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $SYS_exit, %rax
    movq $99, %rdi              # first argument
    syscall
