# ----------------------------------------------------------------------
# Exercise 45: Local Variables
# ----------------------------------------------------------------------
#
# A function can keep values in its frame, under the saved %rbp.
# They are its local variables:
#
#        (%rbp)    saved %rbp
#      -8(%rbp)    first local
#     -16(%rbp)    second local
#
# %rsp says where the next push goes.
#
# TASK
#
# sum_of_cubes(a, b) uses two locals. It should give 100,
# but it exits with 131. The calculation is right!
#
# In GDB, this shows the first local. Look at it before
# the first call of cube, then inside cube:
#
#     x/ga $rbp-8    the memory at -8(%rbp), with its name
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

    movq %rbp, %rsp             # drop everything above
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
