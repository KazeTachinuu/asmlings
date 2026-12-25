# ----------------------------------------------------------------------
# Exercise 62: Greeting
# ----------------------------------------------------------------------
#
# Now you can print an argument. You have its address,
# and your function strlen gives you its length:
#
#     $ ./build/greet World
#     Hello, World
#
# Be careful: strlen moves %rdi, and write needs %rdi for STDOUT.
# So keep the address of the name in a register that nobody changes.
#
# TASK
#
# Print "Hello, ", then the first argument, then a new line.
# There is always one argument in the tests.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .rodata
hello: .ascii "Hello, "
hello_len = . - hello

.section .text
_start:
    # YOUR CODE HERE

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

# Returns in %rax the length of the text at the address in %rdi
strlen:
    xorl %eax, %eax
.Lnext_byte:
    cmpb $0, (%rdi)
    je .Lend_of_text
    incq %rax
    incq %rdi
    jmp .Lnext_byte
.Lend_of_text:
    ret
