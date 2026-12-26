# ----------------------------------------------------------------------
# Exercise 60: The Length of a Text
# ----------------------------------------------------------------------
#
# argv[1] is the address of a text. To print it, you need its length.
# A text given as an argument ends with a byte that is 0.
# So count the bytes until you meet it.
#
# You can compare a byte in memory without loading it first:
#
#     cmpb $'A', (%rbx)    compares the byte at %rbx with 'A'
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
