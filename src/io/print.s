.section .text

# Print the logo, or only a blank line if it does not fit
print_banner:
    cmpq $LOGO_WIDTH, term_width(%rip)
    jl print_newline
    leaq style_logo(%rip), %rdi
    leaq banner(%rip), %rsi
    jmp print_colored

# Print colored message: %rdi = color, %rsi = message
# Prints: color + message + reset
print_colored:
    pushq %rbx
    pushq %r12
    movq %rsi, %r12
    call print_str              # print color
    movq %r12, %rdi
    call print_str              # print message
    call print_reset
    popq %r12
    popq %rbx
    ret

print_str:
    pushq %rbx
    movq %rdi, %rbx
    call str_len
    movq %rax, %rdx
    movq $SYS_WRITE, %rax
    movq $1, %rdi
    movq %rbx, %rsi
    syscall
    popq %rbx
    ret

print_char:
    pushq %rdi
    movq $SYS_WRITE, %rax
    movq $1, %rdi
    movq %rsp, %rsi
    movq $1, %rdx
    syscall
    popq %rdi
    ret

print_newline:
    leaq msg_newline(%rip), %rdi
    jmp print_str

print_reset:
    leaq color_reset(%rip), %rdi
    jmp print_str

# Print %rdi as an unsigned number
print_number:
    call format_number
    movq %rax, %rdi
    jmp print_str

# Write %rdi in base 10 into dec_buf
# Returns: pointer to the first digit in %rax
format_number:
    movq %rdi, %rax
    leaq dec_buf+23(%rip), %rsi
    movb $0, (%rsi)
    movl $10, %ecx
.fn_loop:
    xorl %edx, %edx
    divq %rcx
    addb $'0', %dl
    decq %rsi
    movb %dl, (%rsi)
    testq %rax, %rax
    jnz .fn_loop
    movq %rsi, %rax
    ret

format_signed:
    testq %rdi, %rdi
    jns format_number
    negq %rdi
    call format_number
    decq %rax
    movb $'-', (%rax)
    ret

# Write %rdi as "0x..." into hex_buf
# Returns: hex_buf in %rax
format_hex:
    leaq hex_buf+20(%rip), %rsi
    movb $0, (%rsi)
.fh_loop:
    movl %edi, %eax
    andl $15, %eax
    addb $'0', %al
    cmpb $'9', %al
    jbe .fh_store
    addb $('a' - '9' - 1), %al
.fh_store:
    decq %rsi
    movb %al, (%rsi)
    shrq $4, %rdi
    jnz .fh_loop
    movb $'x', -1(%rsi)
    movb $'0', -2(%rsi)
    leaq -2(%rsi), %rax
    ret

# Print a text in quotes with \n, \0... made visible, then a newline
# %rdi = text, %rsi = length
print_quoted:
    movl $QUOTED_MAX, %edx
    jmp print_quoted_max

# Same, for a text that is only a reminder
print_quoted_short:
    movl $QUOTED_SHORT, %edx

# Same, cut after %rdx bytes
print_quoted_max:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq %rsi, %r15                 # length
    movq %rdi, %rbx
    leaq (%rdi, %rsi), %r12
    leaq (%rdi, %rdx), %r13  # where to cut
    movl $(LABEL_WIDTH + 5), %r14d  # column, after the label and the quote
    leaq msg_quote(%rip), %rdi
    call print_str
.pq_loop:
    cmpq %r12, %rbx
    jae .pq_done
    cmpq %r13, %rbx
    jae .pq_cut
    leaq 6(%r14), %rax              # room for \x00 and the last quote
    cmpq term_width(%rip), %rax
    jle .pq_fits
    call print_newline
    leaq msg_empty(%rip), %rdi
    movl $(LABEL_WIDTH + 5), %esi
    movl %esi, %r14d
    call print_padding
.pq_fits:
    movzbl (%rbx), %edi
    incq %rbx
    incq %r14
    cmpb $'\n', %dil
    je .pq_newline
    cmpb $32, %dil
    jb .pq_binary
    cmpb $127, %dil
    jae .pq_binary
    call print_char
    jmp .pq_loop
.pq_newline:
    incq %r14
    leaq esc_newline(%rip), %rdi
    call print_str
    jmp .pq_loop
.pq_binary:
    subq $(QUOTED_BINARY - 1), %r13
    addq $3, %r14
    pushq %rdi
    leaq esc_byte(%rip), %rdi
    call print_str
    popq %rdi
    orl $0x100, %edi                # force two digits: 0x1NN
    call format_hex
    leaq 3(%rax), %rdi
    call print_str
    jmp .pq_loop
.pq_cut:
    # Two long texts can start the same, so also show the length
    leaq msg_cut(%rip), %rdi
    call print_str
    movq %r15, %rdi
    call print_number
    leaq msg_bytes(%rip), %rdi
    call print_str
    jmp .pq_return
.pq_done:
    leaq msg_quote_end(%rip), %rdi
    call print_str
.pq_return:
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret

esc_newline: .asciz "\\n"
esc_byte:    .asciz "\\x"
