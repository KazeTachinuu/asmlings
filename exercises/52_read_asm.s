# ----------------------------------------------------------------------
# Exercise 52: Read What gcc Writes
# ----------------------------------------------------------------------
#
# Most people read assembly more often than they write it.
# gcc shows what it makes of a C file:
#
#     gcc -S -O0 mystery.c -o -
#
# The function mystery below comes from gcc. It takes one number, n.
# You know every instruction, but gcc has its own habits:
#
#   - It keeps every variable in the frame, even the argument,
#     and often changes it there, without a register.
#   - It uses no subq to reserve the room, because this function
#     calls nothing, so nothing will overwrite its locals.
#
# In other programs, you will also meet:
#
#     .cfi_startproc    lines for debuggers: skip all the .cfi ones
#     movl, addl        the same on 32 bits, for an int in C
#     leave             movq %rbp, %rsp and popq %rbp in one line
#     ja, jb            like jg and jl, for values never negative
#
# To read the code of any program: objdump -d ./build/shout
#
# TASK
#
# Without running it, what does mystery(10) return?
# Write it in place of the question marks.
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
