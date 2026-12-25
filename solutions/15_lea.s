# ----------------------------------------------------------------------
# Exercise 15: The Address Calculator
# ----------------------------------------------------------------------
#
# Memory addresses can be written as a small calculation:
#
#     OFFSET(BASE, INDEX, SCALE)
#
# It means BASE + INDEX x SCALE + OFFSET.
# leaq does that calculation and gives you the result,
# without reading memory. This makes it handy for arithmetic:
#
#     leaq 1(%rdi), %rax            %rdi + 1
#     leaq (%rdi, %rsi), %rax       %rdi + %rsi
#     leaq (%rdi, %rdi, 2), %rax    %rdi x 3
#
# SCALE can be 1, 2, 4 or 8.
#
# TASK
#
# Multiply %rdi by 5 with a single leaq. 9 x 5 is 45.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $9, %rdi

    leaq (%rdi, %rdi, 4), %rdi  # rdi + rdi * 4

    movq $SYS_exit, %rax
    syscall
