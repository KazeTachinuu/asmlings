<h1 align="center">asmlings</h1>

<p align="center">Learn x86-64 assembly by fixing small programs.</p>

![asmlings checking an exercise while it is edited](demo/asmlings.gif)

## How it works

1. **Open** an exercise in your editor, and do what it asks.
2. **Save** it. asmlings builds it and runs it at once.
3. **Look** at what happened: the registers and the stack, as GDB shows them.
   Some exercises hide them: you look inside yourself, with GDB or strace.
4. **Wrong?** Good. asmlings asks you a question about your mistake,
   and explains what happened once you have fixed it.
5. **Stuck?** Press `h` for a hint, and again for a bigger one.
6. **Passed?** Your program is in `build/`, ready to run.
   Compare your version with the one in `solutions/`.

## What you learn

67 short exercises, one idea at a time. Many start with a mistake to understand.
Each chapter leads to real programs that you write yourself and keep in `build/`:

| Exercises | What you learn | What you build |
|:----------|:---------------|:---------------|
| 01 to 09 | Registers, exit codes, first steps in GDB, printing text | `card`: prints a small card |
| 10 to 20 | Arithmetic, memory, bytes | `add_digits`: `3+4` gives `7` |
| 21 to 36 | Bits, choices, loops | `shout`: turns text into capitals |
| 37 to 52 | The stack, functions, recursion, C, finding a crash | `mirror`: `hello` gives `olleh` |
| 53 to 58 | Numbers into text and back, system calls in strace | `countdown`: from any number to 0 |
| 59 to 67 | Arguments and files | `calc`, `cat` and `wc` |

## Install

**1. Install the tools.** You need Linux on x86-64, or WSL.

```bash
sudo apt install git build-essential gdb strace      # Debian, Ubuntu
sudo pacman -S git base-devel gdb strace             # Arch
sudo dnf install git gcc make binutils gdb strace    # Fedora
```

**2. Build and start asmlings.**

```bash
git clone https://github.com/KazeTachinuu/asmlings
cd asmlings
make
./asmlings
```

**3. Open `exercises/01_intro.s`** in your editor, next to the terminal.

## New to assembly?

Start with Assembly 101, a short illustrated course for people who know some C:

- [Assembly 101](docs/ASM-101-EN.pdf), in English
- [Assembleur 101](docs/ASM-101-FR.pdf), en français

## GEF

After exercise 38, add [GEF](https://github.com/hugsy/gef) to GDB. It shows the
registers, the stack and the code at every stop. The commands stay the same.

```bash
bash -c "$(curl -fsSL https://gef.blah.cat/sh)"
echo 'set disassembly-flavor att' >> ~/.gdbinit    # the syntax of the course
```

## Commands

`./asmlings` is all you need. These do one thing at a time:

| Command | Action |
|:--------|:-------|
| `./asmlings list` | List all exercises |
| `./asmlings hint 6` | Show a hint |
| `./asmlings check 6` | Check one exercise |
| `./asmlings run 6` | Run it with your own input |
| `./asmlings reset 6` | Start again. Your version is kept as `.bak` |

## Credits

Inspired by [rustlings](https://github.com/rust-lang/rustlings), and written in
the assembly that it teaches: see `src/`.
First written mostly by hand, then extended and polished with Claude Code.
