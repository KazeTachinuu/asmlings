# ----------------------------------------------------------------------
# Exercise 48: Calling C
# ----------------------------------------------------------------------
#
# Your code can also call the C library. The program then starts
# at main, a function. Its result is the exit code.
#
#     puts(text)      prints a text, then a new line
#     strlen(text)    returns the length of a text
#
# They are outside your file, so they need @PLT.
#
# C has one more rule: at each call, %rsp is a multiple of 16.
#
# TASK
#
# This program should print the message, and exit with
# its length, 15. But it crashes, and not in your code.
# Is the rule respected? Remember who called main, and how.
#
# ----------------------------------------------------------------------

.global main

.section .rodata
message: .asciz "Hello from ASM!"

.section .text

main:
    pushq %rbp                  # aligns the stack to 16 bytes

    leaq message(%rip), %rdi
    call puts@PLT

    leaq message(%rip), %rdi    # puts may have changed %rdi
    call strlen@PLT             # the length is in %rax

    popq %rbp
    ret                         # returns %rax

# Tells the linker that the stack holds data, never code
.section .note.GNU-stack,"",@progbits
