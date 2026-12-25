# ----------------------------------------------------------------------
# Exercise 55: All the Digits
# ----------------------------------------------------------------------
#
# A division by 10 takes one digit off a number.
# Do it again with what is left, and you get all the digits:
#
#     123 / 10    is 12, remainder 3
#      12 / 10    is  1, remainder 2
#       1 / 10    is  0, remainder 1
#
# The last digit comes out first, so 123 is printed as 321.
# For now, that is what we want.
#
# The loop below works for 123. But for 4096, it prints 69.
#
# TASK
#
# Find why the loop stops too early, and fix it.
# The program must print 321, then 6904.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .text
_start:
    movq $123, %rdi
    call print_backwards
    movq $10, %rdi              # a new line
    call print_char

    movq $4096, %rdi
    call print_backwards
    movq $10, %rdi
    call print_char

    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall

print_backwards:
    pushq %rbx                  # the caller may use %rbx
    movq %rdi, %rbx             # what is left of the number

.Lnext_digit:
    movq %rbx, %rax
    xorl %edx, %edx
    movq $10, %rcx
    divq %rcx
    movq %rax, %rbx             # keep what is left for the next turn

    movq %rdx, %rdi
    addq $48, %rdi              # from a digit to a character
    call print_char

    testq %rbx, %rbx            # is something left of the number?
    jnz .Lnext_digit

    popq %rbx
    ret

# ----------------------------------------------------------------------
# Your function, from a previous exercise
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
