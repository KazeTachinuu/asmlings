#!/bin/bash
# Exercise reordering script for asmlings

set -e

EXERCISES_DIR="exercises"
EXPECTED_DIR="expected"
HINTS_DIR="hints"
SOLUTIONS_DIR="solutions"

show() {
    echo "=== Current Exercise Order ==="
    for f in "$EXERCISES_DIR"/*.s; do
        num=$(basename "$f" | cut -d_ -f1)
        name=$(basename "$f" .s | cut -d_ -f2-)
        expected=""
        [ -f "$EXPECTED_DIR/$num.txt" ] && \
            expected=$(head -1 "$EXPECTED_DIR/$num.txt")
        printf "%s: %-20s %s\n" "$num" "$name" "$expected"
    done
}

apply_order() {
    local orderfile="$1"

    if [ ! -f "$orderfile" ]; then
        echo "Error: Order file not found: $orderfile"
        exit 1
    fi

    # An exercise missing from the list would be deleted
    local problems
    problems=$(diff <(grep -vE '^(#|$)' "$orderfile" | sort) \
        <(basename -s .s "$EXERCISES_DIR"/*.s | cut -d_ -f2- | sort)) || {
        echo "Error: $orderfile must name each exercise once. Nothing changed."
        echo "$problems" | sed -n \
            's/^< /  no such exercise, or named twice: /p; s/^> /  missing: /p'
        exit 1
    }

    TMP_DIR=$(mktemp -d)
    trap 'rm -rf "$TMP_DIR"' EXIT
    mkdir "$TMP_DIR"/{exercises,expected,hints,solutions}

    local n=1
    while IFS= read -r name || [ -n "$name" ]; do
        # Skip empty lines and comments
        [[ -z "$name" || "$name" =~ ^# ]] && continue

        local new old oldfile
        new=$(printf "%02d" $n)

        # Find the current file with this name
        oldfile=$(compgen -G "$EXERCISES_DIR/[0-9][0-9]_${name}.s" | head -1)

        old=$(basename "$oldfile" | cut -d_ -f1)

        # Copy with the new number, also in the title and in its own path
        local renumber="s/^# Exercise [0-9]*:/# Exercise $new:/
            s#exercises/${old}_$name#exercises/${new}_$name#g"
        sed "$renumber" "$oldfile" > "$TMP_DIR/exercises/${new}_${name}.s"

        [ -f "$EXPECTED_DIR/$old.txt" ] && \
            cp "$EXPECTED_DIR/$old.txt" "$TMP_DIR/expected/$new.txt"
        if [ -f "$SOLUTIONS_DIR/${old}_${name}.s" ]; then
            sed "$renumber" "$SOLUTIONS_DIR/${old}_${name}.s" \
                > "$TMP_DIR/solutions/${new}_${name}.s"
        fi
        [ -f "$HINTS_DIR/$old.txt" ] && \
            sed "$renumber" "$HINTS_DIR/$old.txt" > "$TMP_DIR/hints/$new.txt"

        echo "$old -> $new: $name"
        n=$((n+1))
    done < "$orderfile"

    # Replace original with reordered
    rm -f "$EXERCISES_DIR"/*.s
    rm -f "$EXPECTED_DIR"/*.txt
    rm -f "$HINTS_DIR"/*.txt
    rm -f "$SOLUTIONS_DIR"/*.s

    cp "$TMP_DIR/exercises"/*.s "$EXERCISES_DIR/" 2>/dev/null || true
    cp "$TMP_DIR/expected"/*.txt "$EXPECTED_DIR/" 2>/dev/null || true
    cp "$TMP_DIR/hints"/*.txt "$HINTS_DIR/" 2>/dev/null || true

    cp "$TMP_DIR/solutions"/*.s "$SOLUTIONS_DIR/" 2>/dev/null || true

    echo "Done! New order applied."
}

generate_order() {
    local outfile="${1:-order.txt}"
    for f in "$EXERCISES_DIR"/*.s; do
        basename "$f" .s | cut -d_ -f2-
    done > "$outfile"
    echo "Generated order file: $outfile"
}

case "$1" in
    show)
        show
        ;;
    apply)
        if [ -z "$2" ]; then
            echo "Usage: $0 apply <order-file>"
            echo "Order file: one exercise name per line, such as exit_code"
            exit 1
        fi
        apply_order "$2"
        ;;
    generate)
        generate_order "$2"
        ;;
    *)
        echo "Usage: $0 {show|apply <order-file>|generate [output-file]}"
        echo ""
        echo "Commands:"
        echo "  show                Show current exercise order"
        echo "  generate [file]     Generate order file from current order"
        echo "  apply <file>        Apply new order from file"
        echo ""
        echo "To reorder:"
        echo "  1. $0 generate order.txt"
        echo "  2. Edit order.txt (rearrange lines)"
        echo "  3. $0 apply order.txt"
        ;;
esac
