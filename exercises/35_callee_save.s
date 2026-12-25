# ----------------------------------------------------------------------
# Exercise 35: Registers to Preserve
# ----------------------------------------------------------------------
#
# The calling convention also says which registers survive a call:
#
#     preserved        %rbx, %rbp, %r12 to %r15
#     not preserved    all the others, including the arguments
#
# A function may use a preserved register,
# but it must save it first and restore it before returning.
#
# TASK
#
# The caller keeps 73 in %rbx, but the function overwrites it.
# Make the function preserve %rbx.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $73, %rbx              # the caller uses %rbx

    call clobber_func

    movq %rbx, %rdi             # it must still be 73
    movq $SYS_exit, %rax
    syscall

clobber_func:
    # YOUR CODE HERE

    movq $999, %rbx             # overwrites it

    # YOUR CODE HERE

    ret
