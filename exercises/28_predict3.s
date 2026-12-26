# ----------------------------------------------------------------------
# Exercise 28: Predict the Path
# ----------------------------------------------------------------------
#
# Follow the path of the CPU with your finger.
# At each jump, ask: is it taken or not?
#
# TASK
#
# Without running it, find the exit code.
# Write it in place of the question marks.
#
#     Prediction: ???
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $10, %rdi
    movq $20, %rbx

    cmpq %rbx, %rdi
    jge next
    addq %rbx, %rdi

next:
    subq $5, %rdi

    testq %rdi, %rdi
    jz end
    addq $1, %rdi

end:
    movq $SYS_exit, %rax
    syscall
