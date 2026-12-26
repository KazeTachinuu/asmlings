.section .text

# List the exercises, with scripts/list_exercises.sh
load_exercises:
    pushq %rbx
    pushq %r12
    movq $0, exercise_count(%rip)
    leaq run_pipe_out(%rip), %rdi
    call make_pipe
    js .le_done
    movq $SYS_FORK, %rax
    syscall
    testq %rax, %rax
    js .le_done
    jz .le_child
    movq %rax, %r12
    movl run_pipe_out+4(%rip), %edi
    call close_fd

    leaq source_buffer(%rip), %rbx
.le_read:
    movq $SYS_READ, %rax
    movl run_pipe_out(%rip), %edi
    movq %rbx, %rsi
    leaq source_buffer+SOURCE_BUFFER_SIZE-1(%rip), %rdx
    subq %rbx, %rdx
    syscall
    testq %rax, %rax
    jle .le_all_read
    addq %rax, %rbx
    jmp .le_read
.le_all_read:
    movb $0, (%rbx)
    movl run_pipe_out(%rip), %edi
    call close_fd
    movq %r12, %rdi
    call wait_script

    leaq source_buffer(%rip), %rbx
.le_line:
    movq exercise_count(%rip), %rdi
    cmpq $MAX_EXERCISES, %rdi
    jge .le_done
    cmpb $'\n', (%rbx)              # an empty line, if there is no exercise
    je .le_done
    cmpb $0, (%rbx)
    je .le_done
    call get_exercise_ptr
    movb $STATE_NOT_DONE, MAX_PATH(%rax)
    movq %rax, %rdi
    call parse_line
    incq exercise_count(%rip)
    cmpb $'\n', (%rbx)
    jne .le_done
    incq %rbx
    jmp .le_line
.le_done:
    popq %r12
    popq %rbx
    ret

.le_child:
    movq $SYS_DUP2, %rax
    movl run_pipe_out+4(%rip), %edi
    movl $1, %esi
    syscall
    # Outside the asmlings folder, bash would complain about the script
    movl $2, %edi
    call close_fd
    leaq list_script(%rip), %rdi
    xorl %esi, %esi
    jmp exec_script
