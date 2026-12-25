# ----------------------------------------------------------------------
# Exercise 26: Making a Choice
# ----------------------------------------------------------------------
#
# Yes or no? To react to an answer, a program must skip lines.
# A jump continues at a label, in place of the next line:
#
#     jmp there          always jumps to the label there
#
#     cmpq $10, %rbx     compares %rbx with 10
#     je there           jumps only if they are equal
#
# With cmpq, a number always comes first.
# If they are different, je does nothing and the next line runs.
#
# How does je know? cmpq subtracts the two values, and keeps only
# notes about the result, called flags. je asks them: was it 0?
#
# TASK
#
# The program reads one character. The letter y is number 121.
# Exit with 1 for y, and with 0 for any other character.
# The two paths are written: add the choice between them.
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

    cmpq $121, %rax
    je is_yes

    movq $0, %rdi               # any other character
    jmp exit                    # skip the other path

is_yes:
    movq $1, %rdi               # the letter y

exit:
    movq $SYS_exit, %rax
    syscall
