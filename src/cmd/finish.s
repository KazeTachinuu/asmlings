.section .text

# The end of the course. On a terminal the whole way plays again: the logo
# lights up while the exercises go by. Any key skips to the end.
print_finish:
    push rbx
    call measure_terminal
    call clear_terminal
    cmp qword ptr [rip + term_width], LOGO_WIDTH
    jl .fi_still
    cmp byte ptr [rip + stdout_is_tty], 0
    je .fi_still
    cmp word ptr [rip + term_winsize], FINISH_ROWS
    jb .fi_still

    lea rdi, [rip + cursor_hide]
    call print_str
    mov byte ptr [rip + finish_skipped], 0
    xor ebx, ebx
.fi_exercise:
    mov rdi, rbx
    call get_exercise_ptr
    mov rdi, rax
    inc rbx
    mov rsi, rbx
    call print_step
    # Slow at first, then faster and faster
    mov rdi, [rip + exercise_count]
    sub rdi, rbx
    imul rdi, rdi
    shr rdi, 5
    add rdi, STEP_MS
    call pause
    cmp rbx, [rip + exercise_count]
    jb .fi_exercise

    # A light runs across the logo
    mov edi, LINE_MS
    call pause
    xor ebx, ebx
.fi_light:
    lea rdi, [rip + cursor_home]
    call print_str
    mov rdi, rbx
    lea rsi, [rip + style_logo]
    call print_logo
    mov edi, LIGHT_MS
    call pause
    inc rbx
    cmp rbx, LOGO_END
    jbe .fi_light
    lea rdi, [rip + cursor_finish]
    call print_str
    jmp .fi_text

.fi_still:
    call print_banner
    lea rdi, [rip + msg_margin]
    call print_str
    call print_progress
    call print_newline
.fi_text:
    lea rdi, [rip + symbol_check]
    lea rsi, [rip + msg_complete]
    lea rdx, [rip + color_green]
    call print_headline
    lea rbx, [rip + msg_complete_next]
.fi_line:
    cmp byte ptr [rip + stdout_is_tty], 0
    je .fi_print
    mov edi, LINE_MS
    call pause
.fi_print:
    mov rdi, rbx
    call str_len                    # before render_text, which cuts the text
    push rbx
    lea rbx, [rbx + rax + 1]
    pop rdi
    mov esi, LABEL_WIDTH
    call render_text
    cmp byte ptr [rbx], 0
    jne .fi_line
    call print_newline
    pop rbx
    jmp show_cursor

# One step of the way: the logo, the bar and the title of an exercise
# rdi = exercise, rsi = how many are done, this one included
print_step:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
    lea rdi, [rip + cursor_home]
    call print_str
    imul rax, r12, LOGO_END
    xor edx, edx
    div qword ptr [rip + exercise_count]
    mov rdi, rax
    lea rsi, [rip + style_dim]
    call print_logo
    lea rdi, [rip + msg_margin]
    call print_str
    mov rdi, r12
    call print_bar
    call print_newline
    lea rdi, [rip + clear_line]
    call print_str
    mov rdi, rbx
    call load_title
    test rax, rax
    jz .ps_done
    mov rbx, rax
    lea rdi, [rip + msg_margin]
    call print_str
    lea rdi, [rip + color_green]
    lea rsi, [rip + symbol_check]
    call print_colored
    mov rdi, rbx
    call print_str
.ps_done:
    pop r12
    pop rbx
    ret

# Print the logo with a slanted light on it: lit before, rsi = style after
# rdi = column of the light on the first line, one less on each line below
print_logo:
    push rbx
    push r12
    push r13
    push r14
    mov r12, rdi
    mov r13, rsi
    lea rbx, [rip + banner]
.pl_line:
    xor r14d, r14d                  # length of the line
.pl_length:
    cmp byte ptr [rbx + r14], 10
    je .pl_parts
    inc r14
    jmp .pl_length
.pl_parts:
    lea rdi, [rip + style_logo]
    xor esi, esi
    mov rdx, r12
    call print_part
    lea rdi, [rip + style_bold]
    mov rsi, r12
    lea rdx, [r12 + LIGHT_WIDTH]
    call print_part
    mov rdi, r13
    lea rsi, [r12 + LIGHT_WIDTH]
    mov rdx, r14
    call print_part
    call print_newline
    dec r12
    lea rbx, [rbx + r14 + 1]
    cmp byte ptr [rbx], 0
    jne .pl_line
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

# Print columns rsi to rdx of a line of the logo, as far as they exist
# rdi = style, rbx = line, r14 = its length
print_part:
    xor eax, eax
    test rsi, rsi
    cmovs rsi, rax
    cmp rdx, r14
    cmovg rdx, r14
    sub rdx, rsi
    jle .ppa_done
    push rsi
    push rdx
    call print_str
    pop rdx
    pop rsi
    add rsi, rbx
    mov rax, SYS_WRITE
    mov edi, 1
    syscall
    jmp print_reset
.ppa_done:
    ret

# Wait, unless a key was pressed. edi = time in ms
pause:
    cmp byte ptr [rip + finish_skipped], 0
    jne .pa_done
    mov edx, edi
    mov rax, SYS_POLL
    lea rdi, [rip + watch_fds + 8]
    mov esi, 1
    syscall
    test rax, rax
    jle .pa_done
    mov byte ptr [rip + finish_skipped], 1
    # Take the whole key: an arrow sends several bytes
    xor eax, eax                    # SYS_READ
    xor edi, edi
    lea rsi, [rip + discard_buffer]
    mov edx, 64
    syscall
.pa_done:
    ret
