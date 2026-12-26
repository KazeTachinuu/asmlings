.section .data

# Command strings
cmd_list_str:       .asciz "list"
cmd_watch_str:      .asciz "watch"
cmd_hint_str:       .asciz "hint"
cmd_run_str:        .asciz "run"
cmd_check_str:      .asciz "check"
cmd_reset_str:      .asciz "reset"
cmd_help_str:       .asciz "help"
cmd_h_str:          .asciz "-h"
cmd_help_long_str:  .asciz "--help"

# Paths
exercises_dir:      .asciz "exercises"
# the pid is appended at startup
tmp_exe_up:                         # the same, seen from tmp_dir
    .ascii "."
tmp_exe:
    .ascii "./.asmlings_tmp_"
tmp_exe_pid:        .skip 24
tmp_log:            .skip 48        # tmp_exe + ".log", written by the scripts
ext_log:            .asciz ".log"
tmp_dir:            .skip 48        # tmp_exe + ".d", see enter_tmp_dir
ext_dir:            .asciz ".d"
parent_dir:         .asciz ".."
exe_path:           .quad tmp_exe   # from the folder where the exercise runs
clean_script:       .asciz "scripts/clean.sh"
hints_dir:          .asciz "hints/"
solutions_dir:      .asciz "solutions/"
build_dir:          .asciz "./build/"
core_limit:         .quad 1, 1      # soft and hard, in bytes
cmd_env:            .asciz "/usr/bin/env"      # finds bash on every system
cmd_bash:           .asciz "bash"
compile_script:     .asciz "scripts/compile.sh"
list_script:        .asciz "scripts/list_exercises.sh"
where_script:       .asciz "scripts/where.sh"
variables_script:   .asciz "scripts/variables.sh"
stack_script:       .asciz "scripts/stack.sh"
reset_script:       .asciz "scripts/reset.sh"
gcc_mode_str:       .asciz "gcc"

# Where the learner writes an answer (P directive)
marker_prediction:  .asciz "Prediction:"
marker_answer:      .asciz "Answer:"
marker_title:       .asciz "# Exercise "
no_color_str:       .asciz "NO_COLOR="

expected_dir:       .asciz "expected/"
ext_txt:            .asciz ".txt"

# Terminal control
clear_screen:       .asciz "\033[2J\033[H"
cursor_save_home:   .asciz "\0337\033[H"
cursor_home:        .asciz "\033[H"
cursor_finish:      .asciz "\033[11;1H\033[K"  # under the logo and the bar
cursor_hide:        .asciz "\033[?25l"
cursor_show:        .asciz "\033[?25h"
cursor_restore:     .asciz "\0338"
cursor_save:        .asciz "\0337"
cursor_csi:         .asciz "\033["
clear_status:       .asciz "\0338\033[J"
clear_line:         .asciz "\r\033[K"

# Colors and styles
color_reset:        .asciz "\033[0m"
color_red:          .asciz "\033[91m"
color_green:        .asciz "\033[92m"
color_yellow:       .asciz "\033[93m"
color_cyan:         .asciz "\033[96m"
style_bold:         .asciz "\033[1m"
style_dim:          .asciz "\033[2m"
style_logo:         .asciz "\033[1;96m"

# Banner
banner:
    .ascii "\n"
    .ascii "   .d8b.  .d8888. .88b  d88. db      d888888b d8b   db  d888b  .d8888.\n"
    .ascii "  d8' `8b 88'  YP 88'YbdP`88 88        `88'   888o  88 88' Y8b 88'  YP\n"
    .ascii "  88ooo88 `8bo.   88  88  88 88         88    88V8o 88 88      `8bo.  \n"
    .ascii "  88~~~88   `Y8b. 88  88  88 88         88    88 V8o88 88  ooo   `Y8b.\n"
    .ascii "  88   88 db   8D 88  88  88 88booo.   .88.   88  V888 88. ~8~ db   8D\n"
    .ascii "  YP   YP `8888Y' YP  YP  YP Y88888P Y888888P VP   V8P  Y888P  `8888Y'\n"
    .ascii "\n"
    .byte 0

# Layout
msg_newline:        .asciz "\n"
msg_empty:          .asciz ""
msg_margin:         .asciz "  "
msg_indent:         .asciz "    "
msg_gap:            .asciz "   "
msg_quote:          .asciz "\""
msg_quote_end:      .asciz "\"\n"
msg_cut:            .asciz "...\" ("
msg_bytes:          .asciz " bytes)\n"
msg_slash:          .asciz "/"
symbol_check:       .asciz "✓ "
symbol_current:     .asciz "> "
symbol_todo:        .asciz "· "
symbol_cross:       .asciz "✗ "
symbol_waiting:     .asciz "> "
symbol_filled:      .asciz "━"
symbol_line:        .asciz "─"

# Screens
msg_app_name:       .asciz "asmlings"
msg_to_go:          .asciz " to go before the project "
msg_scanning:       .asciz "  Checking your progress   "
msg_compiling:      .asciz "Compiling..."
msg_running:        .asciz "Running..."
msg_checked:        .asciz "checked in "
msg_ms:             .asciz " ms"
msg_complete:       .asciz "All exercises complete!"
msg_complete_next:                  # one string for each line that appears
    .ascii "You can now read and write real x86-64 programs. Some ideas:\n\n"
    .byte 0
    .asciz "| build | Write your own program: a calculator, a small game\n"
    .asciz "| read | Open src/: asmlings itself is written in assembly\n"
    .asciz "| explore | See what a compiler writes: gcc -S -O1 yourfile.c\n"
    .asciz "| again | Start an exercise over: ./asmlings reset 33\n"
    .byte 0
msg_no_exercises:
    .asciz "No exercises here. Run ./asmlings from inside its own folder."
msg_error:          .asciz "Could not watch the exercises folder."
msg_not_found:
    .asciz "Exercise not found. Run './asmlings list' to see them all."
msg_unknown_cmd:    .asciz "Unknown command. Here is what you can use:"

# Results: a headline, then a table
msg_your_turn:      .asciz "Your turn"
lbl_now:            .asciz "now"
msg_passed:         .asciz "Exercise passed!"
msg_project:        .asciz "Project done!"
project_prefix:     .ascii "Project,"          # 8 bytes: how its title starts
msg_failed:         .asciz "Compilation failed"
msg_no_expected:    .asciz "This exercise has no file in expected/"
msg_wrong_exit:     .asciz "Wrong exit code"
msg_wrong_predict:  .asciz "Not the right answer"
msg_not_answered:   .asciz "Waiting for your answer"
msg_wrong_output:   .asciz "Wrong output"
msg_wrong_stderr:   .asciz "Wrong stderr output"
msg_wrong_file:     .asciz "Wrong file content"
msg_timeout:        .asciz "Timeout: your program never exited"
msg_run_error:      .asciz "Could not run the program"
msg_crashed_segv:   .asciz "Crashed: segmentation fault"
msg_crashed_fpe:    .asciz "Crashed: division error"
msg_crashed_ill:    .asciz "Crashed: illegal instruction"
msg_crashed_trap:   .asciz "Crashed: breakpoint trap (int3)"
msg_interrupted:    .asciz "Stopped with Ctrl+C"
msg_crashed_other:  .asciz "Crashed: killed by a signal"

# One sentence under the table, when the result needs explaining
tip_project:        .asciz "You built this program, and it is yours to run."
tip_answer:         .asciz "Write a decimal number in place of ???, then save."
tip_exit_byte:
    .asciz "An exit code is one byte: only the lowest 8 bits of %rdi are kept."
tip_address:
    .asciz "%rdi holds an address. Did you want the value stored there?"
tip_no_log:
    .asciz "No details: asmlings cannot write in this folder."
tip_input:
    .asciz "It reads its input: type a line, then Enter. Ctrl+D ends the input."
tip_timeout:
    .asciz "Look for a loop that never ends, or a read that waits forever."
tip_segv:
    .asciz "It used a memory address it has no right to."
tip_overflow:
    .asciz "The stack is full: calls or pushes that never stop."
tip_fpe:
    .ascii "The division was impossible. "
    .asciz "What was in %rax, %rdx and the divisor just before it?"
tip_ill:            .asciz "The CPU reached bytes that are not code."
tip_outside:
    .ascii "It left your code. Is a 'ret' or the exit syscall missing? "
    .asciz "Does each 'push' have one 'pop' before 'ret'?"
tip_no_exit:                        # before functions and the stack are taught
    .asciz "It left your code. Is the exit syscall missing at the end?"
tip_no_text:
    .asciz "There is no code to run at _start. Is .section .text missing above it?"
code_call:          .asciz "\n    call "
code_push:          .asciz "push"
tip_in_c:
    .ascii "It crashed outside your code. Check the arguments of the C call, "
    .ascii "%rsp, a multiple of 16 at each call, and that each 'push' has "
    .asciz "one 'pop' before 'ret'."
tip_lost_stack:
    .asciz "%rsp does not hold a stack address anymore. What changed it?"
tip_no_write:
    .asciz "Your program never called write. Is a syscall missing?"
tip_no_access:
    .ascii "The file was created, but nobody has the right to read it. "
    .asciz "Is MODE in %r10?"
tip_no_file:        .asciz "The file was not created."
tip_wrong_name:
    .ascii "The file was not created. If you called openat, check the name: "
    .asciz "for an argument, movq loads its address."

lbl_expected:       .asciz "expected"
lbl_got:            .asciz "got"
lbl_printed:        .asciz "printed"
lbl_args:           .asciz "arguments"
lbl_stdin:          .asciz "stdin"
lbl_file:           .asciz "file"
lbl_program:        .asciz "program"
lbl_solution:       .asciz "solution"
lbl_exit_code:      .asciz "exit code"
msg_regs_exit:      .asciz "Registers at exit"
msg_regs_stop:      .asciz "Registers when it stopped (the others are 0)"
msg_stack_exit:     .asciz "Stack at exit"
msg_stack_stop:     .asciz "Stack when it stopped"
msg_data_exit:      .asciz "Variables at exit"
msg_data_stop:      .asciz "Variables when it stopped"
msg_code_address:   .asciz "code address"
msg_data_address:   .asciz "data address"
msg_stack_address:  .asciz "stack address"
msg_gdb_registers:  .asciz "(gdb) info registers"
msg_space:          .asciz " "

# The way into GDB, for an exercise that is solved with it. \1 is the path of
# the exercise, \2 its name, \4 its arguments, \5 the tool and \6 its command.
# A question stops at \3: its code never changes, see print_gdb_steps
gdb_steps:
    .ascii "Look inside with \5, in a second terminal:\n\n"
    .ascii "  as -g \1 -o /tmp/\2.o\n"
    .ascii "  ld /tmp/\2.o -o /tmp/\2\n"
    .ascii "  \6 /tmp/\2\4\n\n"
    .ascii "The exercise and its hints say what to look at.\n\3"
    .asciz "Changed the file? Build it again, or you will see the old one.\n"
name_gdb:           .asciz "GDB"
name_strace:        .asciz "strace"
cmd_gdb:            .asciz "gdb"

# Lines "Q key:text" and "W text" of the expected file
msg_question:       .asciz "Look closer"
msg_why:            .asciz "What happened"
key_crash:          .asciz "crash"
key_loop:           .asciz "loop"
key_exit:           .asciz "exit"
key_output:         .asciz "output"
key_nothing:        .asciz "nothing"

# The system calls and errors to name: number, text
.macro name_entry number, text
    .quad \number, 1f
    .section .rodata
1:  .asciz "\text"
    .section .data
.endm
.align 8
syscall_names:
    name_entry 0, "read"
    name_entry 1, "write"
    name_entry 2, "open"
    name_entry 3, "close"
    name_entry 9, "mmap"
    name_entry 257, "openat"
    .quad -1
error_names:
    name_entry 2, "no such file"
    name_entry 9, "bad file descriptor"
    name_entry 13, "permission denied"
    name_entry 14, "bad address (leaq gives an address, movq reads it)"
    name_entry 21, "it is a folder"
    name_entry 22, "invalid argument"
    name_entry 38, "no such system call"
    .quad -1
lbl_syscall:        .asciz "syscall"
msg_sys_failed:     .asciz "failed: "
msg_sys_unknown:    .asciz " failed. Is it the service you wanted in %rax?"
msg_sys_error:      .asciz "error "

# Hints
msg_hint:           .asciz "Hint "
msg_hint_of:        .asciz " of "
msg_no_hint:        .asciz "No hint needed: all exercises complete!"
msg_hint_more:      .asciz "More help: ./asmlings hint "
hint_default:       .asciz "No hint available for this exercise."

# Footer: key, word, ...
key_list:
    .asciz "save", "check", "h", "hint"
    .asciz "n", "skip for now", "p", "previous", "l", "list", "q", "quit", ""
key_list_more:
    .asciz "save", "check", "h", "more help"
    .asciz "n", "skip for now", "p", "previous", "l", "list", "q", "quit", ""
key_list_passed:
    .asciz "n", "next", "p", "previous", "l", "list", "q", "quit", ""
key_list_back:
    .asciz "any key", "back", ""

msg_run_usage:
    .ascii "Usage: ./asmlings run <exercise>\n"
    .asciz "Example: ./asmlings run 5\n"
msg_check_usage:
    .ascii "Usage: ./asmlings check <exercise>\n"
    .asciz "Example: ./asmlings check 5\n"
msg_reset_usage:
    .ascii "Usage: ./asmlings reset <exercise>\n"
    .asciz "Example: ./asmlings reset 5\n"

# File extensions
ext_s:              .asciz ".s"

# Every string blanked when output is not a terminal, or NO_COLOR is set
.align 8
style_table:
    .quad color_reset, color_red, color_green, color_yellow, color_cyan
    .quad style_bold, style_dim, style_logo, 0

# Registers to display: name, offset in user_regs_struct
.macro reg_entry name, offset
    .ascii "\name"
    .skip 8 - (. - reg_table) % 8
    .quad \offset
.endm
.align 8
reg_table:
    reg_entry rax, REG_RAX
    reg_entry rbx, 40
    reg_entry rcx, REG_RCX
    reg_entry rdx, 96
    reg_entry rsi, 104
    reg_entry rdi, REG_RDI
    reg_entry rbp, REG_RBP
    reg_entry r8, 72
    reg_entry r9, 64
    reg_entry r10, 56
    reg_entry r11, REG_R11
    reg_entry r12, 24
    reg_entry r13, 16
    reg_entry r14, 8
    reg_entry r15, 0
    .quad 0

.section .bss

.align 8
source_buffer:      .skip SOURCE_BUFFER_SIZE
hint_buffer:        .skip HINT_BUFFER_SIZE
path_buf:           .skip MAX_PATH + 16
hex_buf:            .skip 24
dec_buf:            .skip 24

.align 8
exercises:          .skip MAX_EXERCISES * EXERCISE_SIZE
exercise_count:     .skip 8

.align 8
inotify_buffer:     .skip INOTIFY_BUF_SIZE
watch_fds:          .skip 24            # pollfd[3]: inotify, keyboard, resize
signal_info:        .skip 128           # struct signalfd_siginfo
last_exit_actual:   .skip 8
last_exit_expected: .skip 8
last_prediction:    .skip 8

# Terminal
stdout_is_tty:      .skip 1
term_width:         .skip 8             # columns, see measure_terminal
term_winsize:       .skip 8             # struct winsize: rows, columns, pixels
has_rows:           .skip 1             # the current result has a table
.align 8
term_saved:         .skip 64
term_raw:           .skip 64
term_is_raw:        .skip 1

# Running an exercise
.align 8
script_argv:        .skip 64
exe_argv:           .skip (MAX_ARGS + 2) * 8
run_pipe_in:        .skip 8
run_pipe_out:       .skip 8
run_pipe_err:       .skip 8
run_fds:            .skip 16            # pollfd[2]: stdout, stderr
run_status:         .skip 8
run_time:           .skip 16
run_signal:         .skip 8             # signal that killed the exercise
.align 8
run_syscall_info:   .skip SYSCALL_INFO_SIZE
run_syscall:        .skip 8             # the system call in progress
run_failed_syscall: .skip 8             # the first one that failed
run_did_write:      .skip 8             # 1 once write was called
run_failed_error:   .skip 8             # its error, or 0
run_data_address:   .skip 8             # .data and .bss
run_data_size:      .skip 8             # 0 if there are none
run_data_len:       .skip 8             # bytes copied into run_data
run_data:           .skip DATA_MAX
sigaction_buffer:   .skip 32
show_status_on:     .skip 1
finish_skipped:     .skip 1
.align 8
path_row:           .skip 8             # where the header printed the path
path_len:           .skip 8
run_start_rsp:      .skip 8             # before the first instruction
run_start_rip:      .skip 8
run_stack_count:    .skip 8             # values the exercise left on the stack
run_stack:          .skip STACK_MAX * 8
run_has_regs:       .skip 8
run_regs:           .skip USER_REGS_SIZE
discard_buffer:     .skip 4096

# Expected and actual output
expected_output:    .skip TEXT_BUF_SIZE
actual_output:      .skip TEXT_BUF_SIZE
expected_input:     .skip TEXT_BUF_SIZE
expected_stderr:    .skip TEXT_BUF_SIZE
actual_stderr:      .skip TEXT_BUF_SIZE
expected_out_len:   .skip 8
actual_out_len:     .skip 8
expected_in_len:    .skip 8
expected_err_len:   .skip 8
actual_err_len:     .skip 8

# Expected file parsing
expected_buffer:    .skip EXPECTED_BUF_SIZE
expected_next_case: .skip 8             # text after "---", or 0
test_exit_code:     .skip 4
test_predict_ans:   .skip 4
test_is_predict:    .skip 1
is_first_look:      .skip 1             # watch mode: opened, not saved yet
test_has_input:     .skip 1             # an I directive, even empty

# Command-line arguments for exercises
.align 8
test_args_buffer:   .skip EXPECTED_BUF_SIZE
test_args_ptrs:     .skip MAX_ARGS * 8
test_args_buf_ptr:  .skip 8
test_args_count:    .skip 4

# Test files (F/V/C directives)
.align 8
test_file_len:      .skip 8
verify_len:         .skip 8
verify_actual_len:  .skip 8             # -1 if the file does not exist
test_file_path:     .skip EXPECTED_BUF_SIZE
test_file_content:  .skip TEXT_BUF_SIZE
verify_path:        .skip EXPECTED_BUF_SIZE
verify_content:     .skip TEXT_BUF_SIZE
verify_actual:      .skip TEXT_BUF_SIZE + 1
test_cleanup_path:  .skip EXPECTED_BUF_SIZE
test_has_file:      .skip 1
test_has_verify:    .skip 1
test_has_cleanup:   .skip 1

# G and D directives, and questions
test_use_gcc:       .skip 1
test_use_gdb:       .skip 1             # the values must be found with GDB
question_key:       .skip 24            # the mistake that was made, see Q
has_question:       .skip 1
knows_gdb:          .skip 1             # GDB has been taught
test_c_file:        .skip EXPECTED_BUF_SIZE

# In milliseconds
.align 8
test_timeout:       .skip 8

# The environment, for the scripts: gcc needs PATH
saved_envp:         .skip 8
