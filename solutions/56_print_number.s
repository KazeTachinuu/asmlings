# ----------------------------------------------------------------------
# Exercise 56: Print a Number
# ----------------------------------------------------------------------
#
# The last digit comes out first, but it must be printed last.
# So turn the work round. To print 123:
#
#     print 12, then print the digit 3
#
# And how do you print 12? It is the same problem,
# with a smaller number. So the function can call itself.
# Divide first. When the quotient is 0, do not call again:
# there is only the digit to print.
#
# While the function prints 12, the digit 3 has to wait.
# You know a place where values can wait, even many of them.
#
# TASK
#
# Write print_number. It prints the number in %rdi, in the right order.
# The program must print 123, 4096 and 0, one on each line.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .text
_start:
    movq $123, %rdi
    call print_number
    movq $10, %rdi              # a new line
    call print_char

    movq $4096, %rdi
    call print_number
    movq $10, %rdi
    call print_char

    movq $0, %rdi
    call print_number
    movq $10, %rdi
    call print_char

    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall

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
    addq $48, %rdi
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
