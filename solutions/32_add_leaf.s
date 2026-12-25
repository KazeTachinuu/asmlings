# ----------------------------------------------------------------------
# Exercise 32: Arguments and Results
# ----------------------------------------------------------------------
#
# Functions agree on where values go.
# On Linux, this agreement is called the System V calling convention:
#
#     arguments    %rdi, %rsi, %rdx, %rcx, %r8, %r9
#     result       %rax
#
# TASK
#
# Write the function add. It returns the sum of its two arguments.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $25, %rdi              # 1st argument
    movq $19, %rsi              # 2nd argument

    call add

    movq %rax, %rdi             # the result
    movq $SYS_exit, %rax
    syscall

add:
    movq %rdi, %rax
    addq %rsi, %rax
    ret
