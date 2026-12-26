# ----------------------------------------------------------------------
# Exercise 08: Printing Text
# ----------------------------------------------------------------------
#
# Printing a text needs three things.
#
# 1. The text stays in memory, and a label names its address:
#
#     .section .rodata    data that never changes
#     hello:              the address of the text
#     .ascii "Hello\n"    its bytes, \n ends the line
#     . - hello           its length, from hello to here
#
# 2. leaq puts that address in a register:
#
#     leaq hello(%rip), %rsi
#
#    (%rip) means "counted from this instruction".
#
# 3. The system call write gets the address and the length.
#
# TASK
#
# This program should print Hello, then Bye. It prints more.
# Find where the extra letters come from, then fix it.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1                      # the standard output, your screen

.section .rodata                # what follows never changes
hello: .ascii "Hello\n"
hello_len = . - hello
bye: .ascii "Bye\n"
bye_len = . - bye
other: .ascii "XYZ\n"           # another text, not for the screen

.section .text                  # what follows is code, like .text
_start:
    # Print Hello
    movq $SYS_write, %rax       # the service: write
    movq $STDOUT, %rdi          # where: on the screen
    leaq hello(%rip), %rsi      # which text: the address of hello
    movq $hello_len, %rdx       # how many bytes
    syscall                     # ask Linux to do it

    # Print Bye
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq bye(%rip), %rsi
    movq $hello_len, %rdx
    syscall

    movq $SYS_exit, %rax
    movq $0, %rdi
    syscall
