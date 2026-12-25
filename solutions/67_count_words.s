# ----------------------------------------------------------------------
# Exercise 67: Counting Words
# ----------------------------------------------------------------------
#
# How many words are there in this text?
#
#     "  two   words "
#
# Counting the spaces does not work: there can be several in a row.
# Count the places where a word starts:
#
#     this character is not a space,
#     and you were not inside a word
#
# So the program must remember one thing while it moves along:
# am I inside a word? A register can hold that, as 0 or 1.
#
# TASK
#
# Count the words. A space (32) and a new line (10) separate them.
# Leave the result in %rdi, and finish at the label done.
#
# The text is already read, and it can be empty.
# Four registers are ready for you.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
STDIN = 0
STDOUT = 1
SIZE = 4096

.section .bss
buffer: .skip SIZE

.section .text
_start:
    movq $SYS_read, %rax        # once is enough for a short text
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $SIZE, %rdx
    syscall

    movq %rax, %rcx             # how many bytes are left
    leaq buffer(%rip), %rsi     # the address of the next byte
    xorl %edi, %edi             # how many words
    xorl %edx, %edx             # 1 inside a word, 0 outside

next_byte:
    testq %rcx, %rcx
    jz done                     # no more bytes
    movzbl (%rsi), %eax
    incq %rsi
    decq %rcx

    cmpq $32, %rax              # a space
    je separator
    cmpq $10, %rax              # a new line
    je separator

    testq %rdx, %rdx
    jnz next_byte               # still in the same word
    movq $1, %rdx               # a word starts here
    incq %rdi
    jmp next_byte

separator:
    xorl %edx, %edx
    jmp next_byte

done:
    call print_number
    movq $10, %rdi              # a new line
    call print_char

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
