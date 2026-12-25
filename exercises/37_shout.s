# ----------------------------------------------------------------------
# Exercise 37: Project, Shout
# ----------------------------------------------------------------------
#
# Print the input again, in capital letters:
#
#     $ echo "Hello, world 42!" | ./build/shout
#     HELLO, WORLD 42!
#
# Only the letters a to z change. They are the bytes 97 to 122,
# and A to Z are the bytes 65 to 90.
# The input can be empty, or much larger than your buffer.
#
# TASK
#
# Write the whole program: the buffer in .bss, then .section .text,
# the label _start, your loops, and exit with 0.
# Save after each step, and look at the result:
#
#     1. Print the input as it is, as in Echo.
#     2. Between read and write, change the letters in the buffer.
#
# The second loop and write both need the number of bytes: keep a copy.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
STDIN = 0
STDOUT = 1
SIZE = 256

# YOUR CODE HERE
