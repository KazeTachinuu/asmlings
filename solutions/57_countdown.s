# ----------------------------------------------------------------------
# Exercise 57: Project, Countdown
# ----------------------------------------------------------------------
#
# Text comes in, your program calculates, and text comes out:
#
#     $ echo 3 | ./build/countdown
#     3
#     2
#     1
#     0
#
# The number has at most 9 digits.
# Your functions are at the end of the file, ready to use.
#
# TASK
#
# Write the start of the program: the buffer and _start.
# Save after each step, and look at the result:
#
#     1. Read the text, make it a number, and print it once.
#     2. Print it in a loop that subtracts 1, and stops after 0.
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
    movq %rax, %rbx             # survives the calls below

count:
    movq %rbx, %rdi
    call print_number
    movq $'\n', %rdi            # a new line
    call print_char
    testq %rbx, %rbx
    jz finished                 # 0 was printed: stop here
    decq %rbx
    jmp count

finished:
    movq $SYS_exit, %rax
    xorl %edi, %edi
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
