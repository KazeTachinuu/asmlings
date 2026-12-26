# ----------------------------------------------------------------------
# Exercise 39: Saving a Register
# ----------------------------------------------------------------------
#
# This loop should print 5 stars, then exit with the number
# of stars. But the stars never stop.
#
#     %rcx    how many stars are left
#     %rdi    how many stars are printed
#
# The code looks right. So look at the two registers instead:
# do they still hold what they should?
#
# TASK
#
# Find which lines change the two counts.
# Then keep the counts safe on the stack during that time.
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
