# ----------------------------------------------------------------------
# Exercise 51: The Crash
# ----------------------------------------------------------------------
#
# This program should calculate 3 x 3 + 5 x 5 and exit with 34,
# but it uses an address that does not belong to it.
#
# The line that crashes is often only the victim.
# Run it in GDB: which bad address does it use?
# It was in %rdi before. This stops each time %rdi changes:
#
#     watch $rdi     after starti
#     continue       go on until the next stop
#
# TASK
#
# Find the change that loses the address, and fix the program.
# The functions add_square and square are correct.
#
# Later, try GEF or pwndbg: GDB with more on the screen.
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
