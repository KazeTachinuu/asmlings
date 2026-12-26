# ----------------------------------------------------------------------
# Exercise 50: Recursion
# ----------------------------------------------------------------------
#
# The factorial of 4 is 4 x 3 x 2 x 1.
# It is also 4 x the factorial of 3. So a function can call itself:
#
#     factorial(0)    is 1
#     factorial(n)    is n x factorial(n - 1)
#
# TASK
#
# This function follows that idea, and keeps n in %rbx.
# But factorial(5) gives 0, not 120.
#
# In GDB, use break factorial, display $rbx and continue.
# How many different n are there, and how many %rbx?
# Fix it. The program exits with 120 + 6.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $5, %rdi
    call factorial
    movq %rax, %r12             # keep the first result

    movq $3, %rdi
    call factorial

    movq %rax, %rdi
    addq %r12, %rdi             # the sum of both

    movq $SYS_exit, %rax
    syscall

factorial:
    pushq %rbx                  # the n of the call before
    movq %rdi, %rbx             # keep n
    movq $1, %rax               # the result when n is 0
    cmpq $0, %rdi
    je .Lend

    decq %rdi
    call factorial              # %rax = factorial(n - 1)
    imulq %rbx, %rax            # n x factorial(n - 1)

# A label that starts with .L is private to this file
.Lend:
    popq %rbx                   # give it back
    ret
