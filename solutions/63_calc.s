# ----------------------------------------------------------------------
# Exercise 63: Project, Calc
# ----------------------------------------------------------------------
#
# A calculator for the terminal, made with your own functions:
#
#     $ ./build/calc 12 + 30
#     42
#     $ ./build/calc 7 / 2
#     3
#
# The sign is a text too: load its first byte to compare it.
#
#     +    43        x    120, the letter x, to multiply
#     -    45        /    47, gives only the quotient
#
# The results are never negative in the tests.
#
# TASK
#
# Save after each step, and look at the result:
#
#     1. Make 12 + 30 work: two numbers, an addition, a print.
#     2. Look at the sign, and add the three others.
#     3. Exit with 1 when something is wrong: an unknown sign,
#        a division by 0, or not exactly three arguments.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .text
_start:
    cmpq $4, (%rsp)             # the name, and three arguments
    jne failed

    movq 16(%rsp), %rdi
    call to_number
    movq %rax, %rbx             # the first number

    movq 32(%rsp), %rdi
    call to_number
    movq %rax, %r12             # the second number

    movq 24(%rsp), %rsi
    movzbl (%rsi), %eax         # the sign
    cmpq $43, %rax
    je plus
    cmpq $45, %rax
    je minus
    cmpq $120, %rax
    je times
    cmpq $47, %rax
    je divide

failed:
    movq $1, %rdi
    jmp exit

plus:
    addq %r12, %rbx
    jmp print_result

minus:
    subq %r12, %rbx
    jmp print_result

times:
    imulq %r12, %rbx
    jmp print_result

divide:
    testq %r12, %r12
    jz failed
    movq %rbx, %rax
    xorl %edx, %edx
    divq %r12
    movq %rax, %rbx

print_result:
    movq %rbx, %rdi
    call print_number
    movq $10, %rdi              # a new line
    call print_char
    xorl %edi, %edi

exit:
    movq $SYS_exit, %rax
    syscall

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
    addq $48, %rdx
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
    subq $48, %rcx
    jl .Lnot_a_digit
    cmpq $9, %rcx
    jg .Lnot_a_digit
    imulq $10, %rax
    addq %rcx, %rax
    incq %rdi
    jmp .Lnext_digit
.Lnot_a_digit:
    ret
