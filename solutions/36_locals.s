# ----------------------------------------------------------------------
# Exercise 36: Local Variables
# ----------------------------------------------------------------------
#
# A function keeps its local variables on the stack, below %rbp:
#
#     higher addresses
#
#       +------------------+
#       |  return address  |    8(%rbp)
#       +------------------+
#       |  saved %rbp      |     (%rbp)
#       +------------------+
#       |  first local     |   -8(%rbp)
#       +------------------+
#       |  second local    |  -16(%rbp)
#       +------------------+
#
#     lower addresses
#
# TASK
#
# Store 10 and 20 in two locals, then add them into %rdi.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    call add_locals
    movq $SYS_exit, %rax
    syscall

add_locals:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp              # room for two locals

    movq $10, -8(%rbp)
    movq $20, -16(%rbp)
    movq -8(%rbp), %rdi
    addq -16(%rbp), %rdi

    movq %rbp, %rsp             # give the room back
    popq %rbp
    ret
