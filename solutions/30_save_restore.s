# ----------------------------------------------------------------------
# Exercise 30: Saving a Register
# ----------------------------------------------------------------------
#
# When you need a register that is already in use,
# save it on the stack and take it back afterwards.
#
# TASK
#
# Save %rdi before it is overwritten, then restore it.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $55, %rdi              # the value to keep

    pushq %rdi

    movq $999, %rdi             # overwrites it

    popq %rdi

    movq $SYS_exit, %rax
    syscall
