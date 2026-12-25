# ----------------------------------------------------------------------
# Exercise 27: Smaller or Larger
# ----------------------------------------------------------------------
#
# Is this character a digit? The digits 0 to 9 are
# the characters 48 to 57, so "is it equal?" is not enough.
#
# je has a family. After cmpq $20, %rbx they mean:
#
#     jne    jump if %rbx is not equal to 20
#     jl     jump if %rbx is less than 20
#     jle    jump if %rbx is less than or equal to 20
#     jg     jump if %rbx is greater than 20
#     jge    jump if %rbx is greater than or equal to 20
#
# Read the comparison from right to left: %rbx first, then 20.
#
# TASK
#
# The program reads one character.
# Exit with 1 if it is a digit, or with 0 if it is not.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_exit = 60
STDIN = 0

.section .bss
buffer: .skip 1

.section .text
_start:
    movq $SYS_read, %rax        # read one character
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $1, %rdx
    syscall
    movzbl (%rsi), %eax         # the character is now in %rax

    cmpq $48, %rax
    jl not_digit                # before 0
    cmpq $57, %rax
    jg not_digit                # after 9

    movq $1, %rdi               # a digit
    jmp exit

not_digit:
    movq $0, %rdi

exit:
    movq $SYS_exit, %rax
    syscall
