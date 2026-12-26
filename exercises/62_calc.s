# ----------------------------------------------------------------------
# Exercise 62: Project, Calc
# ----------------------------------------------------------------------
#
# A calculator, made with your own functions:
#
#     $ ./build/calc 12 + 30
#     42
#
# The sign is a text too: load its first byte to compare it.
#
#     '+'    add             'x'    multiply, with the letter x
#     '-'    subtract        '/'    divide, only the quotient
#
# The results are never negative.
#
# TASK
#
# Save after each step, and look at the result:
#
#     1. Make 12 + 30 work: two numbers, an addition, a print.
#     2. Look at the sign, and add the three others.
#     3. Exit with 1 for an unknown sign, a division by 0,
#        or not exactly three arguments.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

# YOUR CODE HERE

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

# Prints the number in %rdi, with a single write
.section .bss
digits: .skip 20
digits_end:

.section .text
print_number:
    movq %rdi, %rax
    movq $10, %rcx
    leaq digits_end(%rip), %rsi # fill the buffer from its end
.Lnext_place:
    xorl %edx, %edx
    divq %rcx
    addq $'0', %rdx
    decq %rsi
    movb %dl, (%rsi)
    testq %rax, %rax
    jnz .Lnext_place

    leaq digits_end(%rip), %rdx
    subq %rsi, %rdx             # the length
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    syscall
    ret

# Reads the digits at the address in %rdi, returns the number in %rax
to_number:
    xorl %eax, %eax
.Lnext_digit:
    movzbl (%rdi), %ecx
    subq $'0', %rcx
    jl .Lnot_a_digit
    cmpq $9, %rcx
    jg .Lnot_a_digit
    imulq $10, %rax
    addq %rcx, %rax
    incq %rdi
    jmp .Lnext_digit
.Lnot_a_digit:
    ret
