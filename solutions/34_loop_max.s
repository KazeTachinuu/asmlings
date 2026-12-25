# ----------------------------------------------------------------------
# Exercise 34: The Largest Number
# ----------------------------------------------------------------------
#
# To find the largest number in a long list, read them one by one,
# and remember only the largest so far:
#
#     number     12   31   47    8    5
#     largest    12   31   47   47   47
#
# This program tries to do that. But it exits with 5,
# because it remembers every number, even a small one.
#
# TASK
#
# Fix the loop, so that it remembers a number
# only if it is larger than the one in %rdi.
# The exit code must be 47.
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
