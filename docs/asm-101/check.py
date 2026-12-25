"""Check the examples of the course: python3 docs/asm-101/check.py

Every block of assembly must assemble. When an example is given in C and in
assembly, both are built and run, and must do the same thing.
"""
import os
import re
import subprocess
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
TEXT = open(f"{HERE}/course.typ").read()
ASM = re.findall(r"```asm\n(.*?)```", TEXT, re.S)
C = re.findall(r"```c\n(.*?)```", TEXT, re.S)
DIR = tempfile.TemporaryDirectory()
HEAD = """#define _GNU_SOURCE
#include <fcntl.h>
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>
"""


def find(blocks, text):
    found = [b for b in blocks if text in b]
    assert len(found) == 1, f"{len(found)} blocks contain {text!r}"
    return found[0]


def sh(command, stdin=b""):
    r = subprocess.run(command, shell=True, cwd=DIR.name, input=stdin,
                       capture_output=True, timeout=20)
    return r.returncode, r.stdout, r.stderr


def build(command):
    code, _, errors = sh(command)
    assert code == 0, f"{command}\n{errors.decode()}"


def write(name, text):
    with open(f"{DIR.name}/{name}", "w") as f:
        f.write(text)


def same(name, c, asm, stdin=b"", libc=False):
    """Two whole programs: same output, same exit code."""
    write("c.c", HEAD + c)
    write("a.s", asm)
    build("gcc -w -O1 c.c -o c")
    build("gcc a.s -o a" if libc else "as a.s -o a.o && ld a.o -o a")
    a, b = sh("./c", stdin), sh("./a", stdin)
    assert a[:2] == b[:2], f"{name}: C gives {a[:2]}, assembly gives {b[:2]}"
    return b


def main_of(body):
    return "int main(void) {\n" + body + "\n}\n"


def functions():
    """Each function, called with the same values in both languages."""
    names = ["absolute", "sum_to", "length", "total", "add_score",
             "add_locals", "add_last_two", "power_of_two"]
    c = [find(C, f"{n}(") for n in names]
    # the example of add_last_two starts with the code of its caller
    asm = [("call_last_two:\n" if n == "add_last_two" else "")
           + next(b for b in ASM if re.search(rf"^{n}:", b, re.M))
           for n in names]
    # pieces of code become functions
    c += ["void divide(long *r) {" + find(C, "= 100 / 7")
          + "r[0] = quotient; r[1] = remainder; }",
          "void divide_signed(long *r) {" + find(C, "= -100 / 7")
          + "r[0] = quotient; r[1] = remainder; }",
          "long call_last_two(void)"
          "{ return add_last_two(1, 2, 3, 4, 5, 6, 70, 80); }",
          "int open_file(char *path) {" + find(C, "openat(") + "return fd; }",
          "char *map(void) {" + find(C, "mmap(") + "return p; }"]
    store = "    movq %rax, (%rdi)\n    movq %rdx, 8(%rdi)\n    ret\n"
    asm += ["divide:\n" + find(ASM, "movq $100, %rax") + store,
            "divide_signed:\n" + find(ASM, "movq $-100, %rax") + store,
            "open_file:\n" + find(ASM, "SYS_openat = 257\n").replace(
                "leaq path(%rip), %rsi", "movq %rdi, %rsi").replace(
                "movq $AT_FDCWD, %rdi\n    movq %rdi, %rsi",
                "movq %rdi, %rsi\n    movq $AT_FDCWD, %rdi") + "    ret\n",
            "map:\n" + find(ASM, "SYS_mmap = 9") + "    ret\n"]
    write("fc.c", HEAD + "\n".join(c))
    labels = re.findall(r"^([a-z]\w*):", "\n".join(asm), re.M)
    write("fa.s", ".text\n.global " + ", ".join(labels) + "\n"
          + "\n".join(asm) + '\n.section .note.GNU-stack,"",@progbits\n')
    build("gcc -w -O1 -fno-builtin -c fc.c && as fa.s -o fa.o")
    for name in labels:
        build(f"objcopy --redefine-sym {name}=c_{name} fc.o")
        build(f"objcopy --redefine-sym {name}=a_{name} fa.o")
    write("t.c", HEAD + r"""
#include <assert.h>
#include <stddef.h>
#include <string.h>
#include <sys/stat.h>
struct player { int id; long score; };
#define BOTH(type, name, args) type c_##name args; type a_##name args
BOTH(long, absolute, (long)); BOTH(long, sum_to, (long));
BOTH(long, length, (char *)); BOTH(long, total, (long *, long));
BOTH(long, add_score, (struct player *, long)); BOTH(long, add_locals, (void));
BOTH(long, call_last_two, (void)); BOTH(long, power_of_two, (long));
BOTH(void, divide, (long *)); BOTH(void, divide_signed, (long *));
BOTH(int, open_file, (char *)); BOTH(char *, map, (void));
#define SAME(name, ...) assert(c_##name(__VA_ARGS__) == a_##name(__VA_ARGS__))
int main(void) {
    for (long n = 0; n < 60; n++) {
        SAME(absolute, n); SAME(absolute, -n);
        SAME(sum_to, n); SAME(power_of_two, n);
    }
    char *text[] = {"", "a", "Hello", "caf\xc3\xa9"};
    for (int i = 0; i < 4; i++) SAME(length, text[i]);
    long a[] = {10, -20, 30, 1L << 40};
    for (long n = 0; n <= 4; n++) SAME(total, a, n);
    struct player p = {7, 40}, q = p;
    assert(c_add_score(&p, 2) == a_add_score(&q, 2));
    assert(q.score == 42 && q.id == 7 && offsetof(struct player, score) == 8);
    SAME(add_locals); SAME(call_last_two);
    long x[2], y[2];
    c_divide(x); a_divide(y); assert(!memcmp(x, y, 16) && y[0] == 14);
    c_divide_signed(x); a_divide_signed(y);
    assert(!memcmp(x, y, 16) && y[0] == -14 && y[1] == -2);
    umask(0);
    struct stat s;
    int fc = c_open_file("c.txt"), fa = a_open_file("a.txt");
    assert(fc > 2 && fa > 2 && write(fa, "x", 1) == 1);
    assert(!stat("a.txt", &s) && (s.st_mode & 0777) == 0644 && s.st_size == 1);
    a_open_file("a.txt"); assert(!stat("a.txt", &s) && s.st_size == 0);
    char *m = c_map(), *n = a_map();
    assert(m != MAP_FAILED && n != MAP_FAILED && n[0] == 0);
    n[4095] = 1;
}
""")
    build("gcc -w t.c fc.o fa.o -o t && ./t")


def programs():
    assert "_exit(0);\n" in C
    same("exit", main_of("_exit(0);"), find(ASM, "    movq $0, %rdi\n"))
    hello = same("hello", main_of(find(C, 'write(STDOUT_FILENO, "Hello')),
                 find(ASM, 'message: .ascii "Hello'))
    assert hello[1] == b"Hello\n"
    printf = same("printf", find(C, "printf("), find(ASM, "call printf@PLT"),
                  libc=True)
    assert printf[1] == b"Hello has 5 letters\n"
    same("fflush", 'int main(void) { printf("x");' + find(C, "fflush")
         + "_exit(0); }",
         ".global main\nmain:\n    pushq %rbp\n    movl $'x', %edi\n"
         "    call putchar@PLT\n" + find(ASM, "call fflush@PLT")
         + "    xorl %edi, %edi\n    call _exit@PLT\n"
         '.section .note.GNU-stack,"",@progbits\n', libc=True)

    number_c, number = find(C, "print_number("), find(ASM, "movq $1234")
    for n in (0, 7, 10, 1234, 2**64 - 1):
        out = same("print_number",
                   number_c + main_of(f"print_number({n}UL); return 0;"),
                   number.replace("movq $1234", f"movabsq ${n}"))
        assert out[1] == b"%d\n" % n

    # the second program uses the function of the first
    function = ("SYS_write = 1\nSTDOUT = 1\nDIGITS = 20\n.section .bss\n"
                "buffer: .skip DIGITS + 1\n.section .text\n"
                + number[number.index("print_number:\n"):])
    lines_c = (number_c + "#define STDIN 0\n#define SIZE 4096\n"
               "char input[SIZE];\n" + main_of(
                   "long n, i, lines = 0;\n" + find(C, "read(STDIN")
                   + "print_number(lines); return 0;"))
    for text in (b"", b"no newline", b"\n", b"a\nb\n" * 5000):
        out = same("lines", lines_c, find(ASM, "input: .skip") + function,
                   text)
        assert out[1] == b"%d\n" % text.count(b"\n")
    assert sh("./a < .")[0] == 1, "reading a folder must fail"

    # the planted crash, then its fix
    total, crash = find(ASM, "total:\n"), find(ASM, "numbers: .quad")
    for load, code in (("movq", -11), ("leaq", 60)):
        write("sum.s", crash.replace("movq numbers", f"{load} numbers")
              + total)
        build("as sum.s -o sum.o && ld sum.o -o sum")
        got = subprocess.run([f"{DIR.name}/sum"]).returncode
        assert got == code, f"sum with {load}: {got}"

    write("main.c", find(C, "extern long add("))
    write("add.s", find(ASM, ".global add"))
    build("gcc main.c add.s -o main")
    assert sh("./main")[0] == 44


def code_of(source, intel=False):
    """The bytes of some instructions."""
    write("i.s", (".intel_syntax noprefix\n" if intel else "") + source + "\n")
    build("as i.s -o i.o && objcopy -O binary -j .text i.o i.bin")
    return open(f"{DIR.name}/i.bin", "rb").read()


def tables():
    """The instructions in the tables, and both columns of appendix A."""
    gdb = TEXT.index("<gdb>\n")
    lines = re.findall(r"^  \(`([a-z]+ [^`]*[%$][^`]*)`, t?\[", TEXT[:gdb], re.M)
    assert len(lines) >= 25
    for line in lines:
        code_of(line)
    pairs = re.findall(r"^  \(`(\w+ [^`]+)`, `([a-z]+ [^`]+)`\),", TEXT, re.M)
    assert len(pairs) >= 7
    for att, intel in pairs:
        assert code_of(att) == code_of(intel, True), (att, intel)
    assert code_of("leaq (%rdi, %rsi), %rax\nret").hex() == "488d0437c3"
    assert len(code_of("xorl %eax, %eax")) == 2
    assert len(code_of("movl $0, %eax")) == 5


for i, block in enumerate(ASM):
    write(f"{i}.s", block)
    build(f"as {i}.s -o /dev/null")
functions()
programs()
tables()
print(f"{len(ASM)} blocks of assembly and {len(C)} blocks of C: all correct")
