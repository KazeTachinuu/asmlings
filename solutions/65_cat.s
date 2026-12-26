# ----------------------------------------------------------------------
# Exercise 65: Project, Cat
# ----------------------------------------------------------------------
#
# cat is one of the most used commands in a terminal.
# It prints a file, or its standard input when no file is given:
#
#     $ ./build/cat file.txt
#     $ echo Hello | ./build/cat
#
# read can fail too, on a folder for example:
# its result is then negative.
#
# TASK
#
# Save after each step, and look at the result:
#
#     1. Print the standard input, as in Echo.
#     2. If there is an argument, open that file and print it.
#     3. If it cannot be opened or read, print this on STDERR,
#        then exit with 1:
#
#     Cannot read the file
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
STDERR = 2

SIZE = 4096

.section .rodata
error: .ascii "Cannot read the file\n"
error_len = . - error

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
    cmpq $0, %rax
    jl failed
    movq %rax, %r12             # the file descriptor

copy:
    movq $SYS_read, %rax
    movq %r12, %rdi
    leaq buffer(%rip), %rsi
    movq $SIZE, %rdx
    syscall
    cmpq $0, %rax
    jl failed
    je finished                 # 0 bytes: the end of the file

    movq %rax, %rdx             # only the bytes that were read
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq buffer(%rip), %rsi
    syscall
    jmp copy

finished:
    xorl %edi, %edi
    jmp exit

failed:
    movq $SYS_write, %rax
    movq $STDERR, %rdi
    leaq error(%rip), %rsi
    movq $error_len, %rdx
    syscall
    movq $1, %rdi

exit:
    movq $SYS_exit, %rax
    syscall
