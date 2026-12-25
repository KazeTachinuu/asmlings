# ----------------------------------------------------------------------
# Exercise 28: Is There Anything?
# ----------------------------------------------------------------------
#
# Did we get any input? read answers with a number in %rax:
# how many bytes it read. 0 means that there is nothing left.
#
# To compare a register with zero, programs use testq:
#
#     testq %rbx, %rbx
#     jz nothing         jumps to nothing if %rbx is zero
#
# testq does an AND, forgets the result, and sets the flags.
# A value AND itself does not change, so it is 0 only for 0.
#
#     jz     jump if the result is zero
#     jnz    jump if the result is not zero
#
# TASK
#
# Exit with 1 if there was no input, or with 0 if there was some.
# This time, write both paths and their labels too.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_exit = 60
STDIN = 0
SIZE = 16

.section .bss
buffer: .skip SIZE

.section .text
_start:
    movq $SYS_read, %rax
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $SIZE, %rdx
    syscall                     # %rax is now the number of bytes

    testq %rax, %rax
    jz no_input

    movq $0, %rdi               # there was some input
    jmp exit

no_input:
    movq $1, %rdi

exit:
    movq $SYS_exit, %rax        # exit reads its code from %rdi
    syscall
