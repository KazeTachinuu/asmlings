# ----------------------------------------------------------------------
# Exercise 14: Look Inside with GDB
# ----------------------------------------------------------------------
#
# asmlings shows the registers at the end of a program.
# But what if you need a value from the middle?
#
# GDB runs a program step by step, and shows every register.
# Build with -g, so that GDB knows your source lines:
#
#     as -g exercises/14_gdb.s -o /tmp/gdb.o
#     ld /tmp/gdb.o -o /tmp/gdb
#     gdb /tmp/gdb
#
# Then, inside GDB:
#
#     break checkpoint    stop when reaching this label
#     run                 start the program
#     print/d $rbx        show one register, in decimal
#     quit                leave, then answer y
#
# The line that GDB shows is the next one: it has not run yet.
#
# TASK
#
# What is in %rbx when the program reaches checkpoint?
# The exit code will not help you: it is always 0.
#
#     Answer: 250181
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $7, %rbx
    imulq $1234, %rbx
    imulq $29, %rbx
    subq $321, %rbx

checkpoint:
    movq $0, %rbx
    movq $0, %rdi
    movq $SYS_exit, %rax
    syscall
