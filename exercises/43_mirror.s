# ----------------------------------------------------------------------
# Exercise 43: Project, Mirror
# ----------------------------------------------------------------------
#
# Print a line backwards:
#
#     $ echo hello | ./build/mirror
#     olleh
#
# Push the letters one by one, then pop them:
# they come out in reverse order.
# A push is always 8 bytes, even for a letter.
# The line has at most 63 characters, then Enter: it stays at the end.
#
# TASK
#
# Save after each step, and look at the result:
#
#     1. Read the line, print it as it is, and exit with 0.
#     2. Write the function reverse(address, length). It pushes all
#        the letters, then pops them back into the buffer.
#     3. Call it between read and write.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
STDIN = 0
STDOUT = 1

SIZE = 64

# YOUR CODE HERE
