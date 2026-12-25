# ----------------------------------------------------------------------
# Exercise 50: Recursion
# ----------------------------------------------------------------------
#
# The factorial of 4 is 4 x 3 x 2 x 1. Look closer:
# it is 4 x the factorial of 3. So a function can call itself:
#
#     factorial(0)    is 1
#     factorial(n)    is n x factorial(n - 1)
#
# The multiplication comes after the inner call, so n must survive it.
# But the inner call has its own n, and the next one too.
# Where can they all live?
#
# In stack frames. Each call makes a new frame,
# so each call has its own local variable n.
#
# TASK
#
# Complete the function. Keep n in the first local.
# The program exits with factorial(5) + factorial(3),
# which is 120 + 6 = 126.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $5, %rdi
    call factorial
    movq %rax, %rbx             # keep the first result

    movq $3, %rdi
    call factorial

    movq %rax, %rdi
    addq %rbx, %rdi             # the sum of both
    movq $SYS_exit, %rax
    syscall

factorial:
    pushq %rbp
    movq %rsp, %rbp
    subq $8, %rsp               # room for n

    movq %rdi, -8(%rbp)         # this call's own n

    movq $1, %rax               # the result when n is 0
    cmpq $0, %rdi
    je .Lend

    decq %rdi
    call factorial              # rax = factorial(n - 1)
    imulq -8(%rbp), %rax        # n x factorial(n - 1)

# A label that starts with .L is private to this file
.Lend:
    movq %rbp, %rsp
    popq %rbp
    ret
