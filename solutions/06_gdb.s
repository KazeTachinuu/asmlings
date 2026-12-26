# ----------------------------------------------------------------------
# Exercise 06: Look Inside with GDB
# ----------------------------------------------------------------------
#
# GDB is a debugger: it shows the inside of a running program.
# Build it as in exercise 03, with one addition, -g:
# it keeps your source lines in the program, so GDB can show them.
# asmlings shows the commands.
#
# Then, inside GDB:
#
#     starti         start, and stop before the first line
#     layout regs    show the registers and your code
#     stepi          run one line
#     quit           leave, then answer y
#
# The > marks the next line. A register that changes lights up.
# Its value is in hexadecimal, then in decimal.
#
# TASK
#
# Run only two lines. What is in %rbx, in decimal?
#
#     Answer: 699678
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $1234, %rbx
    imulq $567, %rbx            # multiply %rbx by 567

    movq $0, %rbx
    movq $0, %rdi
    movq $SYS_exit, %rax
    syscall
