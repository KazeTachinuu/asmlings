# ----------------------------------------------------------------------
# Exercise 45: Local Variables
# ----------------------------------------------------------------------
#
# %rbx can keep one value during a call. What if you need more?
# A function can keep them in its frame, under the saved %rbp.
# They are its local variables:
#
#        (%rbp)    saved %rbp
#      -8(%rbp)    first local
#     -16(%rbp)    second local
#
# First, lower %rsp to reserve the room, 8 bytes for each.
# For four locals, it would be:
#
#     subq $32, %rsp
#
# Then a local is used like any place in memory:
#
#     movq %rcx, -8(%rbp)    writes %rcx in the first local
#
# Without the room, the next call pushes its return address there,
# and overwrites your first local.
#
# TASK
#
# Complete sum_of_cubes(a, b), with two locals.
# The plan is in the code.
# The sums are 35 and 65, so the exit code is 100.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $2, %rdi
    movq $3, %rsi
    call sum_of_cubes
    movq %rax, %rbx             # keep the first sum

    movq $1, %rdi
    movq $4, %rsi
    call sum_of_cubes

    movq %rax, %rdi
    addq %rbx, %rdi
    movq $SYS_exit, %rax
    syscall

sum_of_cubes:
    pushq %rbp
    movq %rsp, %rbp

    subq $16, %rsp              # room for two locals

    movq %rsi, -8(%rbp)         # first local = b
    call cube                   # a is still in %rdi
    movq %rax, -16(%rbp)        # second local = cube(a)

    movq -8(%rbp), %rdi
    call cube                   # cube(b)
    addq -16(%rbp), %rax

    movq %rbp, %rsp             # give the room back
    popq %rbp
    ret

# cube(n) returns n x n x n
cube:
    movq %rdi, %rax
    imulq %rdi, %rax
    imulq %rdi, %rax
    movq $0, %rdi               # it may change these registers,
    movq $0, %rsi               # because they are not preserved
    movq $0, %rcx
    ret
