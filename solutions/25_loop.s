# ----------------------------------------------------------------------
# Exercise 25: Your First Loop
# ----------------------------------------------------------------------
#
# A loop does some work, lowers a counter,
# and jumps back until the counter reaches zero.
#
#     decq %rcx    lowers %rcx by 1, and sets the flags
#     jnz label    jumps while the result is not zero
#
# TASK
#
# Complete the loop so that it adds 1 to %rdi five times.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $0, %rdi               # result
    movq $5, %rcx               # counter

loop_start:
    addq $1, %rdi

    decq %rcx
    jnz loop_start

    movq $SYS_exit, %rax
    syscall
