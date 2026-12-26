# ----------------------------------------------------------------------
# Exercise 20: Project, Add
# ----------------------------------------------------------------------
#
# Write a program that adds two digits:
#
#     $ echo "3+4" | ./build/add_digits
#     7
#
# echo prints a line, and | sends it to your program.
# You receive characters: 3 is the byte 51, not the number 3.
# The answer is always one digit too.
#
# TASK
#
# Save after each step, and look at the result:
#
#     1. Read the line into a buffer, and print it as it is.
#     2. Turn the two characters into numbers, and add them.
#     3. Print the answer as a character, then a new line.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
STDIN = 0
STDOUT = 1

SIZE = 16

.section .bss
buffer: .skip SIZE

.section .data
answer: .ascii "?\n"
answer_len = . - answer

.section .text
_start:
    movq $SYS_read, %rax
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $SIZE, %rdx
    syscall

    movzbl (%rsi), %eax         # the first character
    movzbl 2(%rsi), %ecx        # the third one, after the plus sign
    subq $'0', %rax             # characters to numbers
    subq $'0', %rcx
    addq %rcx, %rax
    addq $'0', %rax             # number to character

    leaq answer(%rip), %rsi
    movb %al, (%rsi)            # replace the question mark

    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    movq $answer_len, %rdx
    syscall

    movq $SYS_exit, %rax
    movq $0, %rdi
    syscall
