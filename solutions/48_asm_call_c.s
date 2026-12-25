# ----------------------------------------------------------------------
# Exercise 48: Calling C
# ----------------------------------------------------------------------
#
# Now the other way around: your code calls the C library.
# With C, the program starts at main instead of _start.
# main is a function, and the value it returns is the exit code.
#
#     puts(text)      prints a text, then a new line
#     strlen(text)    returns the length of a text
#
# The argument is the address of a text made with .asciz.
# These functions are outside your file. Add @PLT to reach them:
#
#     call getchar@PLT
#
# C has one more rule: at each call, %rsp must be a multiple of 16.
# When main starts, it is off by 8, because of the return address.
# So push one register first, and pop it before you return.
# And remember: a C function may change %rdi.
#
# TASK
#
# Write main. It prints message with puts,
# then returns the length of message, given by strlen: 15.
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
