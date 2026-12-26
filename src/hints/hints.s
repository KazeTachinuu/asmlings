.section .text

# Hint files hold several levels separated by "---" lines, from a small nudge
# to nearly the answer. Only one level is shown at a time.

# Load the hint file of an exercise. %rdi = path
# Returns: number of levels, 0 if there is no hint
load_hint:
    leaq hints_dir(%rip), %rsi
    call build_numbered_path
    leaq path_buf(%rip), %rdi
    leaq hint_buffer(%rip), %rsi
    movl $HINT_BUFFER_SIZE, %edx
    call read_file
    testq %rax, %rax
    jle .lh_none

    # Cut the text at each separator
    movl $1, %eax
    leaq hint_buffer(%rip), %rdi
.lh_loop:
    movb (%rdi), %cl
    testb %cl, %cl
    jz .lh_done
    cmpl $0x2d2d2d0a, (%rdi)        # "\n---"
    jne .lh_next
    cmpb $'\n', 4(%rdi)
    jne .lh_next
    movb $0, 1(%rdi)
    incl %eax
    addq $4, %rdi
.lh_next:
    incq %rdi
    jmp .lh_loop
.lh_none:
    xorl %eax, %eax
.lh_done:
    ret

# Print one hint level, clamped to what exists
# %rdi = exercise, %rsi = level (from 1)
# Returns: 1 if there are more levels after this one
print_hint:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rsi, %r12
    call load_hint
    movl %eax, %r13d
    testl %eax, %eax
    jnz .ph_header
    call print_newline
    leaq msg_margin(%rip), %rdi
    call print_str
    leaq hint_default(%rip), %rdi
    call print_str
    call print_newline
    xorl %eax, %eax
    jmp .ph_done

.ph_header:
    cmpq %r13, %r12
    cmova %r13, %r12
    call print_newline
    leaq msg_margin(%rip), %rdi
    call print_str
    leaq color_yellow(%rip), %rdi
    call print_str
    leaq style_bold(%rip), %rdi
    call print_str
    leaq msg_hint(%rip), %rdi
    call print_str
    movq %r12, %rdi
    call print_number
    leaq msg_hint_of(%rip), %rdi
    call print_str
    movq %r13, %rdi
    call print_number
    call print_reset
    call print_newline
    call print_newline

    # Skip to the level: each one ends with a null, then "--\n"
    leaq hint_buffer(%rip), %rdi
    movq %r12, %rbx
.ph_skip:
    decq %rbx
    jz .ph_print
    call str_len
    leaq 4(%rdi, %rax), %rdi
    jmp .ph_skip
.ph_print:
    xorl %esi, %esi
    call render_text
    xorl %eax, %eax
    cmpq %r13, %r12
    setb %al
.ph_done:
    popq %r13
    popq %r12
    popq %rbx
    ret
