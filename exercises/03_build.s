# ----------------------------------------------------------------------
# Exercise 03: Build It Yourself
# ----------------------------------------------------------------------
#
# So far, asmlings built your programs for you.
# Now it is your turn. Open a second terminal in the asmlings folder.
#
# Assemble the text into machine code, then link it into a program:
#
#     as exercises/03_build.s -o /tmp/build.o
#     ld /tmp/build.o -o /tmp/build
#
# Run the program, then show its exit code:
#
#     /tmp/build
#     echo $?
#
# In the fish shell, the last command is echo $status.
#
# TASK
#
# Replace the question marks with the exit code you see, then save.
# It is a number from 0 to 255.
# The program calculates it with instructions you will learn soon.
# Do not work it out by hand: let the CPU do it.
#
#     Answer: ???
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $2024, %rdi
    imulq $1103, %rdi           # multiply %rdi by 1103
    addq $12345, %rdi           # add 12345 to %rdi

    # The result is far above 255.
    # Linux keeps only its lowest 8 bits, a number from 0 to 255.
    movq $SYS_exit, %rax
    syscall
