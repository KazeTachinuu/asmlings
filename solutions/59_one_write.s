# ----------------------------------------------------------------------
# Exercise 59: Print in One Go
# ----------------------------------------------------------------------
#
# Countdown from 100 calls Linux 294 times, once for each character.
# A real program prepares the text in memory, and writes it once.
#
# The last digit comes out first. No problem: start at the end
# of the buffer, and go one byte back for each digit.
#
#     357 / 10    remainder 7    [ ][ ][ ][7]
#      35 / 10    remainder 5    [ ][ ][5][7]
#       3 / 10    remainder 3    [ ][3][5][7]
#                                    ^ the text starts here
#
# An address is a number, so you can calculate with it:
#
#     decq %rbx          goes back to the byte before
#     subq %rbx, %rcx    end - start: the length of the text
#
# TASK
#
# Complete print_number, without recursion. The two parts to write
# are in the code. %dl is the lowest byte of %rdx.
# The program must print 357, 4096 and 0, one on each line.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .bss
digits: .skip 20                # the largest number has 20 digits
digits_end:                     # the address just after them

.section .text
_start:
    movq $357, %rdi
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
    movq %rdi, %rax             # what is left of the number
    movq $10, %rcx
    leaq digits_end(%rip), %rsi

    # Part 1: divide, go one byte back, store the character.
    #         Again, until nothing is left of the number.
.Lnext_digit:
    xorl %edx, %edx
    divq %rcx
    addq $48, %rdx              # from a digit to a character
    decq %rsi
    movb %dl, (%rsi)
    testq %rax, %rax
    jnz .Lnext_digit

    # Part 2: %rsi is now the start of the text.
    #         Put its length in %rdx.
    leaq digits_end(%rip), %rdx
    subq %rsi, %rdx

    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    syscall                     # only one call for the whole number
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
