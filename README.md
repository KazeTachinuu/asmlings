<h1 align="center">asmlings</h1>

<p align="center">Learn x86-64 assembly by fixing small programs.</p>

![asmlings checking an exercise while it is edited](demo/asmlings.gif)

## How it works

1. **Open** an exercise in your editor, and do what it asks.
2. **Save** it. asmlings builds it and runs it at once.
3. **Look** at what happened: the registers, the stack, the line that crashed.
4. **Stuck?** Press `h` for a hint, and again for a bigger one.
5. **Passed?** Compare your version with the one in `solutions/`.

## What you learn

48 exercises, from your first instruction to your own `cat`:

| Exercises | Topic |
|:----------|:------|
| 01 to 05 | Your first programs, and building them yourself |
| 06 to 17 | Arithmetic, bits, and looking inside with GDB |
| 18 to 21 | Memory |
| 22 to 28 | Comparisons, jumps and loops |
| 29 to 37 | The stack and functions |
| 38 and 39 | Working with C |
| 40 to 48 | Input, output, arguments and files |

## Install

**1. Install the tools.** You need Linux on x86-64, or WSL.

```bash
sudo apt install git build-essential gdb      # Debian, Ubuntu
sudo pacman -S git base-devel gdb             # Arch
sudo dnf install git gcc make binutils gdb    # Fedora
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

Inspired by [rustlings](https://github.com/rust-lang/rustlings).
First written mostly by hand, then extended and polished with Claude Code.
