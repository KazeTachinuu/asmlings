.section .text

# Get student prediction from exercise file
# Parses "Prediction: N" or "Answer: N" from source_buffer
# Returns: value in %rax, or -1 if there is no number yet
get_student_prediction:
    pushq %rbx

    leaq source_buffer(%rip), %rdi
    leaq marker_prediction(%rip), %rsi
    call str_find
    leaq 11(%rax), %rdi             # skip "Prediction:"
    testq %rax, %rax
    jnz .gsp_skip_ws

    leaq source_buffer(%rip), %rdi
    leaq marker_answer(%rip), %rsi
    call str_find
    leaq 7(%rax), %rdi              # skip "Answer:"
    testq %rax, %rax
    jz .gsp_none

.gsp_skip_ws:
    movzbl (%rdi), %ecx
    cmpb $' ', %cl
    je .gsp_next_ws
    cmpb $'\t', %cl
    jne .gsp_parse_num
.gsp_next_ws:
    incq %rdi
    jmp .gsp_skip_ws

.gsp_parse_num:
    movq %rdi, %rbx
    call parse_decimal
    cmpq %rbx, %rdi
    je .gsp_none                    # no digit
    cmpb $'0', (%rdi)               # "2A" or "0x2A" is not decimal
    jb .gsp_done
.gsp_none:
    movq $-1, %rax
.gsp_done:
    popq %rbx
    ret
