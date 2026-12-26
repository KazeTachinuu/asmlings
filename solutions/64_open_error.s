# ----------------------------------------------------------------------
# Exercise 64: When It Fails
# ----------------------------------------------------------------------
#
# This program says that a file is there, even when it is not.
#
# strace shows the answer that Linux gave to each system call,
# after the = sign. The program received the same answer in %rax,
# but never looked at it.
#
# TASK
#
# Run it with strace: what does openat answer for a missing file?
# In that case, print error on STDERR, and exit with 1.
#
# STDERR, number 2, is the screen too, but only for errors.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
SYS_openat = 257
STDOUT = 1
STDERR = 2

AT_FDCWD = -100
O_RDONLY = 0                    # open for reading

.section .rodata
found: .ascii "The file is there\n"
found_len = . - found
error: .ascii "Cannot open the file\n"
error_len = . - error

.section .text
_start:
    movq $SYS_openat, %rax
    movq $AT_FDCWD, %rdi
    movq 16(%rsp), %rsi         # argv[1]
    movq $O_RDONLY, %rdx        # no MODE: no file is created
    syscall

    cmpq $0, %rax
    jl failed

    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq found(%rip), %rsi
    movq $found_len, %rdx
    syscall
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
