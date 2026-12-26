# ----------------------------------------------------------------------
# Exercise 09: Project, Card
# ----------------------------------------------------------------------
#
# Print this card, exactly as it is shown:
#
#     $ ./build/card
#     +-----------+
#     | Assembly! |
#     +-----------+
#
# This time, you write the data and the code. Two reminders:
#
#     leaq LABEL(%rip), %rsi    puts the address of LABEL in %rsi
#     syscall                   puts its result in %rax, so fill
#                               %rax again before the next one
#
# TASK
#
# Save after each step, and look at the result:
#
#     1. Print the first line of the card.
#     2. Add the two other lines.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .rodata
card:
    .ascii "+-----------+\n"
    .ascii "| Assembly! |\n"
    .ascii "+-----------+\n"
card_len = . - card             # the length of the three lines

.section .text
_start:
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq card(%rip), %rsi
    movq $card_len, %rdx
    syscall

    movq $SYS_exit, %rax
    movq $0, %rdi
    syscall
