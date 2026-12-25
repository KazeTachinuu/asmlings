# ----------------------------------------------------------------------
# Exercise 41: Arguments and Results
# ----------------------------------------------------------------------
#
# A function is more useful when you can give it values.
# But in which registers? Everybody must agree.
# On Linux, the agreement is the System V calling convention:
#
#     arguments    %rdi, %rsi, %rdx, %rcx, %r8, %r9, in this order
#     result       %rax
#
# TASK
#
# Write the function add. It returns the sum of its two arguments.
# The program calls it twice, for 25 + 19 + 6, and exits with 50.
#
# add calls no other function, so nothing can overwrite its registers.
# It does not need to save anything on the stack.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $25, %rdi              # 1st argument
    movq $19, %rsi              # 2nd argument
    call add

    movq %rax, %rdi             # the first sum is now an argument
    movq $6, %rsi
    call add

    movq %rax, %rdi             # the result
    movq $SYS_exit, %rax
    syscall

add:
    movq %rdi, %rax
    addq %rsi, %rax
    ret
