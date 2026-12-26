# ----------------------------------------------------------------------
# Exercise 26: Smaller or Larger
# ----------------------------------------------------------------------
#
# je has a family. After cmpq $20, %rbx, they jump if:
#
#     jne    %rbx is not equal to 20
#     jl     %rbx is less than 20
#     jle    %rbx is less than or equal to 20
#     jg     %rbx is greater than 20
#     jge    %rbx is greater than or equal to 20
#
# Read the comparison from right to left: %rbx first, then 20.
#
# TASK
#
# The program reads one character.
# Exit with 1 if it is a digit, or with 0 if it is not.
# The characters '0' to '9' follow each other: they are 48 to 57.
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

    cmpq $'0', %rax
    jl not_digit                # before 0
    cmpq $'9', %rax
    jg not_digit                # after 9

    movq $1, %rdi               # a digit
    jmp exit

not_digit:
    movq $0, %rdi

exit:
    movq $SYS_exit, %rax
    syscall
