#!/bin/bash
# Usage: where.sh <executable> <address>
# Write the source line at an address to <executable>.log, as table rows for
# render_text. Fails if the address is not in an exercise.
# A number or a name without $ is an address: the usual reason for a crash.
loc=$(addr2line -e "$1" "$2" 2>/dev/null) || exit 1
loc=${loc%% (*}
file=${loc%:*} line=${loc##*:}
[[ $file == *exercises/*.s && $line -gt 0 ]] || exit 1
code=$(sed -n "${line}{s/#.*//;s/^[[:space:]]*//;s/[[:space:]]*$//;p}" \
    "exercises/${file##*/}")
{
    printf '| line %s | %s\n' "$line" "$code"
    if [[ ! $code =~ ^(j|call) &&
          $code =~ [[:space:],](0[xb][0-9a-fA-F]+|[0-9]+|[A-Za-z_][A-Za-z0-9_]*)(,|$) ]]; then
        printf '| no $ ? | Without a $, %s is an address in memory.\n' "${BASH_REMATCH[1]}"
    fi
} > "$1.log"
