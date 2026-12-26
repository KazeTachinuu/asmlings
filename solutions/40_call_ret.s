# ----------------------------------------------------------------------
# Exercise 40: Calling a Function
# ----------------------------------------------------------------------
#
# A function is code that you can use from several places:
#
#     call name    pushes the address of the next instruction,
#                  then jumps to name
#     ret          pops an address, and jumps to it
#
# TASK
#
# This program should print a line, Report, and a line.
# But it never stops: print_line always comes back to the same place.
#
# In GDB, use break print_line, then run. This shows what call pushed:
#
#     x/ga $rsp    a: as an address, with its name
#
#     <back>       the address of the label back
#     <back+35>    35 bytes after it
#
# Use continue, and look again. Then change one line.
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
