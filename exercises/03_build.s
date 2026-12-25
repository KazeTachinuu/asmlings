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
# You do not need to understand the code: let the CPU do the work.
#
#     Answer: ???
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $2024, %rax
    movq $100, %rcx
again:
    imulq $1103, %rax
    addq $12345, %rax
    andq $0xFFFF, %rax
    decq %rcx
    jnz again

    shrq $5, %rax
    andq $0xFF, %rax
    movq %rax, %rdi
    movq $SYS_exit, %rax
    syscall
