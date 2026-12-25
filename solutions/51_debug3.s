# ----------------------------------------------------------------------
# Exercise 51: The Crash
# ----------------------------------------------------------------------
#
# This program should calculate 3 x 3 + 5 x 5 and exit with 34,
# but it stops with a segmentation fault: it used an address
# that does not belong to it.
#
# asmlings shows the line of the crash, and the registers.
# Often, that line is only the victim.
# The mistake was made earlier, by the code that gave the address.
#
# TASK
#
# Find where the bad address comes from, and fix it.
# The functions add_square and square are correct.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    subq $8, %rsp               # room for the total
    movq $0, (%rsp)

    leaq (%rsp), %rdi           # the address of the total
    movq $3, %rsi
    call add_square

    leaq (%rsp), %rdi           # add_square may change %rdi
    movq $5, %rsi
    call add_square

    movq (%rsp), %rdi
    addq $8, %rsp
    movq $SYS_exit, %rax
    syscall

# add_square(address, n) adds n x n to the value at the address
add_square:
    pushq %rdi                  # keep the address during the call
    movq %rsi, %rdi
    call square
    popq %rcx                   # the address
    addq %rax, (%rcx)
    ret

# square(n) returns n x n
square:
    movq %rdi, %rax
    imulq %rdi, %rax
    ret
