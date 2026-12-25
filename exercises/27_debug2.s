# ----------------------------------------------------------------------
# Exercise 27: The Endless Loop
# ----------------------------------------------------------------------
#
# This program should count down from 5 and exit with 0,
# but it never stops.
#
# asmlings gives up after a moment,
# and shows the line where it was stuck.
#
# TASK
#
# Find out why, and fix it.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $5, %rcx

countdown:
    decq %rcx
    jnz countdown
    jmp countdown

done:
    movq %rcx, %rdi
    movq $SYS_exit, %rax
    syscall
