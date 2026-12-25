# ----------------------------------------------------------------------
# Exercise 08: Addition and Subtraction
# ----------------------------------------------------------------------
#
# addq and subq change their destination:
#
#     addq SOURCE, DESTINATION    destination = destination + source
#     subq SOURCE, DESTINATION    destination = destination - source
#
# The source can be a number or a register:
#
#     addq $10, %rbx     adds 10 to %rbx
#     subq %rcx, %rbx    subtracts %rcx from %rbx
#
# TASK
#
# 50 people are on a train. More get on: their number is in %rax.
# Then 25 people get off.
# Exit with the number of people still on the train: 42.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $50, %rdi              # on the train
    movq $17, %rax              # they get on

    addq %rax, %rdi             # 50 + 17 = 67
    subq $25, %rdi              # 67 - 25 = 42

    movq $SYS_exit, %rax
    syscall
