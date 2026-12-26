# ----------------------------------------------------------------------
# Exercise 07: Stop Where You Want
# ----------------------------------------------------------------------
#
# Line by line, a long program takes forever.
# So tell GDB where to stop, with a breakpoint:
#
#     break checkpoint      stop at the label checkpoint
#     run                   start, and go on until a breakpoint
#     info registers rbx    print one register, without layout regs
#
# checkpoint is a label below: a name for a place in the code.
# GDB stops just before the line it shows.
#
# TASK
#
# What is in %rbx at checkpoint, in decimal?
# The exit code will not help you: it is always 0.
#
#     Answer: 250181
#
# From now on, asmlings writes the GDB command
# above the registers it shows.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $7, %rbx
    imulq $1234, %rbx           # multiply %rbx by 1234
    imulq $29, %rbx
    subq $321, %rbx             # subtract 321 from %rbx

checkpoint:
    movq $0, %rbx
    movq $0, %rdi
    movq $SYS_exit, %rax
    syscall
