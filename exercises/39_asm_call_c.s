# ----------------------------------------------------------------------
# Exercise 39: Calling C
# ----------------------------------------------------------------------
#
# Now the other way around: your code calls the C library.
# With C, the program starts at main instead of _start,
# and main is a function.
#
# puts prints a string, whose address is its only argument:
#
#     call puts@PLT
#
# C also needs %rsp to be a multiple of 16 at each call.
# When main starts, it is off by 8, so push one register first.
#
# TASK
#
# Write main. It prints the message with puts, then returns 0.
#
# ----------------------------------------------------------------------

.global main

.section .rodata
message:
    .asciz "Hello from ASM!"

.section .text

# YOUR CODE HERE

# The stack holds data, never code
.section .note.GNU-stack,"",@progbits
