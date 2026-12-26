# ----------------------------------------------------------------------
# Exercise 47: Called from C
# ----------------------------------------------------------------------
#
# Assembly is often a small function inside a C program.
# Here, main is in c_helpers/c_call_asm.c. It calls your function:
#
#     long sum_array(const long *numbers, long count);
#
# C follows the same calling convention:
#
#     %rdi    numbers, the address of the first one
#     %rsi    count
#     %rax    the result
#
# TASK
#
# main makes three tests, and exits with 0 when all of them pass.
# Open the C file to see which one fails, then fix sum_array.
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
