# ----------------------------------------------------------------------
# Exercise 06: Printing Text
# ----------------------------------------------------------------------
#
# The system call write shows text. The program below already uses it
# to print Hello. Three things are new.
#
# 1. A text is too big for a register, so it stays in memory.
#    Each byte there has a number, its address.
#
#     .section .rodata    what follows is data that never changes
#     hello:              a label, a name for the address of the text
#     .ascii "Hello\n"    the bytes of the text, \n ends the line
#     . - hello           from hello to here: the length of the text
#
# 2. leaq puts an address in a register:
#
#     leaq hello(%rip), %rsi    %rsi = the address of hello
#
#    movq would copy bytes of the text itself.
#    (%rip) means "counted from this instruction". Always write it.
#
# 3. Linux gets the address and the length, and reads the text there.
#
# TASK
#
# Read the five lines that print Hello.
# Then write the same system call for the other text, Bye.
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
    movq $bye_len, %rdx
    syscall

    movq $SYS_exit, %rax
    movq $0, %rdi
    syscall
