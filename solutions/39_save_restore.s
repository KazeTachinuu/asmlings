# ----------------------------------------------------------------------
# Exercise 39: Saving a Register
# ----------------------------------------------------------------------
#
# This loop should print 5 stars, then exit with the number of stars.
# But the stars never stop.
#
#     %rcx    how many stars are left
#     %rdi    how many stars are printed
#
# But write needs %rdi for its own argument,
# and syscall overwrites %rcx. Both counts are lost at the first star.
#
# The stack solves this. Save a register before it is overwritten,
# and restore it afterwards. The last one pushed is popped first.
# The syscall does not touch the stack.
#
# TASK
#
# Repair the loop: keep both counts safe around the write.
# The program must print ***** and exit with 5.
#
# ----------------------------------------------------------------------

.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .rodata
star: .ascii "*"

.section .text
_start:
    movq $5, %rcx               # stars left
    movq $0, %rdi               # stars printed

next_star:
    pushq %rcx
    pushq %rdi

    movq $SYS_write, %rax
    movq $STDOUT, %rdi          # overwrites %rdi
    leaq star(%rip), %rsi
    movq $1, %rdx
    syscall                     # overwrites %rcx

    popq %rdi                   # last pushed, first restored
    popq %rcx

    incq %rdi
    decq %rcx
    jnz next_star

    movq $SYS_exit, %rax
    syscall
