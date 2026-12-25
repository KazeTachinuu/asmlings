# ----------------------------------------------------------------------
# Exercise 19: Writing a Byte
# ----------------------------------------------------------------------
#
# How do you print the number 7? write sends characters, not numbers.
# The characters 0 to 9 are the bytes 48 to 57,
# so the character 7 is 48 + 7.
#
# movb stores one byte in memory. It takes the lowest byte of a
# register, which has its own name:
#
#     %al for %rax,  %cl for %rcx,  %dil for %rdi
#
#     movb %cl, 3(%rbx)    write it 3 bytes after the address in %rbx
#
# As a reminder, write needs:
#
#     %rax SYS_write      %rsi the address of the text
#     %rdi STDOUT         %rdx its length
#
# TASK
#
# The level is in %rax, as a number.
# First put it in the text, in place of the question mark.
# Then print the text: write needs %rax too.
# The program must show: Level 7
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .data                  # the text will change: no .rodata
text: .ascii "Level ?\n"
text_len = . - text

.section .text
_start:
    movq $7, %rax               # the level

    # YOUR CODE HERE

    movq $SYS_exit, %rax
    movq $0, %rdi
    syscall
