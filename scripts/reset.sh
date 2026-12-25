#!/bin/bash
# Usage: reset.sh <exercise.s>
# Restore the original exercise. Your version is kept next to it as .bak
original=$(git show "HEAD:./$1" 2>/dev/null) || {
    echo "Cannot find the original of $1 in git." >&2
    exit 1
}
cp "$1" "$1.bak" && printf '%s\n' "$original" > "$1" || exit 1
echo "Reset $1"
echo "Your version was saved to $1.bak"
