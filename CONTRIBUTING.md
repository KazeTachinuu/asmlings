# Contributing

asmlings is itself written in x86-64 assembly, without libc, in the same AT&T
syntax as the exercises. Its source is in `src/`, and starts at `src/main.s`.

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

An exercise has one new idea, and at most 100 words before the code.
Text has at most 72 columns in exercises and 70 in hints. Break lines at the end
of a sentence, or after a comma.

The learner should understand by finding out, not by being told:

1. Start from a program with one mistake that makes sense, one they could make.
2. Never name the trap in the text, the comments or the messages.
3. Give a clue they can read: 108 is the number in place 8.
4. After a mistake, ask a question about it (`Q` in the expected file).
5. Once it passes, say why it works (`W`), in one or two lines.

No magic: use an instruction, a symbol or a GDB command only once an exercise
has explained it. Write characters as characters: `$'0'`, not `$48`.

Tell only what nobody can guess, such as the number of a system call.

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
