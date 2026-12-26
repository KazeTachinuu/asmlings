#!/bin/bash
# Usage: reorder.sh
# Number the exercises in the order of order.txt, with all their files
set -e
mapfile -t names < <(grep -vE '^(#|$)' order.txt)

# An exercise missing from the list would be deleted
problems=$(diff <(printf '%s\n' "${names[@]}" | sort) \
    <(basename -s .s exercises/*.s | cut -d_ -f2- | sort)) || {
    echo "Error: order.txt must name each exercise once. Nothing changed." >&2
    sed -n 's/^< /  no such exercise, or named twice: /p; s/^> /  missing: /p' \
        <<< "$problems" >&2
    exit 1
}

sorted=$(mktemp -d)
trap 'rm -rf "$sorted"' EXIT
mkdir "$sorted"/{exercises,solutions,expected,hints}

for i in "${!names[@]}"; do
    name=${names[i]} new=$(printf '%02d' $((i + 1)))
    path=$(echo exercises/[0-9][0-9]_"$name".s)
    old=${path:10:2}
    # The number is also in the title, and in the paths of the text
    for file in {exercises,solutions}/"${old}_$name.s" {expected,hints}/"$old.txt"; do
        sed "s/^# Exercise [0-9]*:/# Exercise $new:/
            s#exercises/${old}_$name#exercises/${new}_$name#g" \
            "$file" > "$sorted/${file/$old/$new}"
    done
    [ "$old" = "$new" ] || echo "$old -> $new: $name"
done

rm exercises/*.s solutions/*.s expected/*.txt hints/*.txt
cp -r "$sorted"/* .
