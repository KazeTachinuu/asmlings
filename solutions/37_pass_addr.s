# ----------------------------------------------------------------------
# Exercise 37: Passing an Address
# ----------------------------------------------------------------------
#
# Some functions write their result in memory that you provide.
# You give them the address of that memory.
#
#     subq $8, %rsp        makes room for 8 bytes on the stack
#     leaq (%rsp), %rdi    puts the address of that room in %rdi
#     addq $8, %rsp        gives the room back
#
# TASK
#
# The function store_42 writes 42 at the address in %rdi.
# Give it some room on the stack, then exit with the value it wrote.
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    subq $8, %rsp               # room for one 64-bit value
    leaq (%rsp), %rdi           # its address
    call store_42
    movq (%rsp), %rdi           # the value stored there
    addq $8, %rsp

    movq $SYS_exit, %rax
    syscall

# This function stores 42 at the address given in %rdi
store_42:
    movq $42, (%rdi)
    ret
