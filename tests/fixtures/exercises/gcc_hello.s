.global main
.section .rodata
msg: .asciz "Hello"
.section .text
main:
    pushq %rbp
    movq %rsp, %rbp
    leaq msg(%rip), %rdi
    call puts@PLT
    xorl %eax, %eax
    popq %rbp
    ret
