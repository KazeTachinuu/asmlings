# ----------------------------------------------------------------------
# Exercise 56: From Text to a Number
# ----------------------------------------------------------------------
#
# When someone types 123, you receive the bytes 49, 50 and 51.
# Read them from left to right, and keep a total:
#
#     you see 1    the total is 1
#     you see 2    it was 1, now it is 12
#     you see 3    it was 12, now it is 123
#
# What do you do to 12 and 3, to get 123?
#
# TASK
#
# Write to_number. It reads the text at %rdi,
# and returns the number in %rax. It stops at the first byte
# that is not between '0' and '9'.
# The program adds 1 and prints the result: 124 for 123.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
STDIN = 0
STDOUT = 1
SIZE = 32

.section .bss
buffer: .skip SIZE

.section .text
_start:
    movq $SYS_read, %rax
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $SIZE, %rdx
    syscall

    leaq buffer(%rip), %rdi
    call to_number

    movq %rax, %rdi
    incq %rdi                   # only works with a real number
    call print_number
    movq $'\n', %rdi
    call print_char

    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall

to_number:
    xorl %eax, %eax             # the total
.Lnext_digit:
    movzbl (%rdi), %ecx
    subq $'0', %rcx             # from a character to a digit
    jl .Lnot_a_digit
    cmpq $9, %rcx
    jg .Lnot_a_digit
    imulq $10, %rax
    addq %rcx, %rax
    incq %rdi
    jmp .Lnext_digit
.Lnot_a_digit:
    ret

# ----------------------------------------------------------------------
# Your functions, from the exercises before
# ----------------------------------------------------------------------

# Prints the character in %rdi
.section .bss
char: .skip 1

.section .text
print_char:
    movb %dil, char(%rip)
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq char(%rip), %rsi
    movq $1, %rdx
    syscall
    ret

# Prints the number in %rdi
print_number:
    movq %rdi, %rax
    xorl %edx, %edx
    movq $10, %rcx
    divq %rcx
    pushq %rdx                  # the last digit waits here
    testq %rax, %rax
    jz .Lprint_digit
    movq %rax, %rdi
    call print_number           # what is left comes first
.Lprint_digit:
    popq %rdi
    addq $'0', %rdi
    call print_char
    ret
