# ----------------------------------------------------------------------
# Exercise 35: Count the Letters
# ----------------------------------------------------------------------
#
# How many times is the letter a in "an avocado and a banana"?
#
# A text is an array too, with elements of 1 byte.
# You can leave the size out when it is 1:
#
#     movzbl (%rbx, %rdx), %ecx     reads the byte at the index
#
# And where does the text end? .asciz is like .ascii,
# but it adds one more byte at the end: the number 0.
# No character of the text is 0, so your loop can stop there.
#
# TASK
#
# Count the letter a in the text. It is the byte 97.
# Put the result in %rdi. The exit code must be 8.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .rodata
text: .asciz "an avocado and a banana"

.section .text
_start:
    leaq text(%rip), %rsi
    xorl %edi, %edi             # how many so far
    xorl %r8d, %r8d             # the index

next_letter:
    movzbl (%rsi, %r8), %eax
    testq %rax, %rax
    jz end_of_text
    cmpq $97, %rax
    jne not_an_a
    incq %rdi
not_an_a:
    incq %r8
    jmp next_letter

end_of_text:
    movq $SYS_exit, %rax
    syscall
