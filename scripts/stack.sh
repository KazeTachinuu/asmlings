#!/bin/bash
# Usage: stack.sh <executable> <%rsp> <count>
# <executable>.log is a copy of the first values on the stack. Replace it with
# what GDB would show for x/2gd $rsp, as a picture for render_text, with the
# place of each value under it. If one is an address, they are shown as with
# x/2ga: in hexadecimal, with the label they come after.
rsp=$(($2)) count=$3
mapfile -t values < <(od -An -v -t d8 -w8 "$1.log" | tr -d ' ')
names=$(nm -n "$1")
mapfile -t symbols < <(grep -E ' [tTdDrRbB] ' <<< "$names" |
    grep -vE ' (__bss_start|_edata|_end)$')

# Where the code is depends on the linker, so ask the program
read -r code code_size < <(readelf -SW "$1" |
    sed -nE 's/.* \.text +PROGBITS +([0-9a-f]+) +[0-9a-f]+ +([0-9a-f]+) .*/\1 \2/p')
end=$(sed -n 's/ . _end$//p' <<< "$names")
is_code() { ((16#$code <= $1 && $1 <= 16#$code + 16#$code_size)); }
is_program() { ((16#$code <= $1 && $1 < 16#$end)); }        # code or data
is_stack() { ((0x7ff000000000 <= $1 && $1 < 0x800000000000)); }

format=d
for value in "${values[@]}"; do
    if is_program "$value" || is_stack "$value"; then format=a; fi
done

# The text of a value, in $text, and its place, in $place
describe() {
    text=$1 place="$2(%rsp)"
    [ "$2" = 0 ] && place="(%rsp)"
    [ $format = d ] && return
    text=$(printf '0x%x' "$1")
    is_program "$1" || return
    local address name label=""
    while read -r address _ name; do
        ((16#$address > $1)) && break
        label="$name+$(($1 - 16#$address))"
    done < <(printf '%s\n' "${symbols[@]}")
    [ -n "$label" ] && text+=" <${label%+0}>"
    if is_code "$1"; then place+=" return address"; fi
}

width=0
for i in "${!values[@]}"; do
    describe "${values[i]}" $((i * 8))
    texts[i]=$text places[i]=$place
    for column in "$text" "$place"; do
        ((${#column} > width)) && width=${#column}
    done
done

{
    printf '>~(gdb) x/%dg%s %s\n' ${#values[@]} $format "\$rsp"
    for ((i = 0; i < ${#values[@]}; i += 2)); do
        address=$(printf '0x%x:' $((rsp + i * 8)))
        line=$(printf "%s  %-${width}s  %s" "$address" "${texts[i]}" "${texts[i + 1]}")
        under=$(printf "%${#address}s  %-${width}s  %s" "" "${places[i]}" "${places[i + 1]}")
        printf '> %s\n>~%s\n' "${line%"${line##*[! ]}"}" "${under%"${under##*[! ]}"}"
    done
    ((count > ${#values[@]})) && printf '>~... %d more\n' $((count - ${#values[@]}))
} > "$1.log"
exit 0
