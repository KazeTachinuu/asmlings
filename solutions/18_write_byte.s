# ----------------------------------------------------------------------
# Exercise 18: Writing a Byte
# ----------------------------------------------------------------------
#
# movb stores one byte in memory. It takes the lowest byte
# of a register, which has its own name:
#
#     %al for %rax,  %cl for %rcx,  %dil for %rdi
#
#     movb %cl, 3(%rbx)    write it 3 bytes after the address in %rbx
#
# Quotes give the byte of a character: $'A' is $65.
#
# TASK
#
# The level is in %rax: 7. The program writes it in the text,
# in place of the question mark, and prints the text.
# But the screen does not show: Level 7
#
# Look at what was really printed. Then add one line.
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

    addq $'0', %rax             # the number 7 becomes the character 7
    leaq text(%rip), %rsi
    movb %al, 6(%rsi)           # replace the question mark

    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    movq $text_len, %rdx        # %rsi is still the address of the text
    syscall

    movq $SYS_exit, %rax
    movq $0, %rdi
    syscall
