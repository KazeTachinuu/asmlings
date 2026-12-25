# ----------------------------------------------------------------------
# Exercise 53: Print One Character
# ----------------------------------------------------------------------
#
# The program has the letter A in a register, and wants to print it.
# But write needs an address, and a register has no address.
#
# So give the character a place in memory first.
# One byte is enough. That byte has an address, and write can use it.
#
# A reminder of what write needs:
#
#     %rax    SYS_write
#     %rdi    STDOUT
#     %rsi    the address of the text
#     %rdx    how many bytes
#
# And %dil is the name of the lowest byte of %rdi.
#
# TASK
#
# Write the function print_char. It prints the character in %rdi.
# Use the byte named char. The program must print ABCDE.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .bss
char: .skip 1                   # room for one character

.section .text
_start:
    movq $65, %rbx              # the letter A

next_letter:
    movq %rbx, %rdi
    call print_char
    incq %rbx
    cmpq $69, %rbx              # the letter E
    jle next_letter

    movq $10, %rdi              # a new line
    call print_char

    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall

print_char:
    movb %dil, char(%rip)       # now the character has an address
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq char(%rip), %rsi
    movq $1, %rdx
    syscall
    ret
