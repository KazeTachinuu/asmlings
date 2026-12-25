# ----------------------------------------------------------------------
# Exercise 15: The Address Calculator
# ----------------------------------------------------------------------
#
# You used leaq to get the address of a label.
# An address is a number, and leaq can calculate it from registers too:
#
#     OFFSET(BASE, INDEX, SCALE)
#
# It means BASE + INDEX x SCALE + OFFSET. SCALE can be 1, 2, 4 or 8.
# Nothing says that the result must be an address,
# so leaq is also a quick way to do arithmetic:
#
#     leaq 1(%rbx), %rcx            %rcx = %rbx + 1
#     leaq (%rbx, %rax), %rcx       %rcx = %rbx + %rax
#     leaq (%rbx, %rbx, 2), %rcx    %rcx = %rbx x 3
#
# addq and imulq would erase %rbx. Here, %rbx keeps its value.
#
# TASK
#
# Calculate %rax x 5 + 3 with a single leaq.
# The result goes to %rdi: 9 x 5 + 3 is 48.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $9, %rax

    leaq 3(%rax, %rax, 4), %rdi # rax + rax x 4 + 3

    movq $SYS_exit, %rax
    syscall
