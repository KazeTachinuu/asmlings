"""Record demo/asmlings.gif: python3 demo/record.py

Vim and asmlings really run side by side, in tmux. This script presses the
keys, takes a picture of both screens after each one, and makes the GIF.
Needs tmux, vim, rsvg-convert, ImageMagick and JetBrains Mono.
"""
import html
import os
import re
import shutil
import subprocess
import tempfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEFT, RIGHT, ROWS = 73, 54, 37          # size of the two screens, in letters
W, H, PAD = 9, 20, 18                   # size of a letter, margin, in pixels
BACK, TEXT, GREY = "#1a1b26", "#c0caf5", "#737aa2"
COLORS = {"91": "#f7768e", "92": "#9ece6a", "93": "#e0af68", "96": "#7dcfff"}

VIMRC = """
set nocompatible noswapfile nobackup nowritebackup autoindent nohlsearch
set laststatus=2 noruler noshowcmd noshowmode shortmess+=FIW termguicolors
set statusline=\\ %f\\ %m fillchars=eob:\\  background=dark
syntax on
autocmd Syntax * syntax clear
  \\ | syntax match asmComment /#.*/
  \\ | syntax match asmNumber /\\$-\\?\\w\\+\\|\\<\\d\\+\\>/
  \\ | syntax match asmRegister /%\\w\\+/
  \\ | syntax match asmDirective /^\\.\\w\\+/
  \\ | syntax match asmLabel /^\\w\\+:/
  \\ | syntax match asmOpcode /^\\s\\+\\zs\\l\\+/
highlight Normal guifg=#c0caf5 guibg=NONE
highlight asmComment guifg=#737aa2
highlight asmNumber guifg=#ff9e64
highlight asmRegister guifg=#bb9af7
highlight asmDirective guifg=#7dcfff
highlight asmLabel guifg=#e0af68
highlight asmOpcode guifg=#7aa2f7
highlight StatusLine gui=NONE guifg=#c0caf5 guibg=#292e42
"""

work = tempfile.TemporaryDirectory()
DIR = work.name
TMUX = ["tmux", "-L", f"asmlings-demo-{os.getpid()}", "-f", "/dev/null"]
frames = []                             # (picture, seconds)


def tmux(*args):
    return subprocess.run([*TMUX, *args], check=True, capture_output=True,
                          text=True).stdout


def draw(line, x, y):
    """One line of a screen, with its colours, as SVG."""
    out, color, back, bold, column = [], TEXT, None, False, 0
    for part in re.split(r"(\x1b\[[\d;:]*m)", line):
        code = re.fullmatch(r"\x1b\[([\d;:]*)m", part)
        if code:
            codes = re.split("[;:]", code[1] or "0")
            while codes:
                c = codes.pop(0)
                if c in ("38", "48"):
                    assert codes.pop(0) == "2", line
                    rgb = "#%02x%02x%02x" % tuple(int(v) for v in codes[:3])
                    del codes[:3]
                    color, back = (rgb, back) if c == "38" else (color, rgb)
                elif c in ("", "0"):
                    color, back, bold = TEXT, None, False
                elif c == "1":
                    bold = True
                elif c == "2":
                    color = GREY
                elif c == "39":
                    color = TEXT
                elif c == "49":
                    back = None
                elif c in COLORS:
                    color = COLORS[c]
            continue
        if not part:
            continue
        left = x + column * W
        if back:
            out.append(f'<rect x="{left}" y="{y}" width="{len(part) * W}" '
                       f'height="{H}" fill="{back}"/>')
        if part.strip():
            # one text per word keeps the columns straight
            for word in re.finditer(r"\S+", part):
                out.append(f'<text x="{left + word.start() * W}" '
                           f'y="{y + 15}" fill="{color}"'
                           + (' font-weight="bold"' if bold else "")
                           + f">{html.escape(word[0])}</text>")
        column += len(part)
    return "".join(out)


def picture(active):
    """Both screens as they are now, with the cursor in the active one."""
    width, height = (LEFT + RIGHT + 1) * W + 2 * PAD, ROWS * H + 2 * PAD
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" '
           f'height="{height}" xml:space="preserve" '
           f'font-family="JetBrains Mono" font-size="15" '
           f'style="font-variant-ligatures:none">'
           f'<rect width="100%" height="100%" fill="{BACK}"/>'
           f'<rect x="{PAD + LEFT * W + W // 2}" width="1" height="100%" '
           f'fill="#3b4261"/>']
    for pane, start in ((0, 0), (1, LEFT + 1)):
        x = PAD + start * W
        if pane == active:
            cx, cy, shown = tmux("display", "-p", "-t", f":.{pane}",
                                 "#{cursor_x} #{cursor_y} #{cursor_flag}"
                                 ).split()
            if shown == "1":
                out.append(f'<rect x="{x + int(cx) * W}" '
                           f'y="{PAD + int(cy) * H}" width="{W}" '
                           f'height="{H}" fill="#565f89"/>')
        text = tmux("capture-pane", "-e", "-N", "-p", "-t", f":.{pane}")
        for i, line in enumerate(text.split("\n")[:ROWS]):
            out.append(draw(line, x, PAD + i * H))
    return "".join(out) + "</svg>"


def show(pane, seconds):
    new = picture(pane)
    if frames and frames[-1][0] == new:
        frames[-1][1] += seconds
    else:
        frames.append([new, seconds])


def press(pane, *keys, wait=0.08, seconds=0.09):
    """Press keys one after the other, and film each one."""
    for key in keys:
        tmux("send-keys", "-t", f":.{pane}", key)
        time.sleep(wait)
        show(pane, seconds)


def write(pane, text):
    for letter in text:
        tmux("send-keys", "-t", f":.{pane}", "-l", letter)
        time.sleep(0.06)
        show(pane, 0.09)


def until(text, pane=1):
    for _ in range(100):
        if text in tmux("capture-pane", "-p", "-t", f":.{pane}"):
            return time.sleep(0.2)
        time.sleep(0.05)
    raise SystemExit(f"{text!r} never appeared")


# A copy of the project, where the exercises before this one are solved
for name in ("exercises", "solutions", "hints", "expected", "scripts",
             "c_helpers"):
    shutil.copytree(f"{ROOT}/{name}", f"{DIR}/{name}")
shutil.copy(f"{ROOT}/asmlings", DIR)
for name in sorted(os.listdir(f"{DIR}/solutions"))[:7]:
    shutil.copy(f"{DIR}/solutions/{name}", f"{DIR}/exercises/{name}")

# The first part of the film: one line to write
with open(f"{DIR}/exercises/02_exit_code.s") as f:
    solution = f.read()
line = re.search(r"^ *movq \$42.*\n", solution, re.M)[0]
with open(f"{DIR}/exercises/02_exit_code.s", "w") as f:
    f.write(solution.replace(line, ""))

# The project is at its first step: only the first line of the card is there
CARD = f"{DIR}/exercises/07_card.s"
with open(CARD) as f:
    solution = f.read()
first, *others = re.findall(r"^ *\.ascii .*\n", solution, re.M)
assert len(others) == 2
with open(CARD, "w") as f:
    f.write(solution.replace("".join(others), ""))
with open(f"{DIR}/vimrc", "w") as f:
    f.write(VIMRC)

SHELL = "env PS1='$ ' HISTFILE= bash --norc --noprofile"
try:
    tmux("new-session", "-d", "-x", str(LEFT + RIGHT + 1), "-y", str(ROWS),
         "-c", DIR, SHELL)
    tmux("set", "-g", "status", "off")
    tmux("set", "-g", "escape-time", "0")
    tmux("set", "-g", "default-terminal", "tmux-256color")
    tmux("resize-window", "-x", str(LEFT + RIGHT + 1), "-y", str(ROWS))
    tmux("split-window", "-h", "-l", str(RIGHT), "-c", DIR, SHELL)
    tmux("respawn-pane", "-k", "-t", ":.0", "-c", DIR,
         "vim -u vimrc '+/^# TASK' '+normal! zt' '+/movq' exercises/02_exit_code.s")
    until("syscall", 0)
    until("$")

    # start asmlings: it says what is missing, without calling it a mistake
    show(1, 1)
    write(1, "./asmlings")
    press(1, "Enter", wait=0)
    until("Your turn")
    until("quit")
    show(None, 3)

    # a missing $: asmlings shows the line, and why
    press(0, "o", seconds=0.3)
    write(0, "movq 42, %rdi")
    press(0, "Escape", seconds=0.4)
    write(0, ":w")
    press(0, "Enter", wait=0.12, seconds=0.3)
    until("Crashed")
    until("quit")
    show(0, 4)
    press(0, "F", "4", "i")
    write(0, "$")
    press(0, "Escape", seconds=0.4)
    write(0, ":w")
    press(0, "Enter", wait=0.12, seconds=0.3)
    until("Exercise passed")
    until("quit")
    show(0, 2.5)

    # the next one is a project
    tmux("send-keys", "-t", ":.1", "n")
    until("Project, Card")
    until("quit")
    tmux("send-keys", "-t", ":.0", "-l", ":e exercises/07_card.s")
    tmux("send-keys", "-t", ":.0", "Enter")
    tmux("send-keys", "-t", ":.0", "-l", "/^# TASK")
    tmux("send-keys", "-t", ":.0", "Enter", "z", "t")
    tmux("send-keys", "-t", ":.0", "-l", "/ascii")
    tmux("send-keys", "-t", ":.0", "Enter")
    tmux("send-keys", "-t", ":.0", "-l", ":echo")
    tmux("send-keys", "-t", ":.0", "Enter")
    until("Add the two other lines", 0)
    show(None, 3.5)

    # one more line: closer
    press(0, "o", seconds=0.3)
    write(0, others[0].strip())
    press(0, "Escape", seconds=0.4)
    write(0, ":w")
    press(0, "Enter", wait=0.12, seconds=0.3)
    until("Wrong output")
    until("quit")
    show(0, 3)

    # the last one
    press(0, "o", seconds=0.3)
    write(0, others[1].strip())
    press(0, "Escape", seconds=0.4)
    write(0, ":w")
    press(0, "Enter", wait=0.12, seconds=0.3)
    until("Project done!")
    until("quit")
    show(0, 3)

    # the program is there to run
    tmux("send-keys", "-t", ":.1", "q")
    time.sleep(0.4)
    tmux("send-keys", "-t", ":.1", "clear", "Enter")
    time.sleep(0.3)
    show(1, 0.6)
    write(1, "./build/card")
    press(1, "Enter", wait=0.3, seconds=4)
finally:
    subprocess.run([*TMUX, "kill-server"], capture_output=True)

# only the font files: personal settings can replace one font with another
with open(f"{DIR}/fonts.conf", "w") as f:
    f.write("<fontconfig><dir>/usr/share/fonts</dir>"
            '<dir prefix="xdg">fonts</dir>'
            f"<cachedir>{DIR}/cache</cachedir></fontconfig>")
FONTS = {**os.environ, "FONTCONFIG_FILE": f"{DIR}/fonts.conf"}

command = ["magick", "-loop", "0"]
for i, (svg, seconds) in enumerate(frames):
    with open(f"{DIR}/{i:03d}.svg", "w") as f:
        f.write(svg)
    subprocess.run(["rsvg-convert", f"{DIR}/{i:03d}.svg", "-o",
                    f"{DIR}/{i:03d}.png"], check=True, env=FONTS)
    command += ["-delay", str(round(seconds * 100)), f"{DIR}/{i:03d}.png"]
subprocess.run([*command, "+dither", "-colors", "128", "-layers", "optimize",
                f"{ROOT}/demo/asmlings.gif"], check=True)
print(f"{len(frames)} pictures, {sum(s for _, s in frames):.0f} seconds, "
      f"{os.path.getsize(f'{ROOT}/demo/asmlings.gif') // 1024} KB")
