# ----------------------------------------------------------------------
# Exercise 40: Calling a Function
# ----------------------------------------------------------------------
#
# This program should print a title between two lines:
#
#     ------
#     Report
#     ------
#
# The same code is needed twice. A jump could go to it,
# but how would it know where to come back?
# A function solves this. It is a label that you call:
#
#     call name    pushes the address of the next instruction,
#                  then jumps to name
#     ret          pops that address, called the return address,
#                  and jumps back to it
#
# Here is a function that puts 5 in %rbx:
#
#     set_five:
#         movq $5, %rbx
#         ret
#
# TASK
#
# Write the function print_line. It prints the text at line.
# The program must then show the title between its two lines.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .rodata
line: .ascii "------\n"
line_length = . - line
title: .ascii "Report\n"
title_length = . - title

.section .text
_start:
    call print_line

    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq title(%rip), %rsi
    movq $title_length, %rdx
    syscall

    call print_line

    movq $SYS_exit, %rax
    movq $0, %rdi
    syscall

print_line:
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq line(%rip), %rsi
    movq $line_length, %rdx
    syscall
    ret                         # back to the caller
