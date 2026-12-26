# ----------------------------------------------------------------------
# Exercise 44: The Stack Frame
# ----------------------------------------------------------------------
#
# The stack is memory, so you can read any value in it.
# But %rsp moves at each push: it is a bad guide.
# So a function puts a fixed mark in %rbp, the frame pointer:
#
#        (%rbp)    saved %rbp    <-- the mark
#      -8(%rbp)    a
#     -16(%rbp)    b             <-- %rsp
#
#     movq -8(%rbp), %rcx    loads a
#     x/gd $rbp-8            shows a, in GDB
#
# This part of the stack is the stack frame of the function.
#
# TASK
#
# Write the start and the end of difference(a, b).
# The steps are in the code.
# The program exits with 73 + (30 - 12), which is 91.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $73, %rbp              # the caller uses %rbp

    movq $30, %rdi
    movq $12, %rsi
    call difference

    movq %rbp, %rdi             # it must still be 73
    addq %rax, %rdi
    movq $SYS_exit, %rax
    syscall

# difference(a, b) returns a - b
difference:
    pushq %rbp                  # save the caller's %rbp
    movq %rsp, %rbp             # our mark

    pushq %rdi                  # a is now at -8(%rbp)
    pushq %rsi                  # b is now at -16(%rbp)
    movq -8(%rbp), %rax
    subq -16(%rbp), %rax        # subq can read memory too

    movq %rbp, %rsp             # drop a and b
    popq %rbp
    ret
