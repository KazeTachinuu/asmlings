#!/bin/bash
# Usage: where.sh <executable> <address>
# Write the source line at an address to <executable>.log, as table rows for
# render_text. Fails if the address is not in an exercise.
loc=$(addr2line -e "$1" "$2" 2>/dev/null) || exit 1
loc=${loc%% (*}
file=${loc%:*} line=${loc##*:}
[[ $file == *exercises/*.s && $line -gt 0 ]] || exit 1
code=$(sed -n "${line}{s/#.*//;s/^[[:space:]]*//;s/[[:space:]]*$//;p}" \
    "exercises/${file##*/}")
printf '| line %s | %s\n' "$line" "$code" > "$1.log"
