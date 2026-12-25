# ----------------------------------------------------------------------
# Exercise 61: The Length of a Text
# ----------------------------------------------------------------------
#
# argv[1] gives you the address where a text starts.
# To print it, you also need its length. How do you find it?
#
# A text given as an argument ends with a byte that is 0.
# So walk through the text, and count until you meet that byte.
#
# You can compare a byte in memory without loading it first:
#
#     cmpb $65, (%rbx)    compares the byte at the address in %rbx
#                         with 65
#
# TASK
#
# 1. In _start, put argv[1] in %rdi. The stack holds it at 16(%rsp).
#    It is already an address: load it with movq.
# 2. Complete strlen. It returns the length of the text at %rdi.
#
# The program exits with the length: 8 for assembly.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .text
_start:
    movq 16(%rsp), %rdi         # argv[1]

    call strlen

    movq %rax, %rdi             # the length
    movq $SYS_exit, %rax
    syscall

strlen:
    xorl %eax, %eax             # the count

.Lnext_byte:
    cmpb $0, (%rdi)
    je .Lend_of_text
    incq %rax
    incq %rdi
    jmp .Lnext_byte

.Lend_of_text:
    ret
