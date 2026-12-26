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
# "file.s:12: undefined reference"    -> | line 12 | text     (old linkers)
rows=$(sed -nE \
    -e "s/^.*\.s:([0-9]+): (Error|Warning): (.*)/| line \1 | \3/p; t" \
    -e "s/^.*\.s:([0-9]+): *\(\.[^)]*\): (.*)/| line \1 | \2/p; t" \
    -e "s/^.*\.s:([0-9]+): (undefined reference to .*)/| line \1 | \2/p; t" \
    -e "s/^.*: (undefined reference to .*)/| linker | \1/p; t" \
    -e "s/^.*entry symbol _start.*/| linker | the label _start is missing/p" \
    <<< "$raw")

# Say it in plain words when the message of the assembler is not clear
explain() {
    local code
    code=$(sed -n "$1{s/#.*//;s/[[:space:]]*$//;p}" "$E")
    case $2 in
    *"mismatch for \`div'"* | *"suffix for \`div'"*)
        echo "divq cannot take a number. Put it in a register first." ;;
    *mismatch* | *"too many memory"*)
        if [[ $code =~ \$([re][a-ds][xip]|r[0-9]+) ]]; then
            echo "A register takes a %, not a \$: %${BASH_REMATCH[1]}"
        elif [[ $code =~ ^[[:space:]]*[a-z]+[[:space:]]+[^,]+$ ]]; then
            echo "Is a comma missing between the two operands?"
        elif [[ $code =~ ,[[:space:]]*\$[^,]*$ ]]; then
            echo "A number cannot come last. Write it first."
        elif [[ $code =~ mov.*(\)|[[:space:]][A-Za-z_]+),.*(\)|[[:space:]][A-Za-z_]+)$ ]]; then
            echo "One mov cannot copy from memory to memory. Use a register between them."
        fi ;;
    *"not allowed with \`movb'"*)
        echo "movb stores one byte: %al for %rax. To load one byte, use movzbl." ;;
    *"undefined reference to \`"*)
        [[ $2 =~ \`([re][a-ds][xip]|r[0-9]+)\' ]] &&
            echo "A register takes a %: %${BASH_REMATCH[1]}" ;;
    *"used with \`l' suffix"*)
        echo "An instruction that ends with l takes the 32-bit names, like %edi." ;;
    *non-absolute*)
        echo "This size uses a name that has no value. Define it: SIZE = 64" ;;
    *"already defined"*)
        echo "This label is already in the file. Choose another name." ;;
    esac
}
if [ -n "$rows" ]; then
    rows=$(while IFS= read -r row; do
        printf '%s\n' "$row"
        [[ $row =~ ^\|\ line\ ([0-9]+) ]] || continue
        why=$(explain "${BASH_REMATCH[1]}" "$row")
        [ -n "$why" ] && printf '| why | %s\n' "$why"
    done <<< "$rows")
fi
{ printf '%s\n' "${rows:-$raw}" > "$O.log"; } 2>/dev/null
exit 1
