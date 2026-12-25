# ----------------------------------------------------------------------
# Exercise 32: Using the Counter
# ----------------------------------------------------------------------
#
# What is 1 + 2 + 3 + 4? You can also start from the end:
#
#     4 + 3 + 2 + 1 = 10
#
# These are the values of a counter that goes down.
# So the loop can add the counter itself at each turn.
#
# TASK
#
# The program reads a digit n, from 1 to 9, and puts it in %rcx.
# Add up all the numbers from 1 to n, and exit with the sum.
# %rdi holds an old value, but the sum must start at 0.
# Write the whole loop: the start value, the label, the work,
# and the jump.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_exit = 60
STDIN = 0

.section .bss
buffer: .skip 1

.section .text
_start:
    movq $SYS_read, %rax        # read one digit
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $1, %rdx
    syscall
    movzbl (%rsi), %ecx
    subq $48, %rcx              # from the character to the number
    movq $9, %rdi               # an old value: keep this line

    movq $0, %rdi               # the sum

next_number:
    addq %rcx, %rdi             # n, then n - 1, then n - 2...
    decq %rcx
    jnz next_number

    movq $SYS_exit, %rax
    syscall
