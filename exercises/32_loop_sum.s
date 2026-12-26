# ----------------------------------------------------------------------
# Exercise 32: Looping over an Array
# ----------------------------------------------------------------------
#
# Numbers side by side in memory are an array.
# Each .quad takes 8 bytes. This reads one of them:
#
#     movq (%rbx, %rdx, 8), %rax
#
#     %rbx    the address of the array
#     %rdx    the index: which number you want
#
# TASK
#
# Add up the four numbers of the array: 50.
# "Each number has 8 bytes, so the index moves by 8":
# this program follows that idea, and gets something else.
#
# In GDB, use display/d $rax to see each number it reads.
# Where does the second one come from?
#
# ----------------------------------------------------------------------

.global _start

SYS_exit = 60

.section .data
numbers: .quad 10, 20, 15, 5    # places 0 to 3
others:  .quad 104, 105, 106, 107, 108, 109, 110    # from place 4
         .quad 111, 112, 113, 114, 115, 116, 117
         .quad 118, 119, 120, 121, 122, 123, 124

.section .text
_start:
    leaq numbers(%rip), %rsi    # the address of the array
    movq $4, %rcx               # how many are left
    movq $0, %rdi               # the sum
    movq $0, %r8                # the index

next_number:
    movq (%rsi, %r8, 8), %rax
    addq %rax, %rdi
    addq $8, %r8                # go to the next number
    decq %rcx
    jnz next_number

    movq $SYS_exit, %rax
    syscall
