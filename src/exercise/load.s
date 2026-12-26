.section .text

# Load exercises using scripts/list_exercises.sh
load_exercises:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    subq $16, %rsp                  # pipe fds at (%rsp)

    movq $0, exercise_count(%rip)

    # Create pipe
    movq $SYS_PIPE, %rax
    leaq (%rsp), %rdi
    syscall
    testq %rax, %rax
    js .load_done

    # Fork
    movq $SYS_FORK, %rax
    syscall
    testq %rax, %rax
    js .load_done
    jnz .load_parent

    # Child: redirect stdout to pipe, exec script
    movq $SYS_CLOSE, %rax
    movl (%rsp), %edi               # close read end
    syscall

    movq $SYS_DUP2, %rax
    movl 4(%rsp), %edi              # write end -> stdout
    movq $1, %rsi
    syscall

    movq $SYS_CLOSE, %rax
    movl 4(%rsp), %edi
    syscall

    # Outside the asmlings folder, bash would complain about the script
    movq $SYS_CLOSE, %rax
    movl $2, %edi
    syscall
    subq $32, %rsp
    leaq cmd_env(%rip), %rax
    movq %rax, (%rsp)
    leaq cmd_bash(%rip), %rax
    movq %rax, 8(%rsp)
    leaq list_script(%rip), %rax
    movq %rax, 16(%rsp)
    movq $0, 24(%rsp)
    leaq cmd_env(%rip), %rdi
    movq %rsp, %rsi
    movq saved_envp(%rip), %rdx
    movq $SYS_EXECVE, %rax
    syscall
    movq $SYS_EXIT, %rax
    movq $1, %rdi
    syscall

.load_parent:
    movq %rax, %r14                 # child pid
    movq $SYS_CLOSE, %rax
    movl 4(%rsp), %edi              # close write end
    syscall

    movl (%rsp), %r12d              # read fd

.load_read_loop:
    movq exercise_count(%rip), %rax
    cmpq $MAX_EXERCISES, %rax
    jge .load_wait

    movq %rax, %rdi
    call get_exercise_ptr
    movq %rax, %r13                 # current exercise slot

    # Read one line
    xorq %rbx, %rbx
.load_read_char:
    movq $SYS_READ, %rax
    movl %r12d, %edi
    leaq (%r13, %rbx), %rsi
    movq $1, %rdx
    syscall
    testq %rax, %rax
    jle .load_line_done

    movzbl (%r13, %rbx), %eax
    cmpb $'\n', %al
    je .load_line_complete
    incq %rbx
    cmpq $(MAX_PATH - 1), %rbx
    jl .load_read_char

.load_line_complete:
    movb $0, (%r13, %rbx)           # null terminate
    testq %rbx, %rbx
    jz .load_read_loop              # skip empty lines
    movb $STATE_NOT_DONE, MAX_PATH(%r13)
    incq exercise_count(%rip)
    jmp .load_read_loop

.load_line_done:
    # Check if we have partial line
    testq %rbx, %rbx
    jz .load_wait
    movb $0, (%r13, %rbx)
    movb $STATE_NOT_DONE, MAX_PATH(%r13)
    incq exercise_count(%rip)

.load_wait:
    movq $SYS_CLOSE, %rax
    movl %r12d, %edi
    syscall

    movq $SYS_WAIT4, %rax
    movq %r14, %rdi
    xorq %rsi, %rsi
    xorq %rdx, %rdx
    xorq %r10, %r10
    syscall

.load_done:
    addq $16, %rsp
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret
