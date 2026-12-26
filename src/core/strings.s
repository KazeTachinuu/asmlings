.section .text

# %rdi = string, preserved
# Returns: its length
str_len:
    xorl %eax, %eax
.sl_loop:
    cmpb $0, (%rdi, %rax)
    je .sl_done
    incq %rax
    jmp .sl_loop
.sl_done:
    ret

# Add the string %rsi at the end of the string %rdi
str_append:
    call str_len
    addq %rax, %rdi

# Copy the string %rsi to %rdi
str_copy:
    movb (%rsi), %al
    movb %al, (%rdi)
    incq %rsi
    incq %rdi
    testb %al, %al
    jnz str_copy
    ret

# Returns: 1 if the strings %rdi and %rsi are equal, 0 otherwise
str_equals:
    movb (%rdi), %al
    cmpb (%rsi), %al
    jne .se_differ
    incq %rdi
    incq %rsi
    testb %al, %al
    jnz str_equals
    movl $1, %eax
    ret
.se_differ:
    xorl %eax, %eax
    ret

# Returns: 1 if the string %rdi ends with the string %rsi, 0 otherwise
str_ends_with:
    movq %rdi, %rdx
    call str_len
    leaq (%rdi, %rax), %rcx
    movq %rsi, %rdi
    call str_len
    subq %rax, %rcx                 # where the ending should start
    movq %rcx, %rdi
    cmpq %rdx, %rcx
    jae str_equals
    xorl %eax, %eax
    ret

# Find the string %rsi in the string %rdi
# Returns: where it starts, or 0
str_find:
    cmpb $0, (%rdi)
    je .sf_none
    xorl %ecx, %ecx
.sf_compare:
    movb (%rsi, %rcx), %al
    testb %al, %al
    jz .sf_found
    cmpb (%rdi, %rcx), %al
    jne .sf_next
    incq %rcx
    jmp .sf_compare
.sf_next:
    incq %rdi
    jmp str_find
.sf_found:
    movq %rdi, %rax
    ret
.sf_none:
    xorl %eax, %eax
    ret

# Compare %rcx bytes at %rdi and %rsi
# Returns: 0 if they are equal, 1 otherwise
memcmp:
    xorl %eax, %eax
.mc_loop:
    testq %rcx, %rcx
    jz .mc_done
    movb -1(%rdi, %rcx), %dl
    cmpb -1(%rsi, %rcx), %dl
    jne .mc_differ
    decq %rcx
    jmp .mc_loop
.mc_differ:
    movl $1, %eax
.mc_done:
    ret

# %rdi = path
# Returns: the file name in it, after the last "/"
get_filename_ptr:
    movq %rdi, %rax
.gfp_loop:
    movb (%rdi), %dl
    incq %rdi
    cmpb $'/', %dl
    cmove %rdi, %rax
    testb %dl, %dl
    jnz .gfp_loop
    ret
