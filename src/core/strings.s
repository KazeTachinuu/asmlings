.section .text

# str_len: Get length of null-terminated string
# %rdi = string pointer
# Returns length in %rax
str_len:
    xorq %rax, %rax
.str_len_loop:
    cmpb $0, (%rdi, %rax)
    je .str_len_done
    incq %rax
    jmp .str_len_loop
.str_len_done:
    ret

# str_copy: Copy string from %rsi to %rdi
# Returns destination in %rax
str_copy:
    pushq %rdi
.str_copy_loop:
    movb (%rsi), %al
    movb %al, (%rdi)
    testb %al, %al
    jz .str_copy_done
    incq %rsi
    incq %rdi
    jmp .str_copy_loop
.str_copy_done:
    popq %rax
    ret

# str_equals: Compare two strings
# %rdi, %rsi = string pointers
# Returns 1 if equal, 0 if not
str_equals:
.str_eq_loop:
    movb (%rdi), %al
    movb (%rsi), %cl
    cmpb %cl, %al
    jne .str_eq_false
    testb %al, %al
    jz .str_eq_true
    incq %rdi
    incq %rsi
    jmp .str_eq_loop
.str_eq_true:
    movl $1, %eax
    ret
.str_eq_false:
    xorl %eax, %eax
    ret

# str_ends_with: Check if %rdi ends with %rsi
# Returns 1 if yes, 0 if no
str_ends_with:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rdi, %r12
    movq %rsi, %r13
    call str_len
    movq %rax, %rbx
    movq %r13, %rdi
    call str_len
    cmpq %rbx, %rax
    jg .str_ends_false
    subq %rax, %rbx
    leaq (%r12, %rbx), %rdi
    movq %r13, %rsi
    call str_equals
    jmp .str_ends_done
.str_ends_false:
    xorl %eax, %eax
.str_ends_done:
    popq %r13
    popq %r12
    popq %rbx
    ret

# str_find: Find substring %rsi in string %rdi
# Returns pointer to match or 0
str_find:
    pushq %r12
    pushq %r13
    movq %rdi, %r12
    movq %rsi, %r13
.str_find_outer:
    cmpb $0, (%r12)
    je .str_find_fail
    movq %r12, %rdi
    movq %r13, %rsi
.str_find_inner:
    movb (%rsi), %al
    testb %al, %al
    jz .str_find_success
    movb (%rdi), %cl
    testb %cl, %cl
    jz .str_find_fail
    cmpb %cl, %al
    jne .str_find_next
    incq %rdi
    incq %rsi
    jmp .str_find_inner
.str_find_next:
    incq %r12
    jmp .str_find_outer
.str_find_success:
    movq %r12, %rax
    popq %r13
    popq %r12
    ret
.str_find_fail:
    xorl %eax, %eax
    popq %r13
    popq %r12
    ret

# memcmp: Compare %rcx bytes at %rdi with %rsi
# Returns: 0 if equal, non-zero if different
memcmp:
    testq %rcx, %rcx
    jz .memcmp_eq
.memcmp_loop:
    movb (%rdi), %al
    cmpb (%rsi), %al
    jne .memcmp_diff
    incq %rdi
    incq %rsi
    decq %rcx
    jnz .memcmp_loop
.memcmp_eq:
    xorl %eax, %eax
    ret
.memcmp_diff:
    movl $1, %eax
    ret

# str_append: Append string %rsi to string %rdi
# Finds end of %rdi and copies %rsi there
# Returns destination in %rax
str_append:
    pushq %rdi
    pushq %rsi
    # Find end of destination
.str_append_find:
    cmpb $0, (%rdi)
    je .str_append_copy
    incq %rdi
    jmp .str_append_find
.str_append_copy:
    movb (%rsi), %al
    movb %al, (%rdi)
    testb %al, %al
    jz .str_append_done
    incq %rsi
    incq %rdi
    jmp .str_append_copy
.str_append_done:
    popq %rsi
    popq %rdi
    movq %rdi, %rax
    ret

# get_filename_ptr: Get pointer to filename part of path (after last /)
# %rdi = path
# Returns pointer in %rax
get_filename_ptr:
    movq %rdi, %rax
    movq %rdi, %rcx
.gfp_loop:
    movb (%rcx), %dl
    testb %dl, %dl
    jz .gfp_done
    cmpb $'/', %dl
    jne .gfp_next
    leaq 1(%rcx), %rax
.gfp_next:
    incq %rcx
    jmp .gfp_loop
.gfp_done:
    ret
