# ----------------------------------------------------------------------
# Exercise 29: Your First Loop
# ----------------------------------------------------------------------
#
# This program calculates 7, but we want 7 x 6.
# You could copy the addq line six times. But a thousand times?
#
# A jump can also go back, to a label above it.
# The same lines run again: this is a loop.
# A counter says when to stop:
#
#     decq %rbx          subtracts 1 from %rbx
#
# It sets the flags too, so jz or jnz can come just after it.
#
# TASK
#
# %rcx says how many turns are left.
# Complete the loop, so that addq runs six times. The result is 42.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $0, %rdi               # the result
    movq $6, %rcx               # how many turns are left

again:
    addq $7, %rdi
    decq %rcx                   # one turn less
    jnz again

    movq $SYS_exit, %rax
    syscall
