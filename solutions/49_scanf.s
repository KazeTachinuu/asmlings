# ----------------------------------------------------------------------
# Exercise 49: Reading a Number with C
# ----------------------------------------------------------------------
#
# In C, this reads a number from the standard input:
#
#     long n;
#     scanf("%ld", &n);
#
# Why &n? scanf must write in n, so it needs its address.
# Here n is a local variable, in the frame of main.
#
# scanf can take any number of arguments. For such functions,
# %al must say how many of them are floating-point numbers.
# You have none, so set %eax to 0 just before the call.
#
# After the prologue, %rsp is a multiple of 16. Keep it like this:
# reserve 16 bytes, even if n needs only 8.
# After the call, n is in memory: read it from there.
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
