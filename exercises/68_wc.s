# ----------------------------------------------------------------------
# Exercise 68: Project, Wc
# ----------------------------------------------------------------------
#
# This is the last project. You have built every part of it.
# wc counts the lines, the words and the bytes of a file:
#
#     $ ./build/wc poem.txt
#     4 23 118
#
#     lines    how many new line characters (10) there are
#     words    separated by spaces (32) and new lines, as before
#     bytes    the size of the file, which can be larger than a buffer
#
# A word can start in one read and end in the next.
# If the file cannot be opened or read, print the same error as Cat
# on STDERR, and exit with 1.
#
# TASK
#
# Save after each step, and look at the result:
#
#     1. Count the bytes, and print 0 0 before them.
#     2. Count the lines.
#     3. Count the words.
#
# When it passes, try it on your own code:
#
#     ./build/wc exercises/68_wc.s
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
