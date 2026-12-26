.section .text

# %rdi = text, moves past the digits
# Returns: the number that it starts with, or 0
parse_decimal:
    xorl %eax, %eax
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
