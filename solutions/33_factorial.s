# ----------------------------------------------------------------------
# Exercise 33: Recursion
# ----------------------------------------------------------------------
#
# A function can call itself:
#
#     factorial(0)    is 1
#     factorial(n)    is n x factorial(n - 1)
#
# There is one problem: %rdi holds n, but the inner call needs it.
# So each call must save its own n on the stack first.
#
# Use .L labels inside a function. They are private to the file,
# so debuggers show only the name of the function.
#
# TASK
#
# Complete the function. factorial(5) is 120.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $5, %rdi
    call factorial
    movq %rax, %rdi             # the result
    movq $SYS_exit, %rax
    syscall

factorial:
    # Base case: if n == 0, return 1
    cmpq $0, %rdi
    jne .Lnot_base_case
    movq $1, %rax
    ret

.Lnot_base_case:
    pushq %rdi                  # save n
    subq $1, %rdi
    call factorial              # rax = factorial(n - 1)
    popq %rcx                   # restore n
    imulq %rcx, %rax
    ret
