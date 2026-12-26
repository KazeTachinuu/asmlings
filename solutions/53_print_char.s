# ----------------------------------------------------------------------
# Exercise 53: Print One Character
# ----------------------------------------------------------------------
#
# strace is a tool that shows every system call of a program,
# with what it received, and what Linux answered.
#
# The function print_char should print the character in %rdi.
# But nothing appears.
#
# TASK
#
# Run the program with strace, and read the first write.
# Which address did it receive? Do you know this number?
#
# Then fix print_char, with the byte named char.
# The program must print ABCDE.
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
    movq $'A', %rbx             # the letter A

next_letter:
    movq %rbx, %rdi
    call print_char
    incq %rbx
    cmpq $'E', %rbx             # the letter E
    jle next_letter

    movq $'\n', %rdi            # a new line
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
