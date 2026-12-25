# ----------------------------------------------------------------------
# Exercise 31: The Endless Loop
# ----------------------------------------------------------------------
#
# This program should calculate 3 x 5 with a loop,
# and exit with 15. But it never stops.
#
# asmlings stops it after a moment,
# and shows you the registers at that time.
# Look at %rcx: it should have stopped at 0.
#
# TASK
#
# Find out why the loop does not stop, and fix it.
# No line is missing, and no line is too many.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $0, %rdi               # the result
    movq $5, %rcx               # how many turns are left

again:
    addq $3, %rdi
    decq %rcx                   # last: jnz looks at its result
    jnz again

    movq $SYS_exit, %rax
    syscall
