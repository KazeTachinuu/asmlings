# Contributing

asmlings is itself written in x86-64 assembly, without libc. Its source is in
`src/`, and starts at `src/main.s`.

| Command | Action | Needs |
|---------|--------|-------|
| `make` | Build asmlings | `binutils` |
| `make test` | Run the tests | `bats`, `gcc`, `python3` |
| `make docs` | Build the course | `typst`, `python3`, Inter, JetBrains Mono |
| `python3 demo/record.py` | Record the demo of the README | See the top of the file |

One test checks that no exercise passes before it is solved. Run the tests on a
copy where you have not solved any.

## Exercises

An exercise is made of four files:

| File | Content |
|------|---------|
| `exercises/NN_name.s` | What the learner edits |
| `solutions/NN_name.s` | One good answer, under the same text |
| `expected/NN.txt` | How it is checked. See [the format](expected/README.md) |
| `hints/NN.txt` | Three hints separated by `---`, from small to big |

Text has at most 72 columns in exercises and 70 in hints. Break lines at the end
of a sentence, or after a comma.

In a hint, asmlings adds the spacing and the colors:

| Line | Shown as |
|------|----------|
| `Plain text` | Text |
| Starts with two spaces | Code |
| `\| %rax \| the result` | A row of a table |
| `> 10   9   8` | A line of a picture, kept as it is |

## Order

To add an exercise, give its files the next free number. Then write its name
where it belongs in `order.txt`, and renumber everything:

```bash
scripts/reorder.sh apply order.txt
```

To move an exercise, move its line and run the same command.
