# ----------------------------------------------------------------------
# Exercise 20: Working with Bytes
# ----------------------------------------------------------------------
#
# Text is made of bytes, 8 bits each. To read a single byte, use movzbl:
#
#     movzbl (%rax), %ecx
#
#     (%rax)    the memory at the address in %rax
#     %ecx      the lower 32 bits of %rcx
#
# The rest of the register is filled with zeros.
#
# TASK
#
# Load the first byte of data into %edi. It is the letter A, or 65.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .rodata
data: .ascii "ABC"              # the bytes 65, 66, 67

.section .text
_start:
    leaq data(%rip), %rsi

    movzbl (%rsi), %edi

    # If more than one byte was read, the exit code is wrong
    movq %rdi, %rax
    shrq $8, %rax
    addq %rax, %rdi

    movq $SYS_exit, %rax
    syscall
