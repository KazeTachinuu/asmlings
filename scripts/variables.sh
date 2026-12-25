#!/bin/bash
# Usage: variables.sh <executable> <address>
# <executable>.log is a copy of the program's memory at <address>. Replace it
# with the variables of .data, as table rows for render_text. Only those made of
# 64-bit values are shown. Fails if there are none.
mapfile -t memory < <(od -An -v -t d8 -w8 "$1.log" | tr -d ' ')
rows=""
while read -r address type name; do
    address=$((16#$address))
    if [[ -n $variable ]]; then
        size=$((address - start)) first=$(((start - $2) / 8))
        if ((size > 0 && size % 8 == 0 && (start - $2) % 8 == 0)); then
            values=$(printf '%s, ' "${memory[@]:first:size / 8 < 8 ? size / 8 : 8}")
            ((size > 64)) && values+="..., "
            rows+="| $variable | ${values%, }"$'\n'
        fi
    fi
    variable=""
    [[ $type == [dD] && $name != _edata ]] && variable=$name start=$address
done < <(nm -n "$1")
[[ -n $rows ]] && printf '%s' "$rows" > "$1.log"
