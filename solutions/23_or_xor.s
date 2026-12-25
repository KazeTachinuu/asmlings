# ----------------------------------------------------------------------
# Exercise 23: Set a Bit, Clear a Register
# ----------------------------------------------------------------------
#
# Only one bit changes between a capital letter and a small one:
#
#     A    65    0100 0001        B    66    0100 0010
#     a    97    0110 0001        b    98    0110 0010
#
# OR sets bits to 1, and leaves the others as they are:
#
#     1000 0100
#     0000 1100
#     1000 1100    1 where at least one side has a 1
#
#     orq $0b00001100, %rbx
#
# XOR gives 1 only where the two sides are different.
# So a register XOR itself is always 0. Programs do this
# all the time, because it is shorter than movq $0, %rbx:
#
#     xorl %ebx, %ebx        clears all of %rbx
#
# To change a byte in memory, load it and store it again:
#
#     movzbl (%rbx), %ecx    loads one byte
#     movb %cl, (%rbx)       stores one byte
#
# TASK
#
# 1. The program reads a letter, and %rsi holds its address.
#    Make it small in memory. A small letter must not change.
# 2. Put 0 in %rdi with XOR, for the exit code.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
STDIN = 0
STDOUT = 1

.section .bss
buffer: .skip 1

.section .text
_start:
    movq $SYS_read, %rax        # read one letter
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $1, %rdx
    syscall

    # Part 1: make it a small letter
    movzbl (%rsi), %eax
    orq $32, %rax               # 0010 0000
    movb %al, (%rsi)

    movq $SYS_write, %rax       # print it
    movq $STDOUT, %rdi
    leaq buffer(%rip), %rsi
    movq $1, %rdx
    syscall

    # Part 2: put 0 in %rdi
    xorl %edi, %edi

    movq $SYS_exit, %rax
    syscall
