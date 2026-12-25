.section .text

# Get student prediction from exercise file
# Parses "Prediction: N" or "Answer: N" from source_buffer
# Returns: value in rax, or -1 if there is no number yet
get_student_prediction:
    push rbx

    lea rdi, [rip + source_buffer]
    lea rsi, [rip + marker_prediction]
    call str_find
    lea rdi, [rax + 11]             # skip "Prediction:"
    test rax, rax
    jnz .gsp_skip_ws

    lea rdi, [rip + source_buffer]
    lea rsi, [rip + marker_answer]
    call str_find
    lea rdi, [rax + 7]              # skip "Answer:"
    test rax, rax
    jz .gsp_none

.gsp_skip_ws:
    movzx ecx, byte ptr [rdi]
    cmp cl, ' '
    je .gsp_next_ws
    cmp cl, '\t'
    jne .gsp_parse_num
.gsp_next_ws:
    inc rdi
    jmp .gsp_skip_ws

.gsp_parse_num:
    mov rbx, rdi
    call parse_decimal
    cmp rdi, rbx
    je .gsp_none                    # no digit
    cmp byte ptr [rdi], '0'         # "2A" or "0x2A" is not decimal
    jb .gsp_done
.gsp_none:
    mov rax, -1
.gsp_done:
    pop rbx
    ret
