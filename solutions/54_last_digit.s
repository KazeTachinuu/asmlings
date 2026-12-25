# ----------------------------------------------------------------------
# Exercise 54: The Last Digit
# ----------------------------------------------------------------------
#
# How do you print the number 357?
# In memory it is one number. On the screen it is three characters.
# You have to take it apart, and a division by 10 does that:
#
#     357 / 10    is 35, and the remainder is 7
#
# The remainder is the last digit.
#
# A reminder of how divq works:
#
#     before    the number in %rax, and 0 in %rdx
#     divisor   in a register, never a number
#     after     the quotient in %rax, the remainder in %rdx
#
# TASK
#
# Write print_last_digit. It prints the last digit of %rdi.
# The digit 7 on the screen is the character 48 + 7.
#
# The program calls it with 357, 42 and 1000, so it must print 720.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .text
_start:
    movq $357, %rdi
    call print_last_digit
    movq $42, %rdi
    call print_last_digit
    movq $1000, %rdi
    call print_last_digit

    movq $10, %rdi              # a new line
    call print_char

    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall

print_last_digit:
    movq %rdi, %rax
    xorl %edx, %edx
    movq $10, %rcx
    divq %rcx
    movq %rdx, %rdi             # the remainder is the digit
    addq $48, %rdi              # and now a character
    call print_char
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
