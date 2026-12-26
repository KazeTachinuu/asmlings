# ----------------------------------------------------------------------
# Exercise 14: The Address Calculator
# ----------------------------------------------------------------------
#
# leaq calculates an address. An address is only a number,
# so leaq is also a quick way to do arithmetic:
#
#     OFFSET(BASE, INDEX, SCALE)    BASE + INDEX x SCALE + OFFSET
#
# For example:
#
#     leaq 1(%rbx), %rcx            %rcx = %rbx + 1
#     leaq (%rbx, %rbx, 2), %rcx    %rcx = %rbx x 3
#
# TASK
#
# Calculate %rax x 5 + 3 with one leaq: 9 x 5 + 3 is 48.
# The assembler refuses this one. Read why, and find another way.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $9, %rax

    leaq 3(%rax, %rax, 4), %rdi

    movq $SYS_exit, %rax
    syscall
