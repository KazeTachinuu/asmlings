# ----------------------------------------------------------------------
# Exercise 52: Read What gcc Writes
# ----------------------------------------------------------------------
#
# gcc shows what it makes of a C file:
#
#     gcc -S -O0 mystery.c -o -
#
# mystery comes from there. It takes one number, n.
# gcc keeps every variable in the frame, even the argument.
#
# You will also meet:
#
#     .cfi_...      lines for debuggers: skip them
#     movl, addl    the same on 32 bits, for an int in C
#     leave         movq %rbp, %rsp and popq %rbp in one line
#
# To read the code of any program: objdump -d ./build/shout
#
# TASK
#
# Without running it, what does mystery(10) return?
# To start, give a name to -24(%rbp) and to -8(%rbp).
#
#     Answer: ???
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.text

_start:
    movq $10, %rdi
    call mystery

    movq %rax, %rdi
    movq $SYS_exit, %rax
    syscall

mystery:
    pushq %rbp
    movq %rsp, %rbp
    movq %rdi, -24(%rbp)
    movq $0, -8(%rbp)
    jmp .L2
.L3:
    movq -24(%rbp), %rax
    addq %rax, -8(%rbp)
    subq $2, -24(%rbp)
.L2:
    cmpq $0, -24(%rbp)
    jg .L3
    movq -8(%rbp), %rax
    popq %rbp
    ret
