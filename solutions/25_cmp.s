# ----------------------------------------------------------------------
# Exercise 25: Making a Choice
# ----------------------------------------------------------------------
#
# To make a choice, a program must skip lines.
# A jump continues at a label, in place of the next line:
#
#     jmp there          always jumps to the label there
#
#     cmpq $10, %rbx     compares %rbx with 10
#     je there           jumps only if they are equal
#
# TASK
#
# The program reads one character, and compares it with 'y'.
# It should exit with 1 for y, and with 0 for the others.
# But it says yes to everything.
#
# Follow the lines for the letter n with your finger.
# Then add one line.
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

    cmpq $'y', %rax
    je is_yes

    movq $0, %rdi               # any other character
    jmp exit                    # skip the other path

is_yes:
    movq $1, %rdi               # the letter y

exit:
    movq $SYS_exit, %rax
    syscall
