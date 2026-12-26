# ----------------------------------------------------------------------
# Exercise 35: Echo
# ----------------------------------------------------------------------
#
# Your buffer has 16 bytes. What if the input is longer?
# The next read gives you the next bytes. So you need a loop:
#
#     read some bytes
#     if there are none, leave
#     write these bytes
#     start again
#
# TASK
#
# Print exactly what comes from the standard input, of any size.
# Do not change the size of the buffer.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
STDIN = 0
STDOUT = 1
SIZE = 16

.section .bss
buffer: .skip SIZE

.section .text
_start:
next_block:
    movq $SYS_read, %rax
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $SIZE, %rdx
    syscall

    testq %rax, %rax
    jz end_of_input

    movq %rax, %rdx             # before %rax is used again
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq buffer(%rip), %rsi
    syscall
    jmp next_block

end_of_input:
    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall
