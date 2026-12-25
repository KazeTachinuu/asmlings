# ----------------------------------------------------------------------
# Exercise 29: The Stack
# ----------------------------------------------------------------------
#
# The stack is a pile of values in memory.
# The last one you add is the first one you take back.
#
#     pushq %rax    adds %rax to the pile
#     popq %rax     takes the last value into %rax
#
# %rsp always holds the address of the last value.
# The stack grows towards lower addresses,
# so pushing makes %rsp smaller.
#
# TASK
#
# The program pushes 42, then 99. Get 42 into %rdi.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    pushq $42
    pushq $99

    popq %rax                   # 99, not needed
    popq %rdi                   # 42

    movq $SYS_exit, %rax
    syscall
