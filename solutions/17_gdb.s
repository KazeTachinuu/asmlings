# ----------------------------------------------------------------------
# Exercise 17: Look Inside with GDB
# ----------------------------------------------------------------------
#
# GDB runs a program step by step and shows every register.
# Build with -g, so that GDB knows your source lines:
#
#     as -g exercises/17_gdb.s -o /tmp/gdb.o
#     ld /tmp/gdb.o -o /tmp/gdb
#     gdb /tmp/gdb
#
# Then, inside GDB:
#
#     break checkpoint    stop when reaching this label
#     run                 start the program
#     print/d $rbx        show one register, in decimal
#     info registers      show all of them
#     stepi               execute one instruction
#     quit                leave
#
# TASK
#
# What is in %rbx when the program reaches checkpoint?
# The exit code will not help you: it is always 0.
#
#     Answer: 32037
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $7, %rbx
    imulq $1234, %rbx
    xorq $0x5A5A, %rbx
    addq $321, %rbx

checkpoint:
    movq $0, %rbx
    movq $0, %rdi
    movq $SYS_exit, %rax
    syscall
