.section .text

# Parse decimal number from string
# %rdi = pointer to string, updated to point past number
# Returns: value in %eax
parse_decimal:
    xorl %eax, %eax                 # accumulator
.pd_loop:
    movzbl (%rdi), %ecx
    subl $'0', %ecx
    cmpl $9, %ecx
    ja .pd_done
    imull $10, %eax, %eax
    addl %ecx, %eax
    incq %rdi
    jmp .pd_loop
.pd_done:
    ret
