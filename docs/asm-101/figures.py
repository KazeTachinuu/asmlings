#!/usr/bin/env python3
"""Draw the figures of the course: figures/NAME-en.svg and figures/NAME-fr.svg.

Every text is either a string or an (english, french) pair. Coordinates are on
a 4 px grid, in a drawing 800 px wide.
"""
from html import escape
from pathlib import Path

OUT = Path(__file__).parent / "figures"
INK, MUTED, ACCENT, PAPER = "#161b2e", "#555e75", "#0b5cad", "#f5f7fb"
W, LEFT, RIGHT = 800, 32, 768
STYLE = """
.eb{font:700 13px 'Inter',sans-serif;letter-spacing:.06em;fill:#555e75}
.nm{font:600 16px 'Inter',sans-serif;fill:#161b2e}
.sb{font:500 13px 'Inter',sans-serif;fill:#555e75}
.cd{font:600 15px 'JetBrains Mono',monospace;fill:#161b2e}
.cs{font:500 13px 'JetBrains Mono',monospace;fill:#555e75}
.in{fill:#161b2e}
.ac{fill:#0b5cad}
"""
FILLS = {
    "plain": ("#ffffff", INK), "soft": ("#e9ecf2", MUTED),
    "focal": ("#dde8f4", ACCENT), "ghost": ("none", "#b4bac8"),
}


class Figure:
    def __init__(self, name, height, title, desc):
        self.name, self.height = name, height
        self.title, self.desc, self.parts = title, desc, []

    def text(self, x, y, content, cls="sb", anchor="start"):
        self.parts.append(("text", x, y, content, cls, anchor))

    def raw(self, svg):
        self.parts.append(("raw", svg))

    def box(self, x, y, w, h, kind="plain", rx=6):
        fill, stroke = FILLS[kind]
        dash = ' stroke-dasharray="4,4"' if kind == "ghost" else ""
        self.raw(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" '
                 f'fill="{fill}" stroke="{stroke}"{dash}/>')

    def node(self, x, y, w, h, name, sub=None, kind="plain", cls="nm",
             subcls="sb", rx=6):
        self.box(x, y, w, h, kind, rx)
        middle = y + h / 2 + 5
        self.text(x + w / 2, middle - (10 if sub else 0), name, cls, "middle")
        if sub:
            self.text(x + w / 2, middle + 12, sub, subcls, "middle")

    def arrow(self, x1, y1, x2, y2, accent=False):
        color, marker = (ACCENT, "aa") if accent else (MUTED, "a")
        self.raw(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" '
                 f'stroke="{color}" stroke-width="1.4" '
                 f'marker-end="url(#{marker})"/>')

    def write(self, lang):
        pick = lambda t: t[lang == "fr"] if isinstance(t, tuple) else t
        slug = f"{self.name}-{lang}"
        body = []
        for part in self.parts:
            if part[0] == "raw":
                body.append(part[1])
            else:
                _, x, y, content, cls, anchor = part
                body.append(f'<text x="{x:g}" y="{y:g}" class="{cls}" '
                            f'text-anchor="{anchor}">'
                            f'{escape(pick(content))}</text>')
        marker = "".join(
            f'<marker id="{i}" markerWidth="8" markerHeight="6" refX="7" '
            f'refY="3" orient="auto"><polygon points="0 0, 8 3, 0 6" '
            f'fill="{c}"/></marker>' for i, c in (("a", MUTED), ("aa", ACCENT)))
        (OUT / f"{slug}.svg").write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" '
            f'viewBox="0 0 {W} {self.height}" role="img" '
            f'aria-labelledby="{slug}-title {slug}-desc">\n'
            f'<title id="{slug}-title">{escape(pick(self.title))}</title>\n'
            f'<desc id="{slug}-desc">{escape(pick(self.desc))}</desc>\n'
            f'<defs><style>{STYLE}</style>{marker}</defs>\n'
            f'<rect width="{W}" height="{self.height}" rx="8" fill="{PAPER}"/>\n'
            + "\n".join(body) + "\n</svg>\n")


def forms():
    f = Figure("forms", 288, ("One line of C, three forms",
                              "Une ligne de C, trois formes"),
               ("return a + b in C becomes two assembly instructions, leaq "
                "and ret. Each one becomes a few bytes of machine code.",
                "return a + b en C devient deux instructions assembleur, leaq "
                "et ret. Chacune devient quelques octets de code machine."))
    left, right = (232, 336), (584, 184)
    for y, name, sub in (
            (24, "C", ("you write it", "vous l'écrivez")),
            (120, ("Assembly", "Assembleur"),
             ("one line per instruction", "une ligne par instruction")),
            (216, ("Machine code", "Code machine"),
             ("the CPU runs it", "le processeur l'exécute"))):
        f.text(LEFT, y + 20, name, "nm")
        f.text(LEFT, y + 40, sub)
    f.node(232, 24, 536, 48, "return a + b;", cls="cd")
    for (x, w), code, data in ((left, "leaq (%rdi, %rsi), %rax", "48 8d 04 37"),
                               (right, "ret", "c3")):
        f.node(x, 120, w, 48, code, kind="focal", cls="cd")
        f.node(x, 216, w, 48, data, kind="soft", cls="cd")
        for y, tool in ((72, "gcc"), (168, "as")):
            f.arrow(x + w / 2, y + 4, x + w / 2, y + 44)
            f.text(x + w / 2 + 12, y + 28, tool, "cs ac")
    return f


def pipeline():
    f = Figure("pipeline", 144, ("Building a program", "Construire un programme"),
               ("as turns hello.s into hello.o, ld turns it into the program "
                "hello, and running it creates a process.",
                "as transforme hello.s en hello.o, ld en fait le programme "
                "hello, et le lancer crée un processus."))
    nodes = [("hello.s", ("your text", "votre texte"), "plain", "cd"),
             ("hello.o", ("machine code", "code machine"), "plain", "cd"),
             ("hello", ("a program", "un programme"), "focal", "cd"),
             (("Process", "Processus"), ("running", "en cours"), "soft", "nm")]
    for i, tool in enumerate(("as", "ld", "./hello")):
        x = 168 + i * 200
        f.arrow(x, 80, x + 62, 80)
        f.text(x + 32, 64, tool, "cs ac", "middle")
    for i, (name, sub, kind, cls) in enumerate(nodes):
        f.node(LEFT + i * 200, 40, 136, 72, name, sub, kind, cls)
    return f


def registers():
    f = Figure("registers", 236, ("Parts of a register", "Parties d'un registre"),
               ("rax is 64 bits wide; eax is its lower 32 bits, ax its lower "
                "16, and ah and al the two bytes of ax.",
                "rax fait 64 bits ; eax en est les 32 bits bas, ax les 16 bits "
                "bas, et ah et al les deux octets de ax."))
    at = lambda bit: RIGHT - bit * 11.5
    for bit in (64, 32, 16, 8, 0):
        f.raw(f'<line x1="{at(bit):g}" y1="44" x2="{at(bit):g}" y2="212" '
              f'stroke="#c9cfdb" stroke-dasharray="3,4"/>')
        f.text(at(bit), 34, str(bit), "cs",
               {64: "start", 0: "end"}.get(bit, "middle"))
    for row, (high, low, name, kind) in enumerate((
            (64, 0, "%rax", "plain"), (32, 0, "%eax", "focal"),
            (16, 0, "%ax", "plain"), (16, 8, "%ah", "plain"))):
        f.node(at(high), 48 + row * 42, at(low) - at(high), 34, name,
               kind=kind, cls="cd", rx=4)
    f.node(at(8), 174, 92, 34, "%al", cls="cd", rx=4)
    for row, size in enumerate(("64 bits", "32 bits", "16 bits",
                                ("8 bits each", "8 bits chacun"))):
        if row:
            f.text(at((64, 32, 16, 16)[row]) - 16, 70 + row * 42, size, "sb", "end")
    return f


def division():
    f = Figure("division", 232, ("What divq does", "Ce que fait divq"),
               ("divq divides the number held in rdx and rax by its operand, "
                "and puts the quotient in rax and the remainder in rdx.",
                "divq divise le nombre contenu dans rdx et rax par son "
                "opérande, et met le quotient dans rax et le reste dans rdx."))
    f.text(LEFT, 40, ("BEFORE", "AVANT"), "eb")
    f.text(560, 40, ("AFTER", "APRÈS"), "eb")
    f.node(LEFT, 56, 120, 64, "%rdx", "0", cls="cd", subcls="cs", rx=4)
    f.node(152, 56, 120, 64, "%rax", "100", cls="cd", subcls="cs", rx=4)
    f.text(152, 140, ("the number to divide", "le nombre à diviser"), "sb", "middle")
    f.node(LEFT, 156, 240, 48, "%rcx = 7", cls="cd", kind="soft", rx=4)
    f.arrow(272, 88, 342, 88)
    f.raw(f'<path d="M272,180 H408 Q416,180 416,172 V122" fill="none" '
          f'stroke="{MUTED}" stroke-width="1.4" marker-end="url(#a)"/>')
    f.text(424, 164, ("the divisor", "le diviseur"), "sb")
    f.node(344, 56, 144, 64, "divq %rcx", kind="focal", cls="cd")
    f.arrow(488, 88, 558, 88)
    f.node(560, 56, 208, 64, "%rax = 14", ("quotient", "quotient"), cls="cd", rx=4)
    f.node(560, 140, 208, 64, "%rdx = 2", ("remainder", "reste"), cls="cd", rx=4)
    f.raw(f'<path d="M488,104 H516 Q524,104 524,112 V164 Q524,172 532,172 H558" '
          f'fill="none" stroke="{MUTED}" stroke-width="1.4" marker-end="url(#a)"/>')
    return f


def memory():
    f = Figure("memory", 424, ("Memory of a program", "Mémoire d'un programme"),
               ("From high to low addresses: the stack, free space, the heap, "
                "then the bss, data, rodata and text sections.",
                "Des adresses hautes aux basses : la pile, un espace libre, le "
                "tas, puis les sections bss, data, rodata et text."))
    f.text(LEFT, 44, ("HIGH", "HAUTES"), "eb")
    f.text(LEFT, 60, ("ADDRESSES", "ADRESSES"), "eb")
    f.text(LEFT, 376, ("LOW", "BASSES"), "eb")
    f.text(LEFT, 392, ("ADDRESSES", "ADRESSES"), "eb")
    bands = [
        (28, ("Stack", "Pile"), "nm", "focal",
         ("return addresses, local variables", "adresses de retour, variables locales")),
        (180, ("Heap", "Tas"), "nm", "plain",
         ("memory asked for while running", "mémoire demandée en cours de route")),
        (224, ".bss", "cd", "soft",
         ("variables that start at zero", "variables qui commencent à zéro")),
        (268, ".data", "cd", "soft",
         ("variables with a starting value", "variables avec une valeur de départ")),
        (312, ".rodata", "cd", "soft",
         ("constants and strings", "constantes et chaînes")),
        (356, ".text", "cd", "soft", ("your instructions", "vos instructions")),
    ]
    f.box(152, 72, 616, 100, "ghost", 4)
    f.text(460, 127, ("free", "libre"), "sb", "middle")
    f.arrow(212, 72, 212, 112, accent=True)
    f.arrow(212, 176, 212, 136)
    f.text(232, 96, ("grows down", "grandit vers le bas"), "sb ac")
    f.text(232, 158, ("grows up", "grandit vers le haut"), "sb")
    for y, name, cls, kind, what in bands:
        f.box(152, y, 616, 40, kind, 4)
        f.text(172, y + 25, name, cls)
        f.text(748, y + 25, what, "sb", "end")
    return f


def byte_order():
    f = Figure("byte-order", 188, ("Order of the bytes", "Ordre des octets"),
               ("The value 0x0A0B is stored with its lowest byte, 0B, first.",
                "La valeur 0x0A0B est rangée avec son octet le plus bas, 0B, "
                "en premier."))
    f.text(LEFT, 40, "value: .quad 0x0A0B", "cd")
    for i, byte in enumerate(("0B", "0A") + ("00",) * 6):
        f.node(LEFT + i * 92, 60, 92, 48, byte, cls="cd", rx=0,
               kind="focal" if i == 0 else "plain")
        f.text(78 + i * 92, 128, "value" if i == 0 else f"+{i}", "cs", "middle")
    f.text(LEFT, 164, ("lowest byte first", "l'octet le plus bas en premier"), "sb ac")
    f.text(RIGHT, 164, ("higher addresses", "adresses plus hautes"), "sb", "end")
    f.arrow(304, 160, 600, 160)
    return f


def push_pop():
    f = Figure("push-pop", 232, ("Pushing and popping", "Empiler et dépiler"),
               ("Pushing 42 then 99 moves rsp down by 8 each time; popping "
                "takes 99 back and moves rsp up.",
                "Empiler 42 puis 99 descend rsp de 8 à chaque fois ; dépiler "
                "reprend 99 et remonte rsp."))
    states = [(("at first", "au départ"), ["..."]), ("pushq $42", ["...", "42"]),
              ("pushq $99", ["...", "42", "99"]), ("popq %rax", ["...", "42"])]
    for i, (title, values) in enumerate(states):
        x = 88 + i * 190
        f.text(x + 55, 44, title, "sb" if i == 0 else "cd", "middle")
        for row in range(3):
            y = 64 + row * 40
            if row >= len(values):
                f.box(x, y, 110, 40, "ghost", 0)
            else:
                f.node(x, y, 110, 40, values[row], cls="cd", rx=0,
                       kind="focal" if row == len(values) - 1 else "plain")
        y = 84 + (len(values) - 1) * 40
        f.arrow(x - 24, y, x - 2, y, accent=True)
        f.text(x - 28, y + 4, "%rsp", "cs ac", "end")
    f.text(88, 212, ("Addresses go down as the stack grows.",
                     "Les adresses diminuent quand la pile grandit."), "sb")
    return f


def call_ret():
    f = Figure("call-ret", 268, ("Call and return", "Appel et retour"),
               ("call pushes the address of the next instruction and jumps to "
                "the function; ret pops that address and jumps back to it.",
                "call empile l'adresse de l'instruction suivante et saute à la "
                "fonction ; ret dépile cette adresse et y retourne."))
    f.text(LEFT, 40, ("THE CALLER", "L'APPELANT"), "eb")
    f.text(504, 40, ("THE FUNCTION", "LA FONCTION"), "eb")
    f.arrow(296, 80, 502, 80, accent=True)
    f.arrow(504, 212, 298, 212)
    f.text(400, 64, ("1. pushes, then jumps", "1. empile, puis saute"), "sb ac", "middle")
    f.text(400, 196, ("2. pops, and comes back", "2. dépile, et revient"), "sb", "middle")
    f.node(LEFT, 56, 264, 48, "call add", kind="focal", cls="cd")
    f.node(LEFT, 188, 264, 48, "movq %rax, %rdi", cls="cd")
    f.text(164, 142, ("the pushed address", "l'adresse empilée"), "sb", "middle")
    f.text(164, 160, ("is the one of this line", "est celle de cette ligne"), "sb", "middle")
    f.node(504, 56, 264, 48, "add:", cls="cd")
    f.node(504, 122, 264, 48, "leaq (%rdi, %rsi), %rax", cls="cd")
    f.node(504, 188, 264, 48, "ret", cls="cd")
    return f


def cells(f, x, y, w, rows, h=44):
    """Memory cells: (content, class, left note, right note, focal)"""
    for i, (content, cls, before, after, focal) in enumerate(rows):
        top = y + i * h
        f.node(x, top, w, h, content, cls=cls, rx=0,
               kind="focal" if focal else "plain")
        f.text(x - 16, top + h / 2 + 5, before, "cs", "end")
        f.text(x + w + 16, top + h / 2 + 5, after, "sb ac" if focal else "sb")


def frame():
    f = Figure("frame", 352, ("The stack frame", "Le cadre de pile"),
               ("From high to low addresses: arguments 8 and 7, the return "
                "address, the saved rbp that rbp points to, and two locals.",
                "Des adresses hautes aux basses : les arguments 8 et 7, "
                "l'adresse de retour, le rbp sauvé que pointe rbp, et deux "
                "variables locales."))
    f.text(LEFT, 36, ("HIGH ADDRESSES", "ADRESSES HAUTES"), "eb")
    f.text(LEFT, 332, ("LOW ADDRESSES", "ADRESSES BASSES"), "eb")
    caller = ("pushed by the caller", "empilé par l'appelant")
    cells(f, 232, 44, 236, [
        (("8th argument", "8e argument"), "nm", "24(%rbp)", caller, False),
        (("7th argument", "7e argument"), "nm", "16(%rbp)", caller, False),
        (("return address", "adresse de retour"), "nm", "8(%rbp)",
         ("pushed by call", "empilée par call"), False),
        (("saved %rbp", "%rbp sauvé"), "nm", "(%rbp)",
         ("%rbp points here", "%rbp pointe ici"), True),
        (("first local", "1re variable"), "nm", "-8(%rbp)", "", False),
        (("second local", "2e variable"), "nm", "-16(%rbp)",
         ("%rsp points here", "%rsp pointe ici"), False)])
    return f


def recursion():
    f = Figure("recursion", 264, ("The stack during a recursion",
                                  "La pile pendant une récursion"),
               ("Each call of power_of_two adds a return address and its own "
                "n to the stack: 2, then 1, until n is 0.",
                "Chaque appel de power_of_two ajoute à la pile une adresse de "
                "retour et son propre n : 2, puis 1, jusqu'à ce que n soit 0."))
    back = ("return address", "adresse de retour")
    call = lambda n: (f"call with n = {n}", f"appel avec n = {n}")
    cells(f, 232, 24, 236, [
        (back, "nm", "", call(2), False),
        ("2", "cd", "", ("n, saved by this call", "n, sauvé par cet appel"), False),
        (back, "nm", "", call(1), False),
        ("1", "cd", "", ("n, saved by this call", "n, sauvé par cet appel"), False),
        (back, "nm", "%rsp", call(0), True)])
    return f


def cache_line():
    f = Figure("cache-line", 232, ("Why alignment matters",
                                   "Pourquoi aligner"),
               ("A 16-byte value at address 0x30 is inside one cache line. At "
                "address 0x38, it is split between two lines.",
                "Une valeur de 16 octets à l'adresse 0x30 tient dans une ligne "
                "de cache. À l'adresse 0x38, elle est coupée entre deux lignes."))
    f.text(328, 32, ("CACHE LINE", "LIGNE DE CACHE"), "eb", "middle")
    f.text(624, 32, ("NEXT LINE", "LIGNE SUIVANTE"), "eb", "middle")
    whole, half = ("16 bytes", "16 octets"), ("8 bytes", "8 octets")
    for y, start, name, result, parts in (
            (52, "0x30", ("Aligned", "Alignée"),
             ("1 line to read", "1 ligne à lire"), ((328, 148, whole),)),
            (144, "0x38", ("Misaligned", "Décalée"),
             ("2 lines to read", "2 lignes à lire"),
             ((402, 74, half), (476, 74, half)))):
        f.text(LEFT, y + 20, name, "nm")
        f.text(LEFT, y + 40, result)
        f.box(184, y, 292, 48, "plain", 0)
        f.box(476, y, 292, 48, "plain", 0)
        for x, w, size in parts:
            f.node(x, y, w, 48, size, kind="focal", cls="sb", rx=0)
        f.text(parts[0][0], y + 66, start, "cs", "middle")
        f.text(476, y + 66, "0x40", "cs", "middle")
        f.raw(f'<line x1="476" y1="{y - 8}" x2="476" y2="{y + 52}" '
              f'stroke="{ACCENT}" stroke-width="2.5"/>')
    return f


def alignment():
    f = Figure("alignment", 172, ("Stack alignment", "Alignement de la pile"),
               ("rsp goes from 0x1000 before the call to 0xff8 on entry, 0xff0 "
                "after one push, and 0xfe0 after reserving 16 bytes.",
                "rsp passe de 0x1000 avant l'appel à 0xff8 à l'entrée, 0xff0 "
                "après un push, et 0xfe0 après avoir réservé 16 octets."))
    states = [(("before", "avant"), "0x1000"), (("on entry", "à l'entrée"), "0xff8"),
              (("after a push", "après un push"), "0xff0"),
              (("ready to call", "prêt à appeler"), "0xfe0")]
    for i, op in enumerate(("call", "pushq", "subq $16")):
        x = 144 + i * 208
        f.arrow(x, 100, x + 94, 100)
        f.text(x + 48, 84, op, "cs ac", "middle")
    for i, (when, rsp) in enumerate(states):
        x, good = LEFT + i * 208, rsp.endswith("0")
        f.text(x + 56, 44, when, "sb", "middle")
        f.node(x, 60, 112, 80, rsp,
               ("aligned", "aligné") if good else ("misaligned", "décalé"),
               "plain" if good else "focal", "cd")
    return f


def syscall():
    f = Figure("syscall", 220, ("A system call", "Un appel système"),
               ("The program fills the registers and runs syscall; the kernel "
                "does the work and returns the result in rax.",
                "Le programme remplit les registres et exécute syscall ; le "
                "noyau fait le travail et renvoie le résultat dans rax."))
    f.text(LEFT, 40, ("YOUR PROGRAM", "VOTRE PROGRAMME"), "eb")
    f.text(504, 40, ("THE LINUX KERNEL", "LE NOYAU LINUX"), "eb")
    f.arrow(296, 96, 502, 96, accent=True)
    f.arrow(504, 156, 298, 156)
    f.text(400, 80, "syscall", "cd ac", "middle")
    f.text(400, 140, ("result in %rax", "résultat dans %rax"), "sb", "middle")
    f.box(LEFT, 56, 264, 132)
    for i, (reg, what) in enumerate((("%rax", ("number", "numéro")),
                                     ("%rdi", ("1st argument", "1er argument")),
                                     ("%rsi", ("2nd argument", "2e argument")),
                                     ("%rdx", ("3rd argument", "3e argument")))):
        f.text(56, 86 + i * 28, reg, "cd")
        f.text(272, 86 + i * 28, what, "sb", "end")
    f.node(504, 56, 264, 132, ("Runs the call", "Exécute l'appel"),
           ("files, screen, memory", "fichiers, écran, mémoire"), "soft")
    return f


def start():
    f = Figure("start", 224, ("The stack at the start", "La pile au départ"),
               ("When ./greet World starts, rsp points to argc, followed by "
                "the addresses of ./greet and World, then a zero.",
                "Quand ./greet World démarre, rsp pointe sur argc, suivi des "
                "adresses de ./greet et World, puis d'un zéro."))
    address = lambda s: (f"address of {s}", f"adresse de {s}")
    cells(f, 232, 24, 236, [
        ("0", "cd", "24(%rsp)", ("end of the list", "fin de la liste"), False),
        ("argv[1]", "cd", "16(%rsp)", address('"World"'), False),
        ("argv[0]", "cd", "8(%rsp)", address('"./greet"'), False),
        ("argc = 2", "cd", "(%rsp)", ("%rsp points here", "%rsp pointe ici"), True)])
    return f


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for draw in (forms, pipeline, registers, division, memory, byte_order,
                 push_pop, call_ret, frame, recursion, cache_line, alignment,
                 syscall, start):
        for lang in ("en", "fr"):
            draw().write(lang)
