.section .text

# Watch mode - main learning loop
# Returns: exit status
# rbx = current exercise
# r12 = hint level shown, 0 for the result, -1 for the list
cmd_watch:
    push rbx
    push r12
    push r13
    push r14                        # 1 if this check was asked for

    call load_exercises
    lea rsi, [rip + msg_no_exercises]
    cmp qword ptr [rip + exercise_count], 0
    je .watch_error

    # Watch before the first check, so that no save is missed
    lea rsi, [rip + msg_error]
    mov rax, SYS_INOTIFY_INIT
    syscall
    test rax, rax
    js .watch_error
    mov [rip + watch_fds], eax
    mov dword ptr [rip + watch_fds + 4], POLLIN
    mov edi, eax
    mov rax, SYS_INOTIFY_ADD_WATCH
    lea rsi, [rip + exercises_dir]
    mov edx, IN_WATCH_MASK
    syscall
    lea rsi, [rip + msg_error]
    test rax, rax
    js .watch_error

    call term_enter_raw
    dec eax                         # 1 -> fd 0, 0 -> fd -1 (ignored)
    mov [rip + watch_fds + 8], eax
    mov dword ptr [rip + watch_fds + 12], POLLIN
    call open_resize_fd
    mov [rip + watch_fds + 16], eax
    mov dword ptr [rip + watch_fds + 20], POLLIN

    call print_newline
    call check_all
    mov al, [rip + stdout_is_tty]
    mov [rip + show_status_on], al
    xor r14d, r14d
    xor edi, edi

.watch_go_unsolved:                 # rdi = index to search from
    call next_unsolved
    test rax, rax
    jz .watch_complete
.watch_go:
    mov rbx, rax
.watch_check:
    xor r12d, r12d
    call print_watch_header
    lea rdi, [rip + cursor_save]
    cmp byte ptr [rip + show_status_on], 0
    je .watch_run
    call print_str
.watch_run:
    mov rdi, rbx
    mov esi, r14d
    call check_visibly
    test r14d, r14d
    setz [rip + is_first_look]
    xor r14d, r14d
    mov edi, eax
    mov rsi, rbx
    call print_result
    call remove_exe
    lea r13, [rip + key_list]
    lea rax, [rip + key_list_passed]
    cmp byte ptr [rbx + MAX_PATH], STATE_PASSED
    cmove r13, rax
.watch_footer:                      # r13 = keys to show
    cmp dword ptr [rip + watch_fds + 8], 0
    jl .watch_wait
    mov rdi, r13
    call print_footer

.watch_wait:
    call watch_poll
    test rax, rax
    jle .watch_wait
    cmp word ptr [rip + watch_fds + 22], 0
    je .watch_event

    xor eax, eax                    # SYS_READ
    mov edi, [rip + watch_fds + 16]
    lea rsi, [rip + signal_info]
    mov edx, 128
    syscall
    call measure_terminal
    test eax, eax
    jz .watch_wait
    # The window has a new width: draw again
    test r12d, r12d
    jz .watch_check
    js .watch_list
    lea rax, [rip + key_list_more]
    cmp r13, rax
    jne .watch_hint
    dec r12
    jmp .watch_hint

.watch_event:
    cmp word ptr [rip + watch_fds + 14], 0
    jne .watch_key

    call read_saved_exercise
    mov r14d, 1
    test rax, rax
    jnz .watch_go
    xor r14d, r14d
    jmp .watch_wait

.watch_key:
    call read_key
    test r12d, r12d
    js .watch_check                 # any key leaves the list
    cmp al, 'q'
    je .watch_quit
    cmp eax, KEY_CTRL_C
    je .watch_quit
    cmp eax, KEY_CTRL_D
    je .watch_quit
    cmp rax, -1
    je .watch_quit
    cmp eax, KEY_CTRL_Z
    je .watch_suspend
    cmp al, 'h'
    je .watch_hint
    cmp al, 'n'
    je .watch_next
    cmp al, 'p'
    je .watch_previous
    cmp al, 'l'
    je .watch_list
    cmp al, 13
    je .watch_again
    cmp al, 10
    je .watch_again
    jmp .watch_wait

.watch_again:
    mov r14d, 1
    jmp .watch_check

.watch_hint:
    inc r12
    call print_watch_header
    mov rdi, rbx
    mov rsi, r12
    call print_hint
    lea r13, [rip + key_list_more]
    test eax, eax
    jnz .watch_footer
    dec r12                         # stay on the last level
    lea r13, [rip + key_list]
    jmp .watch_footer

.watch_next:
    mov rdi, rbx
    call get_exercise_index
    lea rdi, [rax + 1]
    jmp .watch_go_unsolved

.watch_previous:
    lea rax, [rip + exercises]
    cmp rbx, rax
    je .watch_check
    lea rax, [rbx - EXERCISE_SIZE]
    jmp .watch_go

.watch_list:
    call measure_terminal
    call clear_terminal
    call print_list
    lea rdi, [rip + key_list_back]
    call print_footer
    mov r12d, -1
    jmp .watch_wait

.watch_suspend:
    call term_restore
    mov rax, SYS_GETPID
    syscall
    mov rdi, rax
    mov esi, SIGTSTP
    mov rax, SYS_KILL
    syscall
    call term_enter_raw             # back from "fg"
    jmp .watch_check

.watch_complete:
    call print_finish
.watch_quit:
    call term_restore
    xor eax, eax
    jmp .watch_exit

.watch_error:
    mov rdi, rsi
    call print_problem
    mov eax, 1
.watch_exit:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

# Check an exercise, and show that it is happening
# rdi = exercise, esi = 1 to leave the time to see it
# Returns: state
check_visibly:
    push rbx
    push r12
    push r13
    push r14
    mov rbx, rdi
    mov r14d, esi
    call now_ms
    mov r12, rax
    mov rdi, rbx
    call check_exercise
    mov r13d, eax
    cmp byte ptr [rip + show_status_on], 0
    je .cv_done
    call now_ms
    sub rax, r12
    mov r12, rax                    # how long it took
    test r14d, r14d
    jz .cv_show
    mov edx, CHECK_MS
    sub edx, eax
    jle .cv_show
    mov rax, SYS_POLL               # no files: just wait
    xor edi, edi
    xor esi, esi
    syscall
.cv_show:
    lea rdi, [rip + clear_status]
    call print_str
    mov rdi, r12
    call print_check_time
    cmp r13d, STATE_PASSED
    jne .cv_done
    call refresh_progress
.cv_done:
    mov eax, r13d
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

# Clear the screen, then print the progress and the current exercise (rbx)
print_watch_header:
    call measure_terminal
    call clear_terminal
    call print_newline
    call print_title_line
    call print_next_project
    push rax
    call print_newline
    mov rdi, rbx
    call print_exercise_header
    pop rax
    add [rip + path_row], rax
    ret

# "3 to go before the project Shout". rbx = current exercise
# Returns: how many lines were printed, 0 if this is a project or none is left
print_next_project:
    push r12
    push r13
    mov rdi, rbx
    call get_exercise_index
    mov r12, rax
    xor r13d, r13d                  # how far it is
.pnp_loop:
    lea rdi, [r12 + r13]
    cmp rdi, [rip + exercise_count]
    jge .pnp_none
    call get_exercise_ptr
    mov rdi, rax
    call is_project                 # leaves its title in rdx
    test eax, eax
    jnz .pnp_found
    inc r13
    jmp .pnp_loop
.pnp_found:
    test r13, r13
    jz .pnp_none
    mov r12, rdx
    lea rdi, [rip + msg_margin]
    call print_str
    lea rdi, [rip + style_dim]
    call print_str
    mov rdi, r13
    call print_number
    lea rdi, [rip + msg_to_go]
    call print_str
    lea rdi, [r12 + 9]              # after "Project, "
    call print_str
    call print_reset
    call print_newline
    mov eax, 1
    jmp .pnp_done
.pnp_none:
    xor eax, eax
.pnp_done:
    pop r13
    pop r12
    ret

# Print the keys under a rule. rdi = list of strings: key, word, ..., ""
print_footer:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    call print_newline
    call print_rule
    lea rdi, [rip + msg_margin]
    call print_str
    mov r12d, 2                     # column
.pf_key:
    cmp byte ptr [rbx], 0
    je .pf_done
    # Start a new line if the key and its word do not fit
    mov rdi, rbx
    call str_len
    mov r13, rax
    lea rdi, [rbx + rax + 1]
    call str_len
    lea r13, [r13 + rax + 1]
    cmp r12d, 2
    je .pf_print                    # the first of its line
    lea rax, [r12 + r13 + 3]
    cmp rax, [rip + term_width]
    jg .pf_newline
    lea rdi, [rip + msg_gap]
    call print_str
    add r12d, 3
    jmp .pf_print
.pf_newline:
    call print_newline
    lea rdi, [rip + msg_margin]
    call print_str
    mov r12d, 2
.pf_print:
    add r12, r13
    lea rdi, [rip + style_bold]
    mov rsi, rbx
    call print_colored
    mov edi, ' '
    call print_char
    mov rdi, rbx
    call str_len
    lea rbx, [rbx + rax + 1]
    lea rdi, [rip + style_dim]
    mov rsi, rbx
    call print_colored
    mov rdi, rbx
    call str_len
    lea rbx, [rbx + rax + 1]
    jmp .pf_key
.pf_done:
    pop r13
    pop r12
    pop rbx
    jmp print_newline

# The header was printed before the check: count the exercise that just passed
refresh_progress:
    cmp byte ptr [rip + stdout_is_tty], 0
    je .rp_done
    lea rdi, [rip + cursor_save_home]
    call print_str
    call print_newline
    call print_title_line
    lea rdi, [rip + cursor_restore]
    call print_str
.rp_done:
    ret

# Wait for a save, a key or a resize
watch_poll:
    mov edx, -1                     # no timeout
    mov rax, SYS_POLL
    lea rdi, [rip + watch_fds]
    mov esi, 3
    syscall
    ret

# Read the pending inotify events, and wait for the editor to be done
# Returns: the exercise saved last, or 0 if none was
read_saved_exercise:
    push rbx
    push r12
    push r13
    xor r13d, r13d
.rse_read:
    xor eax, eax                    # SYS_READ
    mov edi, [rip + watch_fds]
    lea rsi, [rip + inotify_buffer]
    mov edx, INOTIFY_BUF_SIZE
    syscall
    test rax, rax
    jle .rse_done
    lea rbx, [rip + inotify_buffer]
    lea r12, [rbx + rax]
.rse_event:
    # struct inotify_event: wd, mask, cookie, len (4 bytes each), name[len]
    cmp dword ptr [rbx + 12], 0
    je .rse_next
    lea rdi, [rbx + 16]
    lea rsi, [rip + ext_s]
    call str_ends_with
    test eax, eax
    jz .rse_next                    # editor temporary files
    lea rdi, [rbx + 16]
    call find_exercise_by_name
    test rax, rax
    cmovnz r13, rax
.rse_next:
    mov eax, [rbx + 12]
    lea rbx, [rbx + rax + 16]
    cmp rbx, r12
    jb .rse_event

    mov rax, SYS_POLL
    lea rdi, [rip + watch_fds]
    mov esi, 1                      # inotify only
    mov edx, DEBOUNCE_MS
    syscall
    test rax, rax
    jg .rse_read
.rse_done:
    mov rax, r13
    pop r13
    pop r12
    pop rbx
    ret
