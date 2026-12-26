# ----------------------------------------------------------------------
# Exercise 30: The Endless Loop
# ----------------------------------------------------------------------
#
# This program should calculate 3 x 5 with a loop,
# but it never stops.
#
# jnz looks at one flag, ZF: it is on when the last result was 0.
# GDB can show it after every line. Stop at again, then:
#
#     display/d $rcx      show the counter at each stop, in decimal
#     display $eflags     show the flags that are on
#     stepi               one line. Then Enter alone repeats it
#
# TASK
#
# Go on until %rcx is 0. ZF is on: which line turns it off?
# Fix the program. No line is missing, and no line is too many.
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
