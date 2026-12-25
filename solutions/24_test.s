# ----------------------------------------------------------------------
# Exercise 24: Testing for Zero
# ----------------------------------------------------------------------
#
# testq calculates the AND of two values and only sets the flags.
# Use the same register twice to know if it is zero:
#
#     testq %rax, %rax
#
#     jz     jumps if it is zero
#     jnz    jumps if it is not zero
#
# TASK
#
# Exit with 1 if %rdi is zero, or 0 if it is not. Use testq.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $0, %rdi               # the value to test

    testq %rdi, %rdi
    jz is_zero

not_zero:
    movq $0, %rdi
    jmp exit

is_zero:
    movq $1, %rdi

exit:
    movq $SYS_exit, %rax
    syscall
