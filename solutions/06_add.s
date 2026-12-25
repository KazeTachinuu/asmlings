# ----------------------------------------------------------------------
# Exercise 06: Addition
# ----------------------------------------------------------------------
#
# addq adds the source to the destination:
#
#     addq SOURCE, DESTINATION
#
# The source can be a number or a register:
#
#     addq $10, %rax     adds 10 to %rax
#     addq %rbx, %rax    adds %rbx to %rax
#
# TASK
#
# %rdi contains 10. Make it 42 by adding to it.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $10, %rdi

    addq $32, %rdi              # 10 + 32 = 42

    movq $SYS_exit, %rax
    syscall
