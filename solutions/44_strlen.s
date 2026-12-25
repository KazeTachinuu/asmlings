# ----------------------------------------------------------------------
# Exercise 44: The Length of a String
# ----------------------------------------------------------------------
#
# In C, a string ends with a byte that is 0.
# To find its length, count the bytes until you meet that one.
#
#     cmpb $0, (%rdi)    compares one byte of memory with 0
#     incq %rax          adds 1
#
# TASK
#
# Complete the function strlen. "Hello" has 5 characters.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .rodata
hello: .asciz "Hello"           # .asciz adds the final 0

.section .text
_start:
    leaq hello(%rip), %rdi
    call strlen

    movq %rax, %rdi             # the length
    movq $SYS_exit, %rax
    syscall

strlen:
    xorl %eax, %eax

.Lstrlen_loop:
    cmpb $0, (%rdi)
    je .Lstrlen_done
    incq %rax
    incq %rdi
    jmp .Lstrlen_loop

.Lstrlen_done:
    ret
