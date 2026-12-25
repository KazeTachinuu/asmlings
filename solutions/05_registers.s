# ----------------------------------------------------------------------
# Exercise 05: System Calls
# ----------------------------------------------------------------------
#
# A request to Linux, made with syscall, is called a system call.
# Each one has a fixed number, and finds its arguments,
# the details it needs, in fixed registers:
#
#     number in %rax    %rdi          %rsi            %rdx
#      0  read          where from    where to put    how many bytes
#      1  write         where to      which text      how many bytes
#     60  exit          exit code
#
# Linux only looks at the registers of that service. It cannot guess:
# a value in the wrong one is ignored.
#
# This agreement between programs and Linux is part of the ABI.
# You do not learn the numbers, you look them up.
# The full list, with the registers: https://x64.syscall.sh
#
# TASK
#
# This program should exit with code 99, but it exits with 0.
# Look at the registers that asmlings shows, then fix the program.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $SYS_exit, %rax
    movq $99, %rdi              # first argument
    syscall
