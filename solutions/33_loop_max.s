# ----------------------------------------------------------------------
# Exercise 33: The Largest Number
# ----------------------------------------------------------------------
#
# To find the largest number in a long list,
# read them one by one, and remember the largest so far.
#
# This program tries to do that, with the largest in %rdi.
# But for 12, 31, 47, 8 and 5, it exits with 5.
#
# TASK
#
# Find why it forgets 47, and fix the loop.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
numbers: .quad 12, 31, 47, 8, 5
count:   .quad 5

.section .text
_start:
    leaq numbers(%rip), %rsi    # the address of the array
    movq count(%rip), %rcx      # how many are left
    xorl %edi, %edi             # the largest so far
    xorl %r8d, %r8d             # the index

next_number:
    movq (%rsi, %r8, 8), %rax   # load this number
    cmpq %rdi, %rax
    jle not_larger              # keep the one we have
    movq %rax, %rdi             # remember it
not_larger:
    incq %r8                    # go to the next one
    decq %rcx
    jnz next_number

    movq $SYS_exit, %rax
    syscall
