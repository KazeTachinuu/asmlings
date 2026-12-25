# ----------------------------------------------------------------------
# Exercise 66: Project, Cat
# ----------------------------------------------------------------------
#
# cat is one of the most used commands in a terminal.
# It prints a file, or its standard input when no file is given:
#
#     $ ./build/cat file.txt
#     (the content of file.txt, whatever its size)
#     $ echo Hello | ./build/cat
#     Hello
#
# TASK
#
# Write the whole program.
# Save after each step, and look at the result:
#
#     1. Print the standard input.
#     2. If there is an argument, open that file and print it.
#     3. If it cannot be opened or read, print this on STDERR,
#        then exit with 1:
#
#     Cannot read the file
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
SYS_openat = 257

AT_FDCWD = -100
O_RDONLY = 0
STDIN = 0
STDOUT = 1
STDERR = 2

# YOUR CODE HERE
