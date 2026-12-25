.section .text

# Print the logo, or only a blank line if it does not fit
print_banner:
    cmp qword ptr [rip + term_width], LOGO_WIDTH
    jl print_newline
    lea rdi, [rip + style_logo]
    lea rsi, [rip + banner]
    jmp print_colored

# Print colored message: rdi = color, rsi = message
# Prints: color + message + reset
print_colored:
    push rbx
    push r12
    mov r12, rsi
    call print_str              # print color
    mov rdi, r12
    call print_str              # print message
    call print_reset
    pop r12
    pop rbx
    ret

print_str:
    push rbx
    mov rbx, rdi
    call str_len
    mov rdx, rax
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, rbx
    syscall
    pop rbx
    ret

print_char:
    push rdi
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    syscall
    pop rdi
    ret

print_newline:
    lea rdi, [rip + msg_newline]
    jmp print_str

print_reset:
    lea rdi, [rip + color_reset]
    jmp print_str

# Print rdi as an unsigned number
print_number:
    call format_number
    mov rdi, rax
    jmp print_str

# Write rdi in base 10 into dec_buf
# Returns: pointer to the first digit in rax
format_number:
    mov rax, rdi
    lea rsi, [rip + dec_buf + 23]
    mov byte ptr [rsi], 0
    mov ecx, 10
.fn_loop:
    xor edx, edx
    div rcx
    add dl, '0'
    dec rsi
    mov [rsi], dl
    test rax, rax
    jnz .fn_loop
    mov rax, rsi
    ret

format_signed:
    test rdi, rdi
    jns format_number
    neg rdi
    call format_number
    dec rax
    mov byte ptr [rax], '-'
    ret

# Write rdi as "0x..." into hex_buf
# Returns: hex_buf in rax
format_hex:
    lea rsi, [rip + hex_buf + 20]
    mov byte ptr [rsi], 0
.fh_loop:
    mov eax, edi
    and eax, 15
    add al, '0'
    cmp al, '9'
    jbe .fh_store
    add al, 'a' - '9' - 1
.fh_store:
    dec rsi
    mov [rsi], al
    shr rdi, 4
    jnz .fh_loop
    mov byte ptr [rsi - 1], 'x'
    mov byte ptr [rsi - 2], '0'
    lea rax, [rsi - 2]
    ret

# Print a text in quotes with \n, \0... made visible, then a newline
# rdi = text, rsi = length
print_quoted:
    mov edx, QUOTED_MAX
    jmp print_quoted_max

# Same, for a text that is only a reminder
print_quoted_short:
    mov edx, QUOTED_SHORT

# Same, cut after rdx bytes
print_quoted_max:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r15, rsi                    # length
    mov rbx, rdi
    lea r12, [rdi + rsi]
    lea r13, [rdi + rdx]     # where to cut
    mov r14d, LABEL_WIDTH + 5       # column, after the label and the quote
    lea rdi, [rip + msg_quote]
    call print_str
.pq_loop:
    cmp rbx, r12
    jae .pq_done
    cmp rbx, r13
    jae .pq_cut
    lea rax, [r14 + 6]              # room for \x00 and the last quote
    cmp rax, [rip + term_width]
    jle .pq_fits
    call print_newline
    lea rdi, [rip + msg_empty]
    mov esi, LABEL_WIDTH + 5
    mov r14d, esi
    call print_padding
.pq_fits:
    movzx edi, byte ptr [rbx]
    inc rbx
    inc r14
    cmp dil, 10
    je .pq_newline
    cmp dil, 32
    jb .pq_binary
    cmp dil, 127
    jae .pq_binary
    call print_char
    jmp .pq_loop
.pq_newline:
    inc r14
    lea rdi, [rip + esc_newline]
    call print_str
    jmp .pq_loop
.pq_binary:
    sub r13, QUOTED_BINARY - 1
    add r14, 3
    push rdi
    lea rdi, [rip + esc_byte]
    call print_str
    pop rdi
    or edi, 0x100                   # force two digits: 0x1NN
    call format_hex
    lea rdi, [rax + 3]
    call print_str
    jmp .pq_loop
.pq_cut:
    # Two long texts can start the same, so also show the length
    lea rdi, [rip + msg_cut]
    call print_str
    mov rdi, r15
    call print_number
    lea rdi, [rip + msg_bytes]
    call print_str
    jmp .pq_return
.pq_done:
    lea rdi, [rip + msg_quote_end]
    call print_str
.pq_return:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

esc_newline: .asciz "\\n"
esc_byte:    .asciz "\\x"
