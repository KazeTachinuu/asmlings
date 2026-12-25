# ----------------------------------------------------------------------
# Exercise 34: The Stack Frame
# ----------------------------------------------------------------------
#
# A function can mark its own part of the stack with %rbp,
# the frame pointer. Its caller may be using %rbp too,
# so the function saves it first:
#
#     pushq %rbp
#     movq %rsp, %rbp
#
# This is the prologue. The epilogue, at the end, undoes it:
#
#     popq %rbp
#     ret
#
# TASK
#
# Add the prologue and the epilogue,
# so that %rbp still holds 73 when the function returns.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $73, %rbp              # the caller uses %rbp

    call my_func

    movq %rbp, %rdi             # it must still be 73
    movq $SYS_exit, %rax
    syscall

my_func:
    pushq %rbp
    movq %rsp, %rbp

    movq $999, %rbp

    popq %rbp
    ret
