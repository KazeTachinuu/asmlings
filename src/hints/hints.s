.section .text

# Hint files hold several levels separated by "---" lines, from a small nudge
# to nearly the answer. Only one level is shown at a time.

# Load the hint file of an exercise. rdi = path
# Returns: number of levels, 0 if there is no hint
load_hint:
    lea rsi, [rip + hints_dir]
    call build_numbered_path
    lea rdi, [rip + path_buf]
    lea rsi, [rip + hint_buffer]
    mov edx, HINT_BUFFER_SIZE
    call read_file
    test rax, rax
    jle .lh_none

    # Cut the text at each separator
    mov eax, 1
    lea rdi, [rip + hint_buffer]
.lh_loop:
    mov cl, [rdi]
    test cl, cl
    jz .lh_done
    cmp dword ptr [rdi], 0x2d2d2d0a # "\n---"
    jne .lh_next
    cmp byte ptr [rdi + 4], 10
    jne .lh_next
    mov byte ptr [rdi + 1], 0
    inc eax
    add rdi, 4
.lh_next:
    inc rdi
    jmp .lh_loop
.lh_none:
    xor eax, eax
.lh_done:
    ret

# Print one hint level, clamped to what exists
# rdi = exercise, rsi = level (from 1)
# Returns: 1 if there are more levels after this one
print_hint:
    push rbx
    push r12
    push r13
    mov r12, rsi
    call load_hint
    mov r13d, eax
    test eax, eax
    jnz .ph_header
    call print_newline
    lea rdi, [rip + msg_margin]
    call print_str
    lea rdi, [rip + hint_default]
    call print_str
    call print_newline
    xor eax, eax
    jmp .ph_done

.ph_header:
    cmp r12, r13
    cmova r12, r13
    call print_newline
    lea rdi, [rip + msg_margin]
    call print_str
    lea rdi, [rip + color_yellow]
    call print_str
    lea rdi, [rip + style_bold]
    call print_str
    lea rdi, [rip + msg_hint]
    call print_str
    mov rdi, r12
    call print_number
    lea rdi, [rip + msg_hint_of]
    call print_str
    mov rdi, r13
    call print_number
    call print_reset
    call print_newline
    call print_newline

    # Skip to the level: each one ends with a null, then "--\n"
    lea rdi, [rip + hint_buffer]
    mov rbx, r12
.ph_skip:
    dec rbx
    jz .ph_print
    call str_len
    lea rdi, [rdi + rax + 4]
    jmp .ph_skip
.ph_print:
    xor esi, esi
    call render_text
    xor eax, eax
    cmp r12, r13
    setb al
.ph_done:
    pop r13
    pop r12
    pop rbx
    ret
