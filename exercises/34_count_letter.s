# ----------------------------------------------------------------------
# Exercise 34: Count the Letters
# ----------------------------------------------------------------------
#
# How many times is the letter a in "an avocado and a banana"?
# A text is an array too, with elements of 1 byte:
#
#     movzbl (%rbx, %rdx), %ecx     reads the byte at the index
#
# And where does the text end? .asciz is like .ascii,
# but it adds one more byte at the end: the number 0.
# Your loop can stop there.
#
# TASK
#
# Count the letter a in the text. In the code, it is $'a'.
# Put the result in %rdi. The exit code must be 8.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .rodata
text: .asciz "an avocado and a banana"

.section .text
_start:
    # YOUR CODE HERE

    movq $SYS_exit, %rax
    syscall
