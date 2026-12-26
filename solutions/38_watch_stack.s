# ----------------------------------------------------------------------
# Exercise 38: Watch the Stack
# ----------------------------------------------------------------------
#
# GDB can show the stack. x means: examine the memory.
#
#     x/3gd $rsp    3 values, g: of 8 bytes, d: in decimal
#
# The last value pushed comes first. After a push of 10, 20 and 30:
#
#     0x7fffffffe0a8: 30      20
#     0x7fffffffe0b8: 10
#
# They are at (%rsp), 8(%rsp) and 16(%rsp).
#
# TASK
#
# Stop at checkpoint in GDB.
# What is the second value, at 8(%rsp)?
#
#     Answer: 3570
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $37, %rbx
    imulq $41, %rbx
    pushq %rbx

    addq $268, %rbx
    pushq %rbx

    imulq $3, %rbx
    pushq %rbx

    popq %rcx
    popq %rdx
    subq %rdx, %rcx
    pushq %rcx
    pushq %rdx

checkpoint:
    popq %rcx
    popq %rdx
    popq %rbx

    movq $0, %rdi
    movq $SYS_exit, %rax
    syscall
