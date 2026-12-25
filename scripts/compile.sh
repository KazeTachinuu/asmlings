#!/bin/bash
# Usage: compile.sh <exercise.s> <output> [gcc|c_file.c]
# Build an exercise. Errors go to <output>.log, as table rows for render_text.
# -g keeps line numbers, so a crash can be traced back to the source
E="$1" O="$2" M="$3"
trap 'rm -f "$O.o"' EXIT

build() {
    if [ -z "$M" ]; then
        # --fatal-warnings: a missing _start is only a warning for ld
        as --64 -g -o "$O.o" "$E" &&
            ld --fatal-warnings -z noexecstack -o "$O" "$O.o"
    elif ! command -v gcc >/dev/null; then
        echo "This exercise needs gcc. Install it, then save again."
        return 1
    else
        sources=("$E")
        [ "$M" != gcc ] && sources+=("$M")
        # -no-pie: fixed addresses, like the other exercises
        gcc -g -no-pie -z noexecstack -o "$O" "${sources[@]}"
    fi
}

raw=$(LC_ALL=C build 2>&1) && exit 0

# "file.s:12: Error: text"            -> | line 12 | text
# "file.s:12:(.text+0x7): text"       -> | line 12 | text
rows=$(sed -nE \
    -e "s/^.*\.s:([0-9]+): (Error|Warning): (.*)/| line \1 | \3/p; t" \
    -e "s/^.*\.s:([0-9]+): *\(\.[^)]*\): (.*)/| line \1 | \2/p; t" \
    -e "s/^.*: (undefined reference to .*)/| linker | \1/p; t" \
    -e "s/^.*entry symbol _start.*/| linker | the label _start is missing/p" \
    <<< "$raw")
{ printf '%s\n' "${rows:-$raw}" > "$O.log"; } 2>/dev/null
exit 1
