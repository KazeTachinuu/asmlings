# ----------------------------------------------------------------------
# Exercise 38: The Stack
# ----------------------------------------------------------------------
#
# There are only 16 registers. When you need more room,
# you can put values aside on the stack, a pile of values in memory.
# The last one you add is the first one you take back.
#
#     pushq %rbx    adds a copy of %rbx to the pile
#     popq %rbx     takes the last value off the pile, into %rbx
#
# %rsp always holds the address of the last value.
# The stack grows towards lower addresses,
# so a push makes %rsp smaller by 8, and a pop makes it larger by 8.
#
# TASK
#
# The program pushes 42, then 99.
# Take both values back, and exit with 99 - 42, which is 57.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    pushq $42
    pushq $99

    popq %rdi                   # 99, the last one pushed
    popq %rcx                   # 42
    subq %rcx, %rdi

    movq $SYS_exit, %rax        # exit reads its code from %rdi
    syscall
