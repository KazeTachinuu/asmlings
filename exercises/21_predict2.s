# ----------------------------------------------------------------------
# Exercise 21: Predict the Shift
# ----------------------------------------------------------------------
#
# Two hexadecimal digits are exactly 8 bits.
#
# TASK
#
# Without running it, what will the exit code be? Answer in decimal.
#
#     Prediction: ???
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
value: .quad 0x0A0B

.section .text
_start:
    movq value(%rip), %rax
    shrq $8, %rax
    movq %rax, %rdi

    movq $SYS_exit, %rax
    syscall
