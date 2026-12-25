# Assembly function called from C
.global sum_array
.text
sum_array:
    movq $0, %rax               # the sum
    movq $0, %rcx               # the index

next_number:
    cmpq %rsi, %rcx             # before the first read too
    jge end_of_array
    addq (%rdi, %rcx, 8), %rax
    incq %rcx
    jmp next_number

end_of_array:
    ret

# Tells the linker that the stack holds data, never code
.section .note.GNU-stack,"",@progbits
