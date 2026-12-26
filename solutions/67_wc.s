# ----------------------------------------------------------------------
# Exercise 67: Project, Wc
# ----------------------------------------------------------------------
#
# The last project. You have built every part of it.
# wc counts the lines, the words and the bytes of a file:
#
#     $ ./build/wc poem.txt
#     4 23 118
#
# The file can be larger than your buffer:
# a word can start in one read and end in the next.
# If it cannot be opened or read, do the same as Cat.
#
# TASK
#
# Save after each step, and look at the result:
#
#     1. Count the bytes, and print 0 0 before them.
#     2. Count the lines: the bytes '\n'.
#     3. Count the words, as before.
#
# Then try your own code:
#
#     ./build/wc exercises/67_wc.s
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
SYS_openat = 257

AT_FDCWD = -100
O_RDONLY = 0
STDOUT = 1
STDERR = 2

SIZE = 4096

.section .rodata
error: .ascii "Cannot read the file\n"
error_len = . - error

.section .bss
buffer: .skip SIZE

.section .text
_start:
    movq $SYS_openat, %rax
    movq $AT_FDCWD, %rdi
    movq 16(%rsp), %rsi         # argv[1]
    movq $O_RDONLY, %rdx
    syscall
    cmpq $0, %rax
    jl failed
    movq %rax, %r12             # the file descriptor

    movq $0, %rbx               # lines
    movq $0, %r13               # words
    movq $0, %r14               # bytes
    movq $0, %r15               # 1 inside a word, 0 outside

next_read:
    movq $SYS_read, %rax
    movq %r12, %rdi
    leaq buffer(%rip), %rsi
    movq $SIZE, %rdx
    syscall
    cmpq $0, %rax
    jl failed
    je print_counts             # the end of the file

    addq %rax, %r14
    movq %rax, %rcx             # bytes left in the buffer
    leaq buffer(%rip), %rsi     # the address of the next byte

next_byte:
    movzbl (%rsi), %eax
    cmpq $'\n', %rax
    je new_line
    cmpq $' ', %rax
    je separator

    testq %r15, %r15
    jnz byte_done               # still in the same word
    movq $1, %r15               # a word starts here
    incq %r13
    jmp byte_done

new_line:
    incq %rbx                   # a new line is also a separator
separator:
    movq $0, %r15

byte_done:
    incq %rsi
    decq %rcx
    jnz next_byte
    jmp next_read

print_counts:
    movq %rbx, %rdi
    call print_number
    movq $32, %rdi
    call print_char
    movq %r13, %rdi
    call print_number
    movq $32, %rdi
    call print_char
    movq %r14, %rdi
    call print_number
    movq $'\n', %rdi
    call print_char
    xorl %edi, %edi
    jmp exit

failed:
    movq $SYS_write, %rax
    movq $STDERR, %rdi
    leaq error(%rip), %rsi
    movq $error_len, %rdx
    syscall
    movq $1, %rdi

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
