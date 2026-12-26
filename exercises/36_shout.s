# ----------------------------------------------------------------------
# Exercise 36: Project, Shout
# ----------------------------------------------------------------------
#
# Print the input again, in capital letters:
#
#     $ echo "Hello, world 42!" | ./build/shout
#     HELLO, WORLD 42!
#
# Only 'a' to 'z' change. They follow each other, like 'A' to 'Z'.
# The input can be empty, or much larger than your buffer.
#
# TASK
#
# Write the whole program, and exit with 0.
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
