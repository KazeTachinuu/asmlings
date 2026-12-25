# ----------------------------------------------------------------------
# Exercise 45: Greeting
# ----------------------------------------------------------------------
#
# Print "Hello, " and then the first argument. With the argument World:
#
#     Hello, World
#
# argv[1] is the address of a string.
# Its length is not known in advance, but you have a function for that.
#
# TASK
#
# Print the greeting. It takes two write system calls.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .rodata
hello: .ascii "Hello, "
hello_len = . - hello

.section .text
_start:
    # Get argv[1]
    movq 16(%rsp), %r12

    # Print "Hello, "
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq hello(%rip), %rsi
    movq $hello_len, %rdx
    syscall

    # Print argv[1] (use strlen to get length)
    movq %r12, %rdi
    call strlen
    movq %rax, %rdx             # length: before rax is reused
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    movq %r12, %rsi             # strlen moved rdi, r12 is intact
    syscall

    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall

strlen:
    xorl %eax, %eax
.Lloop:
    cmpb $0, (%rdi)
    je .Ldone
    incq %rax
    incq %rdi
    jmp .Lloop
.Ldone:
    ret
