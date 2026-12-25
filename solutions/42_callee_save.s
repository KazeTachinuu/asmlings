# ----------------------------------------------------------------------
# Exercise 42: Registers to Preserve
# ----------------------------------------------------------------------
#
# This program should exit with 54, but it exits with 0.
# sum_of_squares keeps a value in %rcx while it calls square.
# But all functions share the same registers, and square uses %rcx too.
#
# The calling convention says what is still there after a call:
#
#     preserved        %rbx, %rbp, %rsp, %r12 to %r15
#     not preserved    all the others, like %rcx and the arguments
#
# So a value in %rbx survives a call. This has a price:
# a function that uses %rbx must save it when it starts,
# and restore it before it returns.
#
# TASK
#
# Change only sum_of_squares: keep its values in %rbx, not in %rcx.
# The code that calls it, _start, has its own total in %rbx.
# This total must survive. Then the exit code is 34 + 20 = 54.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $0, %rbx               # the total, kept across the calls

    movq $3, %rdi
    movq $5, %rsi
    call sum_of_squares
    addq %rax, %rbx

    movq $2, %rdi
    movq $4, %rsi
    call sum_of_squares
    addq %rax, %rbx

    movq %rbx, %rdi
    movq $SYS_exit, %rax
    syscall

# sum_of_squares(a, b) returns a x a + b x b
sum_of_squares:
    pushq %rbx                  # save the total of _start
    movq %rsi, %rbx             # keep b
    call square                 # the square of a

    movq %rbx, %rdi             # b is the next argument
    movq %rax, %rbx             # keep the square of a
    call square                 # the square of b

    addq %rbx, %rax             # add both squares
    popq %rbx                   # give _start its total back
    ret

# square(n) returns n x n
square:
    movq %rdi, %rax
    imulq %rdi, %rax
    movq $0, %rdi               # it may change these registers,
    movq $0, %rsi               # because they are not preserved
    movq $0, %rcx
    ret
