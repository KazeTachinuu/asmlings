#!/bin/bash
# Usage: variables.sh <executable> <address>
# <executable>.log is a copy of the program's memory at <address>. Replace it
# with the variables of .data, as table rows for render_text. Only texts, and
# those made of 64-bit values, are shown. Fails if there are none.
is_text() {
    ((size > 1)) && [[ $(tail -c +$((offset + 1)) "$log" | head -c "$size" |
        LC_ALL=C tr -d '\n -~' | wc -c) -eq 0 ]]
}
log="$1.log"
mapfile -t memory < <(od -An -v -t d8 -w8 "$1.log" | tr -d ' ')
rows=""
while read -r address type name; do
    address=$((16#$address))
    if [[ -n $variable ]]; then
        size=$((address - start)) offset=$((start - $2)) first=$(((start - $2) / 8))
        if ((offset + size <= ${#memory[@]} * 8)) && is_text; then
            text=$(tail -c +$((offset + 1)) "$log" | head -c "$((size < 40 ? size : 40))"; echo .)
            text=${text%.}
            rows+="| $variable | \"${text//$'\n'/\\n}\""$'\n'
        elif ((size > 0 && size % 8 == 0 && (start - $2) % 8 == 0)); then
            values=$(printf '%s, ' "${memory[@]:first:size / 8 < 8 ? size / 8 : 8}")
            ((size > 64)) && values+="..., "
            rows+="| $variable | ${values%, }"$'\n'
        fi
    fi
    variable=""
    [[ $type == [dD] && $name != _edata ]] && variable=$name start=$address
done < <(nm -n "$1")
[[ -n $rows ]] && printf '%s' "$rows" > "$1.log"
