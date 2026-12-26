.section .text

# asmlings: show an exercise, and check it at each save
# Returns: exit status
# %rbx = current exercise
# %r12 = hint level shown, 0 for the result, -1 for the list
cmd_watch:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14                      # 1 if this check was asked for

    call load_exercises
    leaq msg_no_exercises(%rip), %rsi
    cmpq $0, exercise_count(%rip)
    je .watch_error

    # Watch before the first check, so that no save is missed
    leaq msg_error(%rip), %rsi
    movq $SYS_INOTIFY_INIT, %rax
    syscall
    testq %rax, %rax
    js .watch_error
    movl %eax, watch_fds(%rip)
    movl $POLLIN, watch_fds+4(%rip)
    movl %eax, %edi
    movq $SYS_INOTIFY_ADD_WATCH, %rax
    leaq exercises_dir(%rip), %rsi
    movl $IN_WATCH_MASK, %edx
    syscall
    leaq msg_error(%rip), %rsi
    testq %rax, %rax
    js .watch_error

    call term_enter_raw
    decl %eax                       # 1 -> fd 0, 0 -> fd -1 (ignored)
    movl %eax, watch_fds+8(%rip)
    movl $POLLIN, watch_fds+12(%rip)
    call open_resize_fd
    movl %eax, watch_fds+16(%rip)
    movl $POLLIN, watch_fds+20(%rip)

    call print_newline
    call check_all
    movb stdout_is_tty(%rip), %al
    movb %al, show_status_on(%rip)
    xorl %r14d, %r14d
    xorl %edi, %edi

.watch_go_unsolved:                 # %rdi = index to search from
    call next_unsolved
    testq %rax, %rax
    jz .watch_complete
.watch_go:
    movq %rax, %rbx
.watch_check:
    xorl %r12d, %r12d
    call print_watch_header
    leaq cursor_save(%rip), %rdi
    cmpb $0, show_status_on(%rip)
    je .watch_run
    call print_str
.watch_run:
    movq %rbx, %rdi
    movl %r14d, %esi
    call check_visibly
    testl %r14d, %r14d
    setz is_first_look(%rip)
    xorl %r14d, %r14d
    movl %eax, %edi
    movq %rbx, %rsi
    call print_result
    call remove_exe
    leaq key_list(%rip), %r13
    leaq key_list_passed(%rip), %rax
    cmpb $STATE_PASSED, MAX_PATH(%rbx)
    cmove %rax, %r13
.watch_footer:                      # %r13 = keys to show
    cmpl $0, watch_fds+8(%rip)
    jl .watch_wait
    movq %r13, %rdi
    call print_footer

.watch_wait:
    call watch_poll
    testq %rax, %rax
    jle .watch_wait
    cmpw $0, watch_fds+22(%rip)
    je .watch_event

    xorl %eax, %eax                 # SYS_READ
    movl watch_fds+16(%rip), %edi
    leaq signal_info(%rip), %rsi
    movl $128, %edx
    syscall
    call measure_terminal
    testl %eax, %eax
    jz .watch_wait
    # The window has a new width: draw again
    testl %r12d, %r12d
    jz .watch_check
    js .watch_list
    leaq key_list_more(%rip), %rax
    cmpq %rax, %r13
    jne .watch_hint
    decq %r12
    jmp .watch_hint

.watch_event:
    cmpw $0, watch_fds+14(%rip)
    jne .watch_key

    call read_saved_exercise
    movl $1, %r14d
    testq %rax, %rax
    jnz .watch_go
    xorl %r14d, %r14d
    jmp .watch_wait

.watch_key:
    call read_key
    testl %r12d, %r12d
    js .watch_check                 # any key leaves the list
    cmpb $'q', %al
    je .watch_quit
    cmpl $KEY_CTRL_C, %eax
    je .watch_quit
    cmpl $KEY_CTRL_D, %eax
    je .watch_quit
    cmpq $-1, %rax
    je .watch_quit
    cmpl $KEY_CTRL_Z, %eax
    je .watch_suspend
    cmpb $'h', %al
    je .watch_hint
    cmpb $'n', %al
    je .watch_next
    cmpb $'p', %al
    je .watch_previous
    cmpb $'l', %al
    je .watch_list
    cmpb $'\r', %al
    je .watch_again
    cmpb $'\n', %al
    je .watch_again
    jmp .watch_wait

.watch_again:
    movl $1, %r14d
    jmp .watch_check

.watch_hint:
    incq %r12
    call print_watch_header
    movq %rbx, %rdi
    movq %r12, %rsi
    call print_hint
    leaq key_list_more(%rip), %r13
    testl %eax, %eax
    jnz .watch_footer
    decq %r12                       # stay on the last level
    leaq key_list(%rip), %r13
    jmp .watch_footer

.watch_next:
    movq %rbx, %rdi
    call get_exercise_index
    leaq 1(%rax), %rdi
    jmp .watch_go_unsolved

.watch_previous:
    leaq exercises(%rip), %rax
    cmpq %rax, %rbx
    je .watch_check
    leaq -EXERCISE_SIZE(%rbx), %rax
    jmp .watch_go

.watch_list:
    call measure_terminal
    call clear_terminal
    call print_list
    leaq key_list_back(%rip), %rdi
    call print_footer
    movl $-1, %r12d
    jmp .watch_wait

.watch_suspend:
    call term_restore
    movq $SYS_GETPID, %rax
    syscall
    movq %rax, %rdi
    movl $SIGTSTP, %esi
    movq $SYS_KILL, %rax
    syscall
    call term_enter_raw             # back from "fg"
    jmp .watch_check

.watch_complete:
    call print_finish
.watch_quit:
    call term_restore
    xorl %eax, %eax
    jmp .watch_exit

.watch_error:
    movq %rsi, %rdi
    call print_problem
    movl $1, %eax
.watch_exit:
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret

# Check an exercise, and show that it is happening
# %rdi = exercise, %esi = 1 to leave the time to see it
# Returns: state
check_visibly:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    movq %rdi, %rbx
    movl %esi, %r14d
    call now_ms
    movq %rax, %r12
    movq %rbx, %rdi
    call check_exercise
    movl %eax, %r13d
    cmpb $0, show_status_on(%rip)
    je .cv_done
    call now_ms
    subq %r12, %rax
    movq %rax, %r12                 # how long it took
    testl %r14d, %r14d
    jz .cv_show
    movl $CHECK_MS, %edx
    subl %eax, %edx
    jle .cv_show
    movq $SYS_POLL, %rax            # no files: just wait
    xorl %edi, %edi
    xorl %esi, %esi
    syscall
.cv_show:
    leaq clear_status(%rip), %rdi
    call print_str
    movq %r12, %rdi
    call print_check_time
    cmpl $STATE_PASSED, %r13d
    jne .cv_done
    call refresh_progress
.cv_done:
    movl %r13d, %eax
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret

# Clear the screen, then print the progress and the current exercise (%rbx)
print_watch_header:
    call measure_terminal
    call clear_terminal
    call print_newline
    call print_title_line
    call print_next_project
    pushq %rax
    call print_newline
    movq %rbx, %rdi
    call print_exercise_header
    popq %rax
    addq %rax, path_row(%rip)
    ret

# "3 to go before the project Shout". %rbx = current exercise
# Returns: how many lines were printed, 0 if this is a project or none is left
print_next_project:
    pushq %r12
    pushq %r13
    movq %rbx, %rdi
    call get_exercise_index
    movq %rax, %r12
    xorl %r13d, %r13d               # how far it is
.pnp_loop:
    leaq (%r12, %r13), %rdi
    cmpq exercise_count(%rip), %rdi
    jge .pnp_none
    call get_exercise_ptr
    movq %rax, %rdi
    call is_project                 # leaves its title in %rdx
    testl %eax, %eax
    jnz .pnp_found
    incq %r13
    jmp .pnp_loop
.pnp_found:
    testq %r13, %r13
    jz .pnp_none
    movq %rdx, %r12
    leaq msg_margin(%rip), %rdi
    call print_str
    leaq style_dim(%rip), %rdi
    call print_str
    movq %r13, %rdi
    call print_number
    leaq msg_to_go(%rip), %rdi
    call print_str
    leaq 9(%r12), %rdi              # after "Project, "
    call print_str
    call print_reset
    call print_newline
    movl $1, %eax
    jmp .pnp_done
.pnp_none:
    xorl %eax, %eax
.pnp_done:
    popq %r13
    popq %r12
    ret

# Print the keys under a rule. %rdi = list of strings: key, word, ..., ""
print_footer:
    pushq %rbx
    pushq %r12
    pushq %r13
    movq %rdi, %rbx
    call print_newline
    call print_rule
    leaq msg_margin(%rip), %rdi
    call print_str
    movl $2, %r12d                  # column
.pf_key:
    cmpb $0, (%rbx)
    je .pf_done
    # Start a new line if the key and its word do not fit
    movq %rbx, %rdi
    call str_len
    movq %rax, %r13
    leaq 1(%rbx, %rax), %rdi
    call str_len
    leaq 1(%r13, %rax), %r13
    cmpl $2, %r12d
    je .pf_print                    # the first of its line
    leaq 3(%r12, %r13), %rax
    cmpq term_width(%rip), %rax
    jg .pf_newline
    leaq msg_gap(%rip), %rdi
    call print_str
    addl $3, %r12d
    jmp .pf_print
.pf_newline:
    call print_newline
    leaq msg_margin(%rip), %rdi
    call print_str
    movl $2, %r12d
.pf_print:
    addq %r13, %r12
    leaq style_bold(%rip), %rdi
    movq %rbx, %rsi
    call print_colored
    movl $' ', %edi
    call print_char
    movq %rbx, %rdi
    call str_len
    leaq 1(%rbx, %rax), %rbx
    leaq style_dim(%rip), %rdi
    movq %rbx, %rsi
    call print_colored
    movq %rbx, %rdi
    call str_len
    leaq 1(%rbx, %rax), %rbx
    jmp .pf_key
.pf_done:
    popq %r13
    popq %r12
    popq %rbx
    jmp print_newline

# The header was printed before the check: count the exercise that just passed
refresh_progress:
    cmpb $0, stdout_is_tty(%rip)
    je .rp_done
    leaq cursor_save_home(%rip), %rdi
    call print_str
    call print_newline
    call print_title_line
    leaq cursor_restore(%rip), %rdi
    call print_str
.rp_done:
    ret

# Wait for a save, a key or a resize
watch_poll:
    movl $-1, %edx                  # no timeout
    movq $SYS_POLL, %rax
    leaq watch_fds(%rip), %rdi
    movl $3, %esi
    syscall
    ret

# Read the pending inotify events, and wait for the editor to be done
# Returns: the exercise saved last, or 0 if none was
read_saved_exercise:
    pushq %rbx
    pushq %r12
    pushq %r13
    xorl %r13d, %r13d
.rse_read:
    xorl %eax, %eax                 # SYS_READ
    movl watch_fds(%rip), %edi
    leaq inotify_buffer(%rip), %rsi
    movl $INOTIFY_BUF_SIZE, %edx
    syscall
    testq %rax, %rax
    jle .rse_done
    leaq inotify_buffer(%rip), %rbx
    leaq (%rbx, %rax), %r12
.rse_event:
    # struct inotify_event: wd, mask, cookie, len (4 bytes each), name[len]
    cmpl $0, 12(%rbx)
    je .rse_next
    leaq 16(%rbx), %rdi
    leaq ext_s(%rip), %rsi
    call str_ends_with
    testl %eax, %eax
    jz .rse_next                    # editor temporary files
    leaq 16(%rbx), %rdi
    call find_exercise_by_name
    testq %rax, %rax
    cmovnz %rax, %r13
.rse_next:
    movl 12(%rbx), %eax
    leaq 16(%rbx, %rax), %rbx
    cmpq %r12, %rbx
    jb .rse_event

    movq $SYS_POLL, %rax
    leaq watch_fds(%rip), %rdi
    movl $1, %esi                   # inotify only
    movl $DEBOUNCE_MS, %edx
    syscall
    testq %rax, %rax
    jg .rse_read
.rse_done:
    movq %r13, %rax
    popq %r13
    popq %r12
    popq %rbx
    ret
