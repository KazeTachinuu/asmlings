# ----------------------------------------------------------------------
# Exercise 44: The Stack Frame
# ----------------------------------------------------------------------
#
# popq gives only the last value. But the stack is memory,
# so you can read any value in it, if you know its address.
#
# %rsp moves at each push, so it is a bad guide.
# A function puts a fixed mark in %rbp, the frame pointer.
# Then it finds its values from there:
#
#     movq -8(%rbp), %rcx     loads the value 8 bytes below the mark
#
#        (%rbp)    saved %rbp    <-- the mark
#      -8(%rbp)    a
#     -16(%rbp)    b             <-- %rsp
#
# The part of the stack that a function uses is its stack frame.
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
    # The start, called the prologue:
    #   1. Save the %rbp of the caller (here, _start) on the stack.
    #   2. Copy %rsp into %rbp. This is the mark.
    # YOUR CODE HERE

    pushq %rdi                  # a is now at -8(%rbp)
    pushq %rsi                  # b is now at -16(%rbp)
    movq -8(%rbp), %rax
    subq -16(%rbp), %rax        # subq can read memory too

    # The end, called the epilogue:
    #   3. Copy the mark back into %rsp. This drops a and b.
    #   4. Restore the %rbp of the caller, and return.
    # YOUR CODE HERE
