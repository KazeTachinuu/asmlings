# ----------------------------------------------------------------------
# Exercise 47: Called from C
# ----------------------------------------------------------------------
#
# Assembly is often used for small functions inside a C program.
# This file is built together with c_helpers/c_call_asm.c.
# That file contains main, and calls your function several times:
#
#     extern long sum_array(const long *numbers, long count);
#
# numbers is the address of the first number.
# C follows the calling convention too, so nothing changes for you:
#
#     %rdi    numbers
#     %rsi    count
#     %rax    the result
#
# main checks each sum. It exits with 1 or 2 when a normal array
# fails, and with 3 when the empty one fails.
#
# TASK
#
# sum_array works, except when count is 0: it reads a number
# that is not in the array. Fix it, so that this sum is 0.
# The exit code must be 0.
#
# ----------------------------------------------------------------------

.global sum_array               # the C file can now see this name

.text

sum_array:
    movq $0, %rax               # the sum
    movq $0, %rcx               # the index

next_number:
    cmpq %rsi, %rcx             # before the first read too
    jge end_of_array
    addq (%rdi, %rcx, 8), %rax
    incq %rcx
    jmp next_number

end_of_array:
    ret

# Tells the linker that the stack holds data, never code
.section .note.GNU-stack,"",@progbits
