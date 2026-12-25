# ----------------------------------------------------------------------
# Exercise 21: Project, Add
# ----------------------------------------------------------------------
#
# Write a program that adds two digits:
#
#     $ echo "3+4" | ./build/add_digits
#     7
#
# echo prints a line, and | sends it to the input of your program.
#
# You receive characters: 3 is the byte 51, not the number 3.
# The input is always one digit, a plus sign and one digit.
# The answer is always one digit too: 9+5 will not be tested.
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

# YOUR DATA HERE, under its own .section line

.section .text
_start:
    # YOUR CODE HERE

    movq $SYS_exit, %rax
    movq $0, %rdi
    syscall
