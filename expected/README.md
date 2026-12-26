# Expected Files

`NN.txt` says how exercise `NN` is checked, with one directive per line. This
one runs the program with an argument, and expects a text and exit code 0:

```
A World
O Hello, World\n
X 0
```

## Directives

What the program receives:

| Directive | Meaning |
|-----------|---------|
| `A text` | An argument. One line for each, 8 at most |
| `I text` | The standard input. `I` alone shows that it is empty |
| `F path:text` | Create a file before the program runs |

What it must do:

| Directive | Meaning |
|-----------|---------|
| `X 42` | Exit with this code. Without `X`, the code must be 0 |
| `O text` | Write exactly this to the standard output |
| `E text` | Write exactly this to the standard error |
| `V path:text` | Write a file with exactly this content. The program then runs in an empty folder |

Without `O`, `E` or `V`, asmlings does not look at them.

How it is built and run:

| Directive | Meaning |
|-----------|---------|
| `G` | Build with `gcc` and the C library |
| `G path.c` | The same, together with a C file. With `c_helpers/strict.c`, C functions crash when the stack is not aligned |
| `T 500` | Stop after 500 ms. Without `T`, the limit is 2000 ms |
| `D` | Solved with GDB: a failure hides the registers, the stack and the line of the crash, and shows how to open the program in GDB |
| `D strace` | The same, with strace |
| `Q key:text` | A question for one mistake, in place of the tip. The key is the exit code, `exit` (any other wrong exit code), or `crash`, `loop` (it never exits), `output` (wrong output), `nothing` (no output) |
| `W text` | What happened: the mechanism, shown once the exercise passes |
| `C path` | Delete a file afterwards |
| `# text` | A comment |

In the text of `I`, `O`, `E`, `F` and `V`, write `\n` for a new line and `\\`
for a backslash.
Each text holds 8191 bytes at most, and the whole file 16383.

A program that crashes always fails, whatever the file says.

## Several cases

A line with `---` starts another case. The exercise is built once, runs for each
case, and must pass them all, so a hard-coded answer does not work:

```
I Hello
O Hello
---
I Another line\n
O Another line\n
```

`G`, `T`, `D`, `Q` and `W` go in the first case and apply to all of them.

## Questions

With `P`, the program does not run. The learner writes a number in place of
`???`, after `# Prediction:` or `# Answer:` in the exercise:

```
P 67
```
