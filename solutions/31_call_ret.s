# ----------------------------------------------------------------------
# Exercise 31: Calling a Function
# ----------------------------------------------------------------------
#
# A function is a label that you can call,
# and that comes back when it is done.
#
#     call name    pushes the next instruction's address, then jumps
#     ret          pops that address, and jumps back to it
#
# TASK
#
# Write the function set_value. It puts 66 in %rdi and returns.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    call set_value
    movq $SYS_exit, %rax
    syscall

set_value:
    movq $66, %rdi
    ret
