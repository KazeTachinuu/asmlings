#!/usr/bin/env bats
# asmlings test suite - atomic tests with full coverage

load helpers

# CLI: Basic command line interface

@test "cli: binary exists and is executable" {
    [[ -x ./asmlings ]]
}

@test "cli: help command shows usage" {
    run ./asmlings help
    [[ "$status" -eq 0 ]]
    assert_contains "$output" "USAGE"
}

@test "cli: help shows all commands" {
    run ./asmlings help
    assert_contains "$output" "watch"
    assert_contains "$output" "list"
    assert_contains "$output" "hint"
    assert_contains "$output" "run"
    assert_contains "$output" "check"
}

@test "cli: -h flag shows help" {
    run ./asmlings -h
    [[ "$status" -eq 0 ]]
    assert_contains "$output" "USAGE"
}

@test "cli: --help flag shows help" {
    run ./asmlings --help
    [[ "$status" -eq 0 ]]
    assert_contains "$output" "USAGE"
}

@test "cli: unknown command shows help" {
    run ./asmlings unknowncmd
    assert_contains "$output" "USAGE"
}

# LIST: Exercise listing

@test "list: displays exercises" {
    test_setup
    load_fixtures "exit0:exit0:01" "exit0:exit0:02"
    unsolve 01
    unsolve 02

    out=$(asmlings list)
    assert_contains "$out" "01_test"
    assert_contains "$out" "02_test"

    test_cleanup
}

@test "list: a project stands out" {
    test_setup
    load_fixtures "exit0:exit0:01" "exit0:exit0:02"
    sed -i '1i # Exercise 02: Project, Shout' "$TESTDIR/exercises/02_test.s"
    out=$(cd "$TESTDIR" && script -qec "./asmlings list" /dev/null < /dev/null)
    assert_contains "$out" $'\e[1m02_test'
    assert_not_contains "$out" $'\e[1m01_test'
    test_cleanup
}

@test "list: sorts by filename" {
    test_setup
    load_fixtures "exit0:exit0:03" "exit0:exit0:01" "exit0:exit0:02"

    out=$(asmlings list)
    [[ "$out" == *01_test*02_test*03_test* ]]

    test_cleanup
}

@test "list: ignores non-.s files" {
    test_setup
    load_fixture exit0 exit0 01
    echo "not an exercise" > "$TESTDIR/exercises/readme.txt"

    out=$(asmlings list)
    assert_not_contains "$out" "readme"

    test_cleanup
}

@test "list: shows progress count" {
    test_setup
    load_fixtures "exit0:exit0:01" "exit0:exit0:02"
    unsolve 02

    out=$(asmlings list)
    assert_contains "$out" "1/2"

    test_cleanup
}

@test "list: marks current exercise with >" {
    test_setup
    load_fixture exit0 exit0
    unsolve

    out=$(asmlings list)
    assert_contains "$out" ">"

    test_cleanup
}

# X DIRECTIVE: Exit code validation

@test "X: correct exit code passes" {
    test_setup
    load_fixture exit42 exit42

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "X: wrong exit code fails" {
    test_setup
    load_fixture exit42 wrong_exit

    out=$(asmlings list)
    assert_contains "$out" "0/1"

    test_cleanup
}

@test "X: default exit code is 0" {
    test_setup
    load_exercise exit0 "X 0"

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "X: compile error fails" {
    test_setup
    load_fixture invalid exit0

    out=$(asmlings list)
    assert_contains "$out" "0/1"

    test_cleanup
}

# O DIRECTIVE: Output validation

@test "O: correct output passes" {
    test_setup
    load_fixture print_hi print_hi

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "O: wrong output fails" {
    test_setup
    load_fixture print_yo print_hi

    out=$(asmlings list)
    assert_contains "$out" "0/1"

    test_cleanup
}

@test "O: exact match required" {
    test_setup
    load_exercise print_hi "X 0\nO Hi!"

    out=$(asmlings list)
    assert_contains "$out" "0/1"

    test_cleanup
}

@test "O: supports \\n escape for newlines" {
    test_setup
    load_fixture print_multiline print_multiline

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

# I DIRECTIVE: Input piping

@test "I: pipes input to stdin" {
    test_setup
    load_fixture echo_stdin echo_stdin

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "I: exact input content" {
    test_setup
    load_fixture echo_stdin echo_hello

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "I: wrong input fails" {
    test_setup
    load_fixture echo_stdin wrong_stdin

    out=$(asmlings list)
    assert_contains "$out" "0/1"

    test_cleanup
}

@test "I: supports \\n escape for multiline" {
    test_setup
    load_fixture echo_stdin multiline_io

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "I: no input doesn't hang" {
    test_setup
    load_fixture read_stdin read_stdin

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

# A DIRECTIVE: Command line arguments

@test "A: passes argument to exercise" {
    test_setup
    load_fixture print_arg print_arg

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "A: wrong argument fails" {
    test_setup
    load_fixture print_arg wrong_arg

    out=$(asmlings list)
    assert_contains "$out" "0/1"

    test_cleanup
}

@test "A: supports multiple arguments" {
    test_setup
    load_fixture print_argc argc_3args

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "A: exact argument value" {
    test_setup
    load_exercise print_arg "X 0\nA CustomValue\nO CustomValue"

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

# P DIRECTIVE: Prediction exercises

@test "P: ??? shows not done" {
    test_setup
    load_fixture predict42 predict42

    out=$(asmlings list)
    assert_contains "$out" "0/1"

    test_cleanup
}

@test "P: correct prediction passes" {
    test_setup
    load_fixture predict42 predict42
    set_prediction 42

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "P: wrong prediction fails" {
    test_setup
    load_fixture predict42 predict42
    set_prediction 99

    out=$(asmlings list)
    assert_contains "$out" "0/1"

    test_cleanup
}

@test "P: ignores actual exit code" {
    test_setup
    load_fixture predict42 predict42
    set_prediction 42

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

# F DIRECTIVE: File creation

@test "F: creates file before run" {
    test_setup
    load_fixture read_file read_file

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "F: file has correct content" {
    test_setup
    load_fixture read_file file_no_cleanup

    asmlings list > /dev/null
    content=$(cat "$TESTDIR/testfile.txt")
    [[ "$content" == "ExactContent123" ]]

    test_cleanup
}

@test "F: wrong file content fails" {
    test_setup
    load_fixture read_file wrong_file_content

    out=$(asmlings list)
    assert_contains "$out" "0/1"

    test_cleanup
}

@test "F: supports \\n escape for multiline content" {
    test_setup
    load_fixture read_file multiline_file

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

# C DIRECTIVE: File cleanup

@test "C: deletes file after run" {
    test_setup
    load_fixture read_file read_file

    asmlings list > /dev/null
    assert_file_not_exists "$TESTDIR/test.txt"

    test_cleanup
}

@test "C: file exists during run" {
    test_setup
    load_fixture read_file read_file

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

# G DIRECTIVE: GCC mode

@test "G: uses gcc for linking" {
    test_setup
    load_fixture gcc_hello gcc_hello

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "G: links with C helper file" {
    test_setup
    load_fixture sum_array gcc_c_helper
    cp -r c_helpers "$TESTDIR/"

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

# HINT COMMAND

@test "hint: shows hint for current exercise" {
    test_setup
    load_fixture exit0 exit0
    unsolve
    hint 01 "Test hint content"

    out=$(asmlings hint)
    assert_contains "$out" "Test hint content"

    test_cleanup
}

@test "hint: shows hint for specific exercise" {
    test_setup
    load_fixtures "exit0:exit0:01" "exit0:exit0:02"
    unsolve 01
    hint 02 "Hint for exercise 02"

    out=$(asmlings hint 02)
    assert_contains "$out" "Hint for exercise 02"

    test_cleanup
}

@test "hint: shows message when no hint" {
    test_setup
    load_fixture exit0 exit0
    unsolve

    out=$(asmlings hint)
    assert_contains "$out" "No hint"

    test_cleanup
}

# WATCH COMMAND

@test "watch: shows complete when all done" {
    test_setup
    load_fixture exit0 exit0

    out=$(asmlings watch)
    assert_contains "$out" "complete"

    test_cleanup
}

@test "watch: the finish screen plays, and a key skips it" {
    test_setup
    printf '# Exercise 01: The Only One\n.global _start\n_start:\nmovq $60, %%rax\nsyscall\n' > "$TESTDIR/exercises/01_test.s"
    expect 01 'X 0\n'
    for key in "" x; do
        out=$(cd "$TESTDIR" && { sleep 0.6; printf "$key"; sleep 2; } |
            script -qec "stty cols 80 rows 30; ./asmlings" /dev/null)
        assert_contains "$out" "The Only One"
        assert_contains "$out" "complete!"
        for idea in calculator src/ gcc reset; do assert_contains "$out" "$idea"; done
        # the cursor is hidden, then shown again
        [[ $out == *$'\e[?25l'*$'\e[?25h'* ]]
    done
    # a narrow window: no logo, the same text
    out=$(cd "$TESTDIR" && script -qec "stty cols 60 rows 30; ./asmlings" /dev/null < /dev/null)
    assert_contains "$out" "calculator"
    assert_not_contains "$out" "d8888"
    # without a terminal: no animation, the same text
    out=$(asmlings watch)
    assert_contains "$out" "calculator"
    assert_not_contains "$out" $'\e'
    test_cleanup
}

@test "watch: shows current exercise status" {
    test_setup
    load_fixture exit0 exit0
    unsolve

    out=$(timeout 2 bash -c "cd '$TESTDIR' && ./asmlings watch" 2>&1 || true)
    assert_contains "$out" "01_test"

    test_cleanup
}

@test "watch: shows how far the next project is" {
    test_setup
    load_fixtures "exit0:exit0:01" "exit0:exit0:02" "exit0:exit0:03"
    unsolve 01
    unsolve 02
    sed -i '1i # Exercise 03: Project, Shout' "$TESTDIR/exercises/03_test.s"

    out=$(timeout 2 bash -c "cd '$TESTDIR' && ./asmlings watch" 2>&1 || true)
    assert_contains "$out" "2 to go before the project Shout"

    test_cleanup
}

@test "watch: the keys depend on the result" {
    test_setup
    load_fixtures "exit0:exit0:01" "exit0:exit0:02"
    unsolve 02
    out=$(cd "$TESTDIR" && { sleep 1; printf p; sleep 1; printf q; } |
        script -qec "stty cols 80 rows 30; ./asmlings" /dev/null)
    out=$(printf '%s' "$out" | sed 's/\x1b\[[0-9;]*m//g')
    assert_contains "$out" "n skip for now"
    assert_contains "$out" "n next"
    test_cleanup
}

# RUN COMMAND

@test "run: shows usage without arguments" {
    run ./asmlings run
    assert_contains "$output" "Usage"
}

@test "run: executes exercise and shows exit code" {
    test_setup
    load_fixture exit42 exit42

    out=$(asmlings run 01)
    assert_contains "$out" "exit code   42"

    test_cleanup
}

@test "run: shows error on compile failure" {
    test_setup
    load_fixture invalid exit0

    out=$(asmlings run 01)
    assert_contains "$out" "failed"

    test_cleanup
}

@test "run: passes stdin to exercise" {
    test_setup
    load_fixture read_stdin read_stdin

    out=$(cd "$TESTDIR" && echo "hello" | timeout 2 ./asmlings run 01 2>&1)
    assert_contains "$out" "exit code   6"

    test_cleanup
}

# CHECK COMMAND

@test "check: shows usage without arguments" {
    run ./asmlings check
    assert_contains "$output" "Usage"
}

@test "check: shows passed for correct exercise" {
    test_setup
    load_fixture exit0 exit0

    out=$(asmlings check 01)
    assert_contains "$out" "passed"

    test_cleanup
}

@test "check: shows failed for wrong exit code" {
    test_setup
    load_fixture exit42 wrong_exit

    out=$(asmlings check 01)
    assert_contains "$out" "exit code"

    test_cleanup
}

@test "check: accepts exercise by name" {
    test_setup
    load_fixture exit0 exit0

    out=$(asmlings check 01_test.s)
    assert_contains "$out" "passed"

    test_cleanup
}

@test "check: shows error for unknown exercise" {
    test_setup
    load_fixture exit0 exit0

    out=$(asmlings check 99)
    assert_contains "$out" "not found"

    test_cleanup
}

# T DIRECTIVE: Timeout

@test "T: infinite loop times out" {
    test_setup
    load_fixture infinite_loop timeout

    out=$(asmlings check 01)
    assert_contains "$out" "Timeout"

    test_cleanup
}

@test "T: fast program passes with timeout" {
    test_setup
    load_exercise exit0 "T 1000\nX 0"

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "T: no timeout without directive" {
    test_setup
    load_fixture exit0 exit0

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "T: timeout works with stdin piping" {
    test_setup
    load_fixture loop_after_read loop_after_read

    out=$(asmlings check 01)
    assert_contains "$out" "Timeout"

    test_cleanup
}

# E DIRECTIVE: Stderr capture

@test "E: correct stderr passes" {
    test_setup
    load_fixture print_stderr print_stderr

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

@test "E: wrong stderr fails" {
    test_setup
    load_exercise print_stderr "X 0\nE Wrong"

    out=$(asmlings check 01)
    assert_contains "$out" "stderr"

    test_cleanup
}

@test "E: supports \\n escape" {
    test_setup
    load_exercise print_stderr "X 0\nE Error"

    out=$(asmlings list)
    assert_contains "$out" "1/1"

    test_cleanup
}

# FEEDBACK: What the learner sees when something is wrong

EXIT0='movq $60, %rax
xorq %rdi, %rdi
syscall'

@test "feedback: a crash never passes" {
    test_setup
    write_exercise 01 <<< 'movq (%rbx), %rax'
    expect 01 'X 0\n'

    out=$(asmlings check 01)
    assert_contains "$out" "segmentation fault"
    assert_contains "$out" "line 4      movq (%rbx), %rax"
    assert_not_contains "$out" "passed"

    test_cleanup
}

@test "feedback: division error is explained" {
    test_setup
    write_exercise 01 <<< 'divq %rcx'
    expect 01 'X 0\n'

    assert_contains "$(asmlings check 01)" "division error"

    test_cleanup
}

@test "feedback: wrong exit code shows registers" {
    test_setup
    write_exercise 01 <<< 'movq $1234, %rbx
movq $60, %rax
movq $999, %rdi
syscall'
    expect 01 'X 42\n'

    out=$(asmlings check 01)
    assert_contains "$out" "expected    42"
    assert_contains "$out" "got         231"
    assert_contains "$out" "rbx            0x4d2               1234"
    assert_contains "$out" "lowest 8 bits"

    test_cleanup
}

@test "feedback: shows what is left on the stack" {
    test_setup
    write_exercise 01 <<< 'pushq $42
call f
f: pushq %rsp
movq $60, %rax
syscall'
    expect 01 'X 42\n'
    out=$(asmlings check 01)
    assert_contains "$out" "Stack at exit"
    assert_contains "$out" '(gdb) x/3ga $rsp'
    grep -qE '^ +0x7ff[0-9a-f]+:  0x7ff[0-9a-f]+ +0x40[0-9a-f]+ <f>$' <<< "$out"
    grep -qE '^ +\(%rsp\) +8\(%rsp\) return address$' <<< "$out"
    grep -qE '^ +0x7ff[0-9a-f]+:  0x2a$' <<< "$out"

    # only numbers: in decimal
    write_exercise 01 <<< 'pushq $42
pushq $-7
movq $60, %rax
syscall'
    out=$(asmlings check 01)
    assert_contains "$out" '(gdb) x/2gd $rsp'
    grep -qE '^ +0x7ff[0-9a-f]+:  -7 +42$' <<< "$out"

    # an empty stack is not shown
    write_exercise 01 <<< 'movq $60, %rax
syscall'
    out=$(asmlings check 01)
    [[ $out != *Stack* ]]

    write_exercise 01 <<< 'f: call f'
    out=$(asmlings check 01)
    assert_contains "$out" "The stack is full"
    assert_contains "$out" " more"
    test_cleanup
}

@test "feedback: shows variables, and names addresses" {
    test_setup
    write_exercise 01 <<< 'movq $7, b(%rip)
leaq a(%rip), %rdi
movq $60, %rax
syscall
.data
a: .quad 1, 2, 3
b: .quad 4
c: .ascii "text"'
    expect 01 'X 42\n'
    out=$(asmlings check 01)
    grep -qE '^ +rdi +0x40[0-9a-f]+ +[0-9]+ +data address$' <<< "$out"
    assert_contains "$out" "Did you want the value stored there?"
    grep -qE '^ +a +1, 2, 3$' <<< "$out"
    grep -qE '^ +b +7$' <<< "$out"
    test_cleanup
}

@test "feedback: a failed system call is explained" {
    test_setup
    write_exercise 01 <<< 'movq $1, %rax
movq $1, %rdi
movq $5, %rsi
movq $5, %rdx
syscall
movq $60, %rax
xorl %edi, %edi
syscall'
    expect 01 'O Hello\n'
    out=$(asmlings check 01)
    grep -qE '^ +write +failed: bad address \(' <<< "$out"
    test_cleanup
}

@test "runner: cleans up when it is stopped" {
    test_setup
    write_exercise 01 <<< 'l: jmp l'
    expect 01 'T 3000\n'
    for signal in HUP TERM; do
        (cd "$TESTDIR" && exec timeout -s "$signal" 0.7 ./asmlings check 01) || true
        [ -z "$(find "$TESTDIR" -name '.asmlings_tmp_*')" ]
    done
    test_cleanup
}

@test "runner: nothing an exercise starts outlives it" {
    test_setup
    # fork, then loop in both
    write_exercise 01 <<< 'movq $57, %rax
syscall
l: jmp l'
    expect 01 'T 300\n'
    assert_contains "$(asmlings check 01)" "Timeout"
    sleep 0.3
    for pid in $(pgrep -f "asmlings_tmp_"); do
        [[ $(readlink "/proc/$pid/cwd") != "$TESTDIR" ]]
    done
    test_cleanup
}

@test "feedback: a save shows that it is being checked" {
    test_setup
    write_exercise 01 <<< 'movq $60, %rax
syscall'
    expect 01 'X 42\n'
    out=$(cd "$TESTDIR" && { sleep 1; touch exercises/01_test.s; sleep 1; printf q; } |
        script -qec "stty cols 80; ./asmlings" /dev/null)
    assert_contains "$out" "Checking your progress   0/1"
    assert_contains "$out" "Compiling..."
    assert_contains "$out" "Running..."
    assert_contains "$out" "checked in "
    test_cleanup
}

@test "feedback: endless loop shows where it is" {
    test_setup
    write_exercise 01 <<< 'here: jmp here'
    expect 01 'T 200\nX 0\n'

    out=$(asmlings check 01)
    assert_contains "$out" "Timeout"
    assert_contains "$out" "jmp here"

    test_cleanup
}

@test "feedback: endless loop after some output times out" {
    test_setup
write_exercise 01 <<< 'movq $1, %rax
movq $1, %rdi
leaq text(%rip), %rsi
movq $2, %rdx
syscall
here: jmp here
text: .ascii "Hi"'
    expect 01 'T 200\nO Hi\n'

    assert_contains "$(asmlings check 01)" "Timeout"

    test_cleanup
}

@test "feedback: timeout applies without a T directive" {
    test_setup
    write_exercise 01 <<< 'here: jmp here'
    expect 01 'X 0\n'

    assert_contains "$(asmlings check 01)" "Timeout"

    test_cleanup
}

@test "feedback: shows expected and actual output with visible newlines" {
    test_setup
    load_fixture print_hi print_hi
    expect 01 'O Hi\\\\nthere\n'

    out=$(asmlings check 01)
    assert_contains "$out" "Wrong output"
    assert_contains "$out" 'expected    "Hi\nthere"'

    test_cleanup
}

@test "feedback: missing _start is a compile error" {
    test_setup
    echo '.text' > "$TESTDIR/exercises/01_test.s"
    expect 01 'X 0\n'

    out=$(asmlings check 01)
    assert_contains "$out" "_start"
    assert_contains "$out" "failed"

    test_cleanup
}

@test "feedback: no escape codes when output is not a terminal" {
    test_setup
    load_fixture exit0 exit0

    assert_not_contains "$(asmlings check 01)" $'\033'

    test_cleanup
}

@test "layout: blocks are separated and tables aligned" {
    test_setup
    load_fixture exit0 exit0
    printf 'Text\n| a | one\n| long | two\n  code\n' > "$TESTDIR/hints/01.txt"

    out=$(asmlings hint 1)
    assert_contains "$out" $'  Text\n\n    a       one\n    long    two\n\n      code'

    test_cleanup
}

@test "layout: on the stack, only an address of the code is a return address" {
    test_setup
    write_exercise 01 <<< 'pushq $text
call f
f: movq $60, %rax
syscall
.data
text: .ascii "Hi"'
    expect 01 'X 42\n'
    out=$(asmlings check 01)
    grep -qE ' 0x40[0-9a-f]+ <f> +0x40[0-9a-f]+ <text>$' <<< "$out"
    grep -qE '^ +\(%rsp\) return address +8\(%rsp\)$' <<< "$out"
    test_cleanup
}

@test "layout: compiler errors become a table" {
    test_setup
    write_exercise 01 <<< 'bogus %rax
call nowhere'
    expect 01 'X 0\n'
    assert_contains "$(asmlings check 01)" "line 4      no such instruction"

    write_exercise 01 <<< 'call nowhere'
    assert_contains "$(asmlings check 01)" "line 4      undefined reference to"

    test_cleanup
}

# RUNNER: Reliability

@test "runner: collects output written in several pieces" {
    test_setup
    write_exercise 01 <<< 'movq $20, %rbx
again:
movq $1, %rax
movq $1, %rdi
leaq text(%rip), %rsi
movq $1, %rdx
syscall
movq $1000, %rcx
wait: decq %rcx
jnz wait
decq %rbx
jnz again
movq $60, %rax
xorq %rdi, %rdi
syscall
text: .ascii "a"'
    expect 01 'O aaaaaaaaaaaaaaaaaaaa\n'

    for _ in $(seq 20); do
        (cd "$TESTDIR" && taskset -c 0 ./asmlings check 01 >/dev/null)
    done

    test_cleanup
}

@test "runner: survives an exercise that ignores its input" {
    test_setup
    write_exercise 01 <<< "$EXIT0"
    expect 01 'I unread\nX 0\n'

    for _ in $(seq 20); do
        (cd "$TESTDIR" && taskset -c 0 ./asmlings check 01 >/dev/null)
    done

    test_cleanup
}

@test "runner: survives endless output" {
    test_setup
    write_exercise 01 <<< 'again: movq $1, %rax
movq $1, %rdi
leaq _start(%rip), %rsi
movq $64, %rdx
syscall
jmp again'
    expect 01 'T 200\nO x\n'

    assert_contains "$(asmlings check 01)" "Timeout"

    test_cleanup
}

@test "runner: two instances do not disturb each other" {
    test_setup
    load_fixtures "exit0:exit0:01" "exit42:exit42:02"

    for _ in $(seq 15); do asmlings_status check 01 >/dev/null || echo bad; done > "$TESTDIR/one" &
    for _ in $(seq 15); do asmlings_status check 02 >/dev/null || echo bad; done > "$TESTDIR/two"
    wait $!
    [[ ! -s "$TESTDIR/one" && ! -s "$TESTDIR/two" ]]

    test_cleanup
}

@test "runner: lines fit a narrow terminal" {
    make -s asmlings
    for args in "hint 6 2" "hint 30 2" "check 1" "list"; do
        out=$(script -qec "stty cols 53; ./asmlings $args" /dev/null |
            sed 's/\x1b\[[0-9;]*m//g; s/\r//')
        assert_contains "$out" "──────"
        [[ $(LC_ALL=C.UTF-8 wc -L <<< "$out") -le 53 ]]
    done
}

@test "runner: a crash makes no core dump, which can take longer than the limit" {
    test_setup
    write_exercise 01 <<< 'subq $16, %rsp
movq $97, %rax                          # getrlimit
movq $4, %rdi                           # RLIMIT_CORE
movq %rsp, %rsi
syscall
movq (%rsp), %rdi
movq $60, %rax
syscall'
    expect 01 'X 1\n'
    assert_contains "$(asmlings check 01)" "Exercise passed"
    test_cleanup
}

@test "runner: survives a write from a bad address, and still reads what follows" {
    test_setup
    write_exercise 01 <<< 'movq $1, %rax
movq $1, %rdi
movq $0x41, %rsi                        # a letter, not an address
movq $1, %rdx
syscall
movq $1, %rax
leaq ok(%rip), %rsi
movq $3, %rdx
syscall
1: jmp 1b
ok: .ascii "Ok\n"'
    expect 01 'O Ok\\n\nT 300\n'
    out=$(cd "$TESTDIR" && timeout 10 ./asmlings check 01 || true)
    assert_contains "$out" "✗"
    assert_contains "$out" "Ok"
    test_cleanup
}

@test "runner: leaves no temporary file" {
    test_setup
    load_fixture exit0 exit0
    pid=$(cd "$TESTDIR" && sh -c 'echo $$; exec ./asmlings check 01 >/dev/null')
    [[ -z $(compgen -G "$TESTDIR/.asmlings_tmp_$(printf %x "$pid")*") ]]

    test_cleanup
}

@test "feedback: a text longer than a buffer is checked, and shows its length" {
    test_setup
    long=$(printf 'x%.0s' {1..5000})
    load_exercise echo_stdin "I $long\nO $long"
    out=$(asmlings check 01)              # it reads only once, into a small buffer
    assert_contains "$out" "Wrong output"
    assert_contains "$out" "(5000 bytes)"

    test_cleanup
}

@test "build: keeps the program of an exercise that passes" {
    test_setup
    load_fixture print_hi print_hi
    out=$(asmlings check 01)
    assert_contains "$out" "build/test"
    [[ "$("$TESTDIR/build/test")" == "$(sed -n 's/^O //p' "$TESTDIR/expected/01.txt" | sed 's/\\n$//')" ]]

    # One that fails does not replace it
    before=$(cksum < "$TESTDIR/build/test")
    load_exercise print_yo 'O Hi'
    assert_not_contains "$(asmlings check 01)" "build/test"
    [[ "$(cksum < "$TESTDIR/build/test")" == "$before" ]]

    test_cleanup
}

@test "build: a project says that it is one" {
    test_setup
    load_fixture print_hi print_hi
    sed -i '1i # Exercise 01: Project, Hi' "$TESTDIR/exercises/01_test.s"
    out=$(asmlings check 01)
    assert_contains "$out" "Project done!"
    assert_contains "$out" "./build/test"
    assert_not_contains "$out" "Exercise passed!"

    test_cleanup
}

@test "build: a question leaves no program" {
    test_setup
    load_fixture predict42 predict42
    set_prediction 42
    out=$(asmlings check 01)
    assert_contains "$out" "passed"
    assert_not_contains "$out" "build/"

    test_cleanup
}

# CASES, V, ANSWERS

@test "cases: every case must pass" {
    test_setup
    load_exercise echo_stdin 'I one\nO one\n---\nI two\nO two\n'
    assert_contains "$(asmlings check 01)" "passed"

    expect 01 'I one\nO one\n---\nI two\nO other\n'
    out=$(asmlings check 01)
    assert_contains "$out" "Wrong output"
    assert_contains "$out" 'stdin       "two"'

    test_cleanup
}

@test "V: checks a file written by the exercise" {
    test_setup
    write_exercise 01 <<< "$EXIT0"
    expect 01 'V out.txt:data\nX 0\n'
    assert_contains "$(asmlings check 01)" "not created"

    expect 01 'F out.txt:data\nV out.txt:data\nX 0\n'
    assert_contains "$(asmlings check 01)" "passed"

    expect 01 'F out.txt:other\nV out.txt:data\nX 0\n'
    assert_contains "$(asmlings check 01)" "Wrong file content"

    test_cleanup
}

@test "P: Answer: works, also above 255" {
    test_setup
    printf '# Answer: ???\n' > "$TESTDIR/exercises/01_test.s"
    expect 01 'P 32037\n'
    assert_contains "$(asmlings check 01)" "Waiting for your answer"

    printf '# Answer: 32037\n' > "$TESTDIR/exercises/01_test.s"
    assert_contains "$(asmlings check 01)" "passed"

    test_cleanup
}

# COMMAND LINE COMFORT

@test "check: exit status tells whether it passed" {
    test_setup
    load_fixture exit0 exit0
    run asmlings_status check 01
    [[ "$status" -eq 0 ]]
    unsolve
    run asmlings_status check 01
    [[ "$status" -eq 1 ]]

    test_cleanup
}

@test "check: accepts a number, a name or a path" {
    test_setup
    load_fixture exit0 exit0
    for name in 1 01 test 01_test 01_test.s exercises/01_test.s; do
        assert_contains "$(asmlings check $name)" "passed"
    done
    for name in 01x 0 x 01_tes ""; do
        assert_contains "$(asmlings check "$name")" "not found"
    done

    test_cleanup
}

@test "hint: a picture keeps its spaces and its empty lines" {
    test_setup
    load_fixture exit0 exit0
    printf 'Look:\n\n> a    b\n>\n> 1    2\n\nThe end.\n' > "$TESTDIR/hints/01.txt"
    out=$(asmlings hint 01)
    assert_contains "$out" $'    a    b\n\n    1    2\n\n  The end.'

    test_cleanup
}

@test "hint: levels are shown one at a time" {
    test_setup
    load_fixture exit0 exit0
    printf 'first\n---\nsecond\n---\nthird\n' > "$TESTDIR/hints/01.txt"

    out=$(asmlings hint 1)
    assert_contains "$out" "first"
    assert_not_contains "$out" "second"
    assert_contains "$out" "hint 1 2"
    out=$(asmlings hint 1 2)
    assert_contains "$out" "second"
    assert_not_contains "$out" "third"
    out=$(asmlings hint 1 9)
    assert_contains "$out" "third"

    test_cleanup
}

@test "reset: restores the original and keeps a backup" {
    test_setup
    load_fixture exit0 exit0
    git -C "$TESTDIR" init -q
    git -C "$TESTDIR" add exercises
    git -C "$TESTDIR" -c user.name=t -c user.email=t@t commit -qm original
    cp "$TESTDIR/exercises/01_test.s" "$TESTDIR/original"
    echo "my work" > "$TESTDIR/exercises/01_test.s"

    asmlings reset 1
    [[ $(<"$TESTDIR/original") == "$(<"$TESTDIR/exercises/01_test.s")" ]]
    assert_contains "$(cat "$TESTDIR/exercises/01_test.s.bak")" "my work"

    test_cleanup
}

# EXPLAIN: the usual beginner mistakes get their real cause

# Usage: explains "code" "expected file" "text that must be shown"
explains() {
    test_setup
    write_exercise 01 <<< "$1"
    expect 01 "$2"
    out=$(asmlings check 01)
    echo "$out"
    assert_contains "$out" "$3"
    test_cleanup
}

@test "explain: a missing \$" {
    explains 'movq 42, %rdi' 'X 42\n' "Without a \$, 42 is an address"
    explains 'size = 6
movq size, %rdx' 'X 42\n' "Without a \$, size is an address"
    explains 'movq $1, %rbx
movq (%rbx), %rax' 'X 1\n' "no right to"
    assert_not_contains "$out" "Without a"
}

@test "explain: messages of the assembler" {
    explains 'divq $6' 'X 1\n' "divq cannot take a number"
    explains 'cmpq %rax, $121' 'X 1\n' "Write it first"
    explains 'movq (%rax), (%rbx)' 'X 1\n' "from memory to memory"
    explains 'xorl %rdi, %rdi' 'X 1\n' "32-bit names"
    explains '.skip SIZE' 'X 1\n' "has no value"
}

@test "explain: write is never called, or %rax was lost" {
    explains 'movq $60, %rax
syscall' 'O Hi\n' "never called write"
    explains 'movq $1234, %rax
syscall
movq $60, %rax
syscall' 'O Hi\n' "1234 failed. Is it the service you wanted"
}

@test "explain: the stack" {
    explains 'call f
f: pushq $5
ret' 'X 1\n' "one 'pop' before 'ret'"
    explains 'movq $73, %rsp
pushq %rax' 'X 1\n' "does not hold a stack address"
}

@test "explain: an answer that is not decimal" {
    test_setup
    for answer in 0x2A 2A; do
        printf '# Prediction: %s\n' "$answer" > "$TESTDIR/exercises/01_test.s"
        expect 01 'P 42\n'
        assert_contains "$(asmlings check 01)" "decimal number"
    done
    test_cleanup
}

@test "explain: a file without permissions, and an empty stdin" {
    explains 'movq $2, %rax
leaq name(%rip), %rdi
movq $65, %rsi
movq $0, %rdx
syscall
movq $60, %rax
movq $0, %rdi
syscall
name: .asciz "new.txt"' 'V new.txt:Hi\nC new.txt\n' "nobody has the right"
    explains 'movq $60, %rax
syscall' 'I\nX 1\n' 'stdin       ""'
}

@test "explain: a stack that is not aligned for C" {
    test_setup
    cp -r c_helpers "$TESTDIR/"
    printf '.global main\nmain:\nleaq t(%%rip), %%rdi\ncall puts@PLT\nmovq $0, %%rax\nret\n.data\nt: .asciz "Hi"\n' > "$TESTDIR/exercises/01_test.s"
    expect 01 'G c_helpers/strict.c\nO Hi\\n\n'
    assert_contains "$(asmlings check 01)" "multiple of 16"
    test_cleanup
}

@test "run: the arguments of the learner replace those of the check" {
    test_setup
    write_exercise 01 <<< 'movq (%rsp), %rdi
movq $60, %rax
syscall'
    expect 01 'A one\nX 2\n'
    assert_contains "$(asmlings run 01)" "exit code   2"
    assert_contains "$(asmlings run 01 a b c)" "exit code   4"
    test_cleanup
}

@test "explain: ret is not named before functions are taught" {
    explains 'movq $1, %rdi' 'X 1\n' "Is the exit syscall missing at the end?"
    assert_not_contains "$out" "ret"
}

@test "explain: the code is in .data" {
    test_setup
    printf '.global _start\n.data\nb: .quad 1\n_start:\nmovq $60, %%rax\nsyscall\n' > "$TESTDIR/exercises/01_test.s"
    expect 01 'X 1\n'
    assert_contains "$(asmlings check 01)" "Is .section .text missing"
    test_cleanup
}

@test "explain: registers without %, and movb" {
    explains 'movq $42, $rdi' 'X 1\n' "A register takes a %, not a"
    explains 'movq $42, rdi' 'X 1\n' "A register takes a %: %rdi"
    explains 'movq $42 %rdi' 'X 1\n' "Is a comma missing"
    explains 'movb %rax, (%rsi)' 'X 1\n' "movb stores one byte"
}

@test "V: a file with a wrong name does not stay in the folder" {
    test_setup
    write_exercise 01 <<< 'movq $2, %rax
leaq name(%rip), %rdi
movq $65, %rsi
movq $0644, %rdx
syscall
movq $60, %rax
movq $0, %rdi
syscall
name: .asciz "junk"'
    expect 01 'V output.txt:Hi\nC output.txt\n'
    assert_contains "$(asmlings check 01)" "check the name"
    [[ ! -e "$TESTDIR/junk" ]]
    [[ -z $(ls -A "$TESTDIR" | grep asmlings_tmp) ]]
    test_cleanup
}

@test "watch: a new exercise is not shown as a mistake" {
    test_setup
    load_fixture exit0 exit42
    out=$(cd "$TESTDIR" && { sleep 1; touch -c exercises/01_test.s; echo >> exercises/01_test.s; sleep 1; printf q; } |
        script -qec "stty cols 80 rows 30; ./asmlings" /dev/null)
    [[ $out == *"Your turn"*"Wrong exit code"*"✗"*"Wrong exit code"* ]]
    test_cleanup
}

@test "explain: scanf does not keep its arguments, and needs an aligned stack" {
    test_setup
    cp -r c_helpers "$TESTDIR/"
    cp expected/49.txt "$TESTDIR/expected/01.txt"
    sed '/movq -8(%rbp), %rsi/d' solutions/*_scanf.s > "$TESTDIR/exercises/01_test.s"
    assert_contains "$(asmlings check 01)" 'stdin       "21\n"'
    sed 's/subq \$16/subq $8/' solutions/*_scanf.s > "$TESTDIR/exercises/01_test.s"
    assert_contains "$(asmlings check 01)" "Is %rsp still a multiple of 16"
    test_cleanup
}

# Questions about a mistake, and what happened

@test "Q: the question of the mistake that was made, and no tip" {
    test_setup
    write_exercise 01 <<< 'movq $60, %rax
movq $300, %rdi
syscall'
    expect 01 'Q 4:Not this one\nQ 44:Why 44?\nQ 44:Look at the byte.\nW It is one byte.\nX 1\n'
    out=$(asmlings check 01)
    assert_contains "$out" "Why 44?"
    assert_contains "$out" "Look at the byte."
    assert_not_contains "$out" "Not this one"
    assert_not_contains "$out" "only the lowest 8 bits"
    assert_not_contains "$out" "It is one byte."
    test_cleanup
}

@test "Q exit: any wrong exit code, unless it has its own question" {
    test_setup
    write_exercise 01 <<< 'movq $60, %rax
movq $7, %rdi
syscall'
    expect 01 'Q exit:Any of them\nX 1\n'
    assert_contains "$(asmlings check 01)" "Any of them"
    expect 01 'Q exit:Any of them\nQ 7:Why 7?\nX 1\n'
    out=$(asmlings check 01)
    assert_contains "$out" "Why 7?"
    assert_not_contains "$out" "Any of them"
    test_cleanup
}

@test "W: the mechanism is explained once the exercise passes" {
    test_setup
    load_fixture exit42 exit42
    printf 'Q 0:A question\nW The reason\n' | cat - "$TESTDIR/expected/01.txt" > "$TESTDIR/new"
    mv "$TESTDIR/new" "$TESTDIR/expected/01.txt"
    out=$(asmlings check 01)
    assert_contains "$out" "What happened"
    assert_contains "$out" "The reason"
    assert_not_contains "$out" "A question"
    test_cleanup
}

@test "Q: the exercises that start with a mistake ask about it" {
    test_setup
    cp -r c_helpers "$TESTDIR/"
    for name in hello add_sub div load swap bytes write_byte or_xor shifts cmp loop_sum loop_max \
        push_pop save_restore callee_save locals c_call_asm asm_call_c factorial debug3 print_char \
        argc open_error count_words; do
        f=$(echo exercises/*_"$name".s) n=$(basename "$f" | cut -c1-2)
        cp "$f" "$TESTDIR/exercises/01_test.s"
        cp "expected/$n.txt" "$TESTDIR/expected/01.txt"
        assert_contains "$name: $(asmlings check 01)" "Look closer"
    done
    test_cleanup
}

@test "course: a hint names its own exercise" {
    for f in hints/*.txt; do
        num=$(basename "$f" .txt)
        for used in $(grep -oE 'asmlings (run|check) [0-9]+' "$f" | grep -oE '[0-9]+'); do
            [ "$used" = "$num" ]
        done
    done
}

@test "course: characters are written as characters, not as numbers" {
    run grep -nE '(cmp[bq]|add[bq]|sub[bq]) \$(43|45|47|48|57|65|97|120|121|122)\b' exercises/*.s solutions/*.s hints/*.txt
    [ "$status" -eq 1 ]
}

@test "gdb: the call of Local Variables returns to the place that the hint shows" {
    test_setup
    out=$(in_gdb exercises/*_locals.s 'break sum_of_cubes' run 'disassemble sum_of_cubes')
    assert_contains "$out" "<+13>:"
    assert_contains "$(grep -B1 -F '<+13>:' <<< "$out")" "<cube>"
    test_cleanup
}

@test "D strace: strace shows the address that write refuses" {
    test_setup
    f=$(echo exercises/*_print_char.s)
    as -g "$f" -o "$TESTDIR/a.o"
    ld "$TESTDIR/a.o" -o "$TESTDIR/a"
    assert_contains "$(strace "$TESTDIR/a" 2>&1)" "write(1, 0x41, 1)"
    test_cleanup
}

# GDB

# Run commands in GDB, on an exercise built as its text says
in_gdb() {
    local file=$1 args=()
    shift
    as -g "$file" -o "$TESTDIR/a.o"
    ld "$TESTDIR/a.o" -o "$TESTDIR/a"
    for command in "$@"; do args+=(-ex "$command"); done
    gdb -nx -q -batch -iex 'set debuginfod enabled off' "${args[@]}" \
        "$TESTDIR/a" 2>&1
}

@test "gdb: the values look like those of GDB" {
    command -v gdb >/dev/null || skip "gdb is not installed"
    test_setup
    write_exercise 01 <<< 'movq $1234, %rbx
movq $-5, %r9
movq $60, %rax
pushq $42
call end
end: syscall'
    expect 01 'X 42\n'
    mv "$TESTDIR/exercises/01_test.s" "$TESTDIR/exercises/06_test.s"
    mv "$TESTDIR/expected/01.txt" "$TESTDIR/expected/06.txt"
    out=$(asmlings check 06)
    registers=$(sed -n 's/^ *(gdb) \(info registers .*\)/\1/p' <<< "$out")
    stack=$(sed -n 's/^ *(gdb) \(x\/.*\)/\1/p' <<< "$out")
    [[ $registers == "info registers rax rbx rdi r9" ]]
    [[ $stack == 'x/2ga $rsp' ]]
    real=$(in_gdb "$TESTDIR/exercises/06_test.s" 'break end' run "$registers" "$stack")
    for name in rax rbx rdi r9; do
        [[ $(grep "^    $name " <<< "$out") == "    $(grep "^$name " <<< "$real")" ]]
    done
    # the addresses change with the run and the linker, and GDB uses tabs
    values() { grep -oE '<end>.*0x2a' | tr -s ' \t' ' '; }
    [[ $(values <<< "$out") == "$(values <<< "$real")" ]]
    test_cleanup
}

@test "gdb: the command is shown once GDB has been taught" {
    [[ -f exercises/06_gdb.s ]]             # GDB_TAUGHT in src/core/constants.s
    test_setup
    load_exercise exit0 'X 42'
    assert_not_contains "$(asmlings check 01)" "(gdb)"
    test_cleanup
}

@test "gdb: D hides the values, and shows how to open GDB" {
    test_setup
    load_exercise exit0 'X 42\nD'
    out=$(asmlings check 01)
    assert_contains "$out" "expected    42"
    assert_contains "$out" "as -g exercises/01_test.s -o /tmp/test.o"
    assert_contains "$out" "gdb /tmp/test"
    assert_contains "$out" "Build it again"
    assert_not_contains "$out" "Registers"

    write_exercise 01 <<< 'movq (%rbx), %rax'
    out=$(asmlings check 01)
    assert_contains "$out" "Crashed"
    assert_contains "$out" "gdb /tmp/test"
    assert_not_contains "$out" "line "
    test_cleanup
}

@test "gdb: the sessions of the exercises give the answers" {
    command -v gdb >/dev/null || skip "gdb is not installed"
    test_setup
    out=$(in_gdb solutions/*_gdb.s starti stepi stepi 'info registers rbx')
    assert_contains "$out" "$(sed -n 's/^P //p' expected/06.txt)"

    out=$(in_gdb solutions/*_break.s 'break checkpoint' run 'info registers rbx')
    assert_contains "$out" "$(sed -n 's/^P //p' expected/07.txt)"

    out=$(in_gdb exercises/*_debug2.s 'break again if $rcx == 1' run \
        'display $eflags' stepi stepi)
    assert_contains "$out" "= [ PF ZF IF ]"         # decq turns ZF on
    assert_contains "$out" "= [ PF IF ]"            # addq turns it off

    out=$(in_gdb solutions/*_watch_stack.s 'break checkpoint' run 'x/3gd $rsp')
    assert_contains "$out" $'\t1785\t3570'
    grep -qx 'P 3570' expected/38.txt

    out=$(in_gdb solutions/*_debug3.s starti 'watch $rdi' continue continue)
    assert_contains "$out" "New value = 3"
    test_cleanup
}

# COURSE: The real exercises

@test "course: every solution passes" {
    test_setup
    cp -r c_helpers "$TESTDIR/"
    cp solutions/*.s "$TESTDIR/exercises/"
    cp expected/*.txt "$TESTDIR/expected/"

    out=$(asmlings list)
    assert_contains "$out" "67/67"
    assert_not_contains "$out" ">"

    test_cleanup
}

@test "course: no exercise passes before it is solved" {
    test_setup
    cp -r c_helpers "$TESTDIR/"
    cp exercises/*.s "$TESTDIR/exercises/"     # needs an unsolved checkout, as in CI
    cp expected/*.txt "$TESTDIR/expected/"

    assert_not_contains "$(asmlings list)" "✓"

    test_cleanup
}

@test "course: every exercise has a solution, a check and three hints" {
    for f in exercises/*.s; do
        name=$(basename "$f")
        num=${name%%_*}
        assert_file_exists "solutions/$name"
        assert_file_exists "expected/$num.txt"
        [[ $(grep -c '^---$' "hints/$num.txt") -eq 2 ]]
        [[ $(wc -c < "hints/$num.txt") -lt 4096 ]]
        [[ $(wc -L < "hints/$num.txt") -le 70 ]]
        grep -q "^# Exercise $num: " "$f"
        # one idea at a time: 100 words at most before the code
        [[ $(awk '/^# ---/ { n++; next } n == 2 { w += NF - 1 }
            END { print w }' "$f") -le 100 ]]
    done
}

@test "course: the examples of Assembly 101 work, in C and in assembly" {
    python3 docs/asm-101/check.py
}
