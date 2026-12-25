# ----------------------------------------------------------------------
# Exercise 48: Your Own cat
# ----------------------------------------------------------------------
#
# The real cat command prints a file,
# or its standard input when no file is given. Yours will do the same.
#
#     ./cat file.txt    prints the file, whatever its size
#     ./cat             prints the standard input
#
# If the file cannot be opened, the exit code is 1.
#
# TASK
#
# Write the whole program. asmlings tests all these cases.
# There is nothing to start from this time:
# you know everything you need.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
SYS_openat = 257

AT_FDCWD = -100
O_RDONLY = 0
STDIN = 0
STDOUT = 1
SIZE = 4096

.section .bss
buffer: .skip SIZE

.section .text
_start:
    movq $STDIN, %r12           # used when no file is given
    cmpq $1, (%rsp)             # argc
    je copy

    movq $SYS_openat, %rax
    movq $AT_FDCWD, %rdi
    movq 16(%rsp), %rsi         # argv[1]
    movq $O_RDONLY, %rdx
    syscall
    testq %rax, %rax
    js failed
    movq %rax, %r12             # file descriptor

copy:
    movq $SYS_read, %rax
    movq %r12, %rdi
    leaq buffer(%rip), %rsi
    movq $SIZE, %rdx
    syscall
    testq %rax, %rax
    js failed
    jz finished                 # 0 bytes: the end of the file

    movq %rax, %rdx             # bytes read
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq buffer(%rip), %rsi
    syscall
    testq %rax, %rax
    js failed
    jmp copy

finished:
    xorl %edi, %edi
    jmp exit

failed:
    movq $1, %rdi

exit:
    movq $SYS_exit, %rax
    syscall
