# ----------------------------------------------------------------------
# Exercise 23: Conditional Jumps
# ----------------------------------------------------------------------
#
# Read a comparison from right to left. After cmpq $20, %rax:
#
#     je     jumps if %rax is equal to 20
#     jne    jumps if it is not equal
#     jl     jumps if it is less
#     jle    jumps if it is less or equal
#     jg     jumps if it is greater
#     jge    jumps if it is greater or equal
#
# These are for signed numbers.
# For unsigned numbers, use jb (below) and ja (above) instead.
#
# TASK
#
# Is 30 less than 20? Replace jmp, which always jumps,
# with the right conditional jump.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $30, %rax
    cmpq $20, %rax
    jl is_less                  # not taken: 30 is not less than 20

    movq $0, %rdi               # not less
    jmp exit

is_less:
    movq $1, %rdi               # less

exit:
    movq $SYS_exit, %rax
    syscall
