# ----------------------------------------------------------------------
# Exercise 22: Setting a Bit
# ----------------------------------------------------------------------
#
# One bit changes between a capital letter and a small one:
#
#     A    65    0100 0001
#     a    97    0110 0001
#
# OR sets bits to 1, and leaves the others as they are:
#
#     1000 0100
#     0000 1100
#     1000 1100    1 where at least one side has a 1
#
#     orq $0b00001100, %rbx
#
# TASK
#
# This program should make a letter small, by adding 32.
# It works for A. But a letter that is already small breaks.
# Find out why, then change one line.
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

    movzbl (%rsi), %eax
    orq $32, %rax               # 0010 0000
    movb %al, (%rsi)

    movq $SYS_write, %rax       # print it
    movq $STDOUT, %rdi
    leaq buffer(%rip), %rsi
    movq $1, %rdx
    syscall

    xorl %edi, %edi             # always 0: a short movq $0, %rdi
    movq $SYS_exit, %rax
    syscall
