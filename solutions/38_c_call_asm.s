# ----------------------------------------------------------------------
# Exercise 38: Called from C
# ----------------------------------------------------------------------
#
# Assembly is often used for small functions inside a C program.
# This file is built together with c_helpers/c_call_asm.c,
# which contains main and calls your function:
#
#     extern long multiply3(long a, long b, long c);
#
# C follows the calling convention you already know:
# arguments in %rdi, %rsi and %rdx, result in %rax.
#
# TASK
#
# Write multiply3. It returns the product of its three arguments.
#
# ----------------------------------------------------------------------

.global multiply3

.text

multiply3:
    movq %rdi, %rax
    imulq %rsi, %rax
    imulq %rdx, %rax
    ret

# The stack holds data, never code
.section .note.GNU-stack,"",@progbits
