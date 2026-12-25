# ----------------------------------------------------------------------
# Exercise 65: Reading a File
# ----------------------------------------------------------------------
#
# Now the other way: read a file, and print it.
# Open it as before, with O_RDONLY in %rdx.
# No file is created, so %r10 is not needed.
#
# The buffer has only 16 bytes, so you need a loop,
# as you did for the standard input.
# This time, read can give three kinds of results:
#
#     positive    the number of bytes: write them, then read again
#     0           the end of the file
#     negative    an error, for example if the name is a folder
#
# TASK
#
# Print the file given as first argument.
# If it cannot be opened, or cannot be read, jump to failed.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
SYS_openat = 257

AT_FDCWD = -100
O_RDONLY = 0
STDOUT = 1
STDERR = 2
SIZE = 16

.section .rodata
error: .ascii "Cannot read the file\n"
error_len = . - error

.section .bss
buffer: .skip SIZE

.section .text
_start:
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
