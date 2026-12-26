# ----------------------------------------------------------------------
# Exercise 49: Reading a Number with C
# ----------------------------------------------------------------------
#
# In C, this reads a number:
#
#     long n;
#     scanf("%ld", &n);
#
# scanf writes in n, so it needs its address.
# Here, n is a local variable of main, at -8(%rbp).
#
# One rule for scanf and printf: put 0 in %eax before the call.
# It says that no argument is a floating-point number.
#
# TASK
#
# Read a number, then print its double.
# The end is given: it prints the number that is in %rsi.
#
#     echo 21 | ./build/scanf     prints 42
#
# ----------------------------------------------------------------------

.global main

.section .rodata
input:  .asciz "%ld"            # the 1st argument of scanf
output: .asciz "%ld\n"

.section .text
main:
    pushq %rbp
    movq %rsp, %rbp

    subq $16, %rsp              # n is at -8(%rbp)

    leaq input(%rip), %rdi
    leaq -8(%rbp), %rsi         # &n
    xorl %eax, %eax             # no floating-point argument
    call scanf@PLT

    movq -8(%rbp), %rsi         # n
    addq %rsi, %rsi

    leaq output(%rip), %rdi     # printf("%ld\n", %rsi)
    xorl %eax, %eax             # no floating-point argument
    call printf@PLT

    movq $0, %rax               # exit code
    movq %rbp, %rsp
    popq %rbp
    ret

# Tells the linker that the stack holds data, never code
.section .note.GNU-stack,"",@progbits
