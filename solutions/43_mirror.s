# ----------------------------------------------------------------------
# Exercise 43: Project, Mirror
# ----------------------------------------------------------------------
#
# Print a line backwards:
#
#     $ echo hello | ./build/mirror
#     olleh
#
# A stack gives back the last value first. So push the letters
# one by one, and pop them: they come out in reverse order.
#
#     movzbl (%rbx), %eax    loads one letter
#     pushq %rax             a push is always 8 bytes, even for a letter
#
# The line has at most 63 characters, then Enter.
# Enter stays at the end: it is not part of the word.
#
# TASK
#
# Write the whole program, and exit with 0.
# Save after each step, and look at the result:
#
#     1. Read the line, and print it as it is.
#     2. Write the function reverse(address, length). It pushes all
#        the letters, then pops them back into the buffer.
#     3. Call it between read and write.
#
# ----------------------------------------------------------------------

.global _start

SYS_read = 0
SYS_write = 1
SYS_exit = 60
STDIN = 0
STDOUT = 1

SIZE = 64

.section .bss
buffer: .skip SIZE

.section .text
_start:
    movq $SYS_read, %rax
    movq $STDIN, %rdi
    leaq buffer(%rip), %rsi
    movq $SIZE, %rdx
    syscall
    movq %rax, %rbx             # keep the number of bytes

    leaq buffer(%rip), %rdi
    movq %rbx, %rsi
    decq %rsi                   # without Enter
    call reverse

    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq buffer(%rip), %rsi
    movq %rbx, %rdx
    syscall

    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall

# reverse(address, length) turns the text round, in place
reverse:
    movq $0, %rcx               # the index
push_next:
    cmpq %rsi, %rcx
    jge all_pushed
    movzbl (%rdi, %rcx), %eax
    pushq %rax
    incq %rcx
    jmp push_next

all_pushed:
    movq $0, %rcx               # from the first place again
pop_next:
    cmpq %rsi, %rcx
    jge all_popped
    popq %rax
    movb %al, (%rdi, %rcx)
    incq %rcx
    jmp pop_next

all_popped:
    ret
