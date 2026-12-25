// The course, in English and French side by side so that they stay in step.
// Build both with: make docs
#import "style.typ": *

#let chapter(name) = context counter(heading).at(name).first()

#show: course.with(
  title: t[Assembly 101][Assembleur 101],
  subtitle: t[x86-64 on Linux, in AT&T syntax][x86-64 sous Linux, en syntaxe AT&T],
  author: "Hugo Sibony",
)

= #t[What Is Assembly?][Qu'est-ce que l'assembleur ?]

#lead(t[
  A processor only understands numbers. Each one asks for a small action: copy, add, compare, jump. This is machine code.

  Nobody wants to write #raw("48 8d 04 37", lang: "text"). Assembly gives each instruction a name, so that a human can read and write it:
][
  Un processeur ne comprend que des nombres. Chacun demande une petite action : copier, additionner, comparer, sauter. C'est le code machine.

  Personne ne veut écrire #raw("48 8d 04 37", lang: "text"). L'assembleur donne un nom à chaque instruction, pour qu'un humain puisse la lire et l'écrire :
])

#fig("forms", t[One line of C, two instructions, five bytes.][Une ligne de C, deux instructions, cinq octets.])

== #t[Why learn it][Pourquoi l'apprendre]

#rows(
  (t[Debugging][Déboguer], t[see exactly where and why a program crashes][voir exactement où et pourquoi un programme plante]),
  (t[Security][Sécurité], t[read a program when its source is not available][lire un programme dont on n'a pas le source]),
  (t[Performance][Performance], t[see what the compiler made of your code][voir ce que le compilateur a fait de votre code]),
  (t[Systems][Systèmes], t[write the parts of a kernel that C cannot express][écrire les parties d'un noyau que le C ne peut pas exprimer]),
)

== #t[One assembly per family of CPU][Un assembleur par famille de processeurs]

#lead(t[Each family has its own instructions and its own registers. Here is `a + b` on three of them:][Chaque famille a ses propres instructions et registres. Voici `a + b` sur trois familles :])

#processors(
  ("laptop", [x86-64], [Intel, AMD], t[PCs and servers][PC et serveurs],
    "leaq (%rdi, %rsi), %rax", "48 8d 04 37"),
  ("mobile-screen", [ARM64], [Apple, Qualcomm], t[phones and recent Macs][téléphones et Mac récents],
    "add x0, x0, x1", "00 00 01 8b"),
  ("microchip", [RISC-V], [SiFive, Espressif], t[small devices][petits appareils],
    "add a0, a0, a1", "33 05 b5 00"),
)

#t[A program built for one family does not run on another. This course covers x86-64.][Un programme construit pour une famille ne tourne pas sur une autre. Ce cours porte sur x86-64.]

= #t[From Text to Program][Du texte au programme]

== #t[Before you start][Avant de commencer]

#lead(t[You need Linux on an x86-64 processor, a text editor, and some knowledge of C. To install the tools on Debian or Ubuntu:][Il vous faut Linux sur un processeur x86-64, un éditeur de texte et quelques notions de C. Pour installer les outils sous Debian ou Ubuntu :])

```sh
sudo apt install binutils gcc gdb
```

== #t[Building a program][Construire un programme]

#rows(
  (t[`as`, the assembler][`as`, l'assembleur], t[translates each instruction into machine code][traduit chaque instruction en code machine]),
  (t[`ld`, the linker][`ld`, l'éditeur de liens], t[combines the results into a program][réunit les résultats en un programme]),
)

#fig("pipeline", t[The build steps.][Les étapes de construction.])

```sh
as hello.s -o hello.o
ld hello.o -o hello
./hello
echo $?
```

#t[
  The last command shows the exit code of the program, a number from 0 to 255. By convention, 0 means success.
][
  La dernière commande affiche le code de sortie du programme, un nombre de 0 à 255. Par convention, 0 signifie succès.
]

#pagebreak(weak: true)
== #t[The smallest program][Le plus petit programme]

#lead(t[Numbers with a meaning get a name, like a `#define` in C:][Les nombres qui ont un sens reçoivent un nom, comme un `#define` en C :])

#annotated(```asm
.global _start

SYS_exit = 60

.section .text
_start:
    movq $SYS_exit, %rax
    movq $0, %rdi
    syscall
```, (
  "1": t[makes the label visible to the linker][rend l'étiquette visible pour `ld`],
  "3": t[a name for the number][un nom pour le nombre],
  "5": t[what follows is code][ce qui suit est du code],
  "6": t[a label. The program starts here][une étiquette. Le programme démarre ici],
  "7": t[which system call][quel appel système],
  "8": t[its argument: the exit code][son argument : le code de sortie],
  "9": t[call the kernel][appelle le noyau],
), c: ```c
_exit(0);
```)

== #t[Sections and data][Sections et données]

#lead(t[Lines that start with a dot are directives. They are for the assembler, not for the CPU.][Les lignes qui commencent par un point sont des directives. Elles s'adressent à l'assembleur, pas au processeur.])

#rows(
  (`.section .data`, t[variables with a starting value][variables avec une valeur de départ]),
  (`.section .rodata`, t[constants, which cannot be changed][constantes, non modifiables]),
  (`.section .bss`, t[memory that starts at zero, not stored in the file][mémoire à zéro au départ, absente du fichier]),
  (`.quad 42`, t[a 64-bit value, 8 bytes][une valeur de 64 bits, 8 octets]),
  (`.long 42`, t[a 32-bit value, 4 bytes][une valeur de 32 bits, 4 octets]),
  (`.byte 42`, t[one byte][un octet]),
  (`.ascii "Hi"`, t[text, exactly these bytes][du texte, exactement ces octets]),
  (`.asciz "Hi"`, t[text followed by a zero byte, as C expects][du texte suivi d'un octet nul, comme en C]),
  (`.skip 256`, t[256 bytes of room][256 octets de place]),
)

#lead(t[Each section has its own rights. The CPU stops a program that breaks them:][Chaque section a ses propres droits. Le processeur arrête un programme qui ne les respecte pas :])

#rows(head: ([section], t[read][lire], t[write][écrire], t[run][exécuter]), cols: (1.6, 1, 1, 1),
  (`.text`, t[yes][oui], t[no][non], t[yes][oui]),
  (`.rodata`, t[yes][oui], t[no][non], t[no][non]),
  ([`.data`, `.bss`], t[yes][oui], t[yes][oui], t[no][non]),
)

= #t[Registers][Les registres]

#t[
  Registers are the CPU's own storage: 16 slots of 64 bits, much faster than memory. Almost every instruction reads or writes one.
][
  Les registres sont le stockage interne du processeur : 16 cases de 64 bits, bien plus rapides que la mémoire. Presque toutes les instructions en lisent ou en écrivent un.
]

== #t[Who does what][Qui fait quoi]

#lead(t[Most are interchangeable for the CPU. Their roles come from conventions, explained in chapter #chapter(<functions>).][La plupart sont équivalents pour le processeur. Leurs rôles viennent de conventions, expliquées au chapitre #chapter(<functions>).])

#rows(
  (`%rax`, t[result of a function, number of a system call][résultat d'une fonction, numéro d'un appel système]),
  (`%rdi`, t[1st argument][1#super[er] argument]),
  (`%rsi`, t[2nd argument][2#super[e] argument]),
  (`%rdx`, t[3rd argument, also used by divisions][3#super[e] argument, utilisé aussi par les divisions]),
  (`%rcx`, t[4th argument, often a counter][4#super[e] argument, souvent un compteur]),
  ([`%r8`, `%r9`], t[5th and 6th arguments][5#super[e] et 6#super[e] arguments]),
  ([`%r10`, `%r11`], t[free for short calculations][libres pour de petits calculs]),
  ([`%rbx`, `%r12` #t[to][à] `%r15`], t[keep their value across function calls][gardent leur valeur à travers les appels]),
  (`%rbp`, t[marks the frame of the current function][repère le cadre de la fonction en cours]),
  (`%rsp`, t[top of the stack][sommet de la pile]),
)

== #t[Parts of a register][Les parties d'un registre]

#lead(t[The lower part of a register has its own name. These are not separate registers: they share the same bits.][La partie basse d'un registre porte son propre nom. Ce ne sont pas des registres distincts : ils partagent les mêmes bits.])

#fig("registers", t[The names of `%rax`, drawn to scale. The numbers are bit positions.][Les noms de `%rax`, à l'échelle. Les nombres sont les positions des bits.])

#t[
  Writing to a 32-bit part clears the upper half of the register. Writing to an 8-bit or 16-bit part leaves the rest unchanged.
][
  Écrire dans une partie de 32 bits efface la moitié haute du registre. Écrire dans une partie de 8 ou 16 bits laisse le reste inchangé.
]

#lead(t[The other registers follow the same pattern:][Les autres registres suivent le même modèle :])

#rows(head: ([64 bits], [32 bits], [16 bits], [8 bits]),
  (`%rax`, `%eax`, `%ax`, `%al`),
  (`%rdi`, `%edi`, `%di`, `%dil`),
  (`%rsp`, `%esp`, `%sp`, `%spl`),
  (`%r8`, `%r8d`, `%r8w`, `%r8b`),
)

== #t[Numbers in a register][Les nombres dans un registre]

#lead(t[
  A register only holds bits. Hexadecimal is the short way to write them: one digit is exactly 4 bits, and two digits are one byte. It starts with `0x`.
][
  Un registre ne contient que des bits. L'hexadécimal est la façon courte de les écrire : un chiffre représente exactement 4 bits, et deux chiffres un octet. Il commence par `0x`.
])

#rows(head: (t[decimal][décimal], t[hexadecimal][hexadécimal], t[binary][binaire]),
  ([9], `0x09`, `0000 1001`),
  ([10], `0x0a`, `0000 1010`),
  ([15], `0x0f`, `0000 1111`),
  ([16], `0x10`, `0001 0000`),
  ([255], `0xff`, `1111 1111`),
)

#lead(t[The same bits can be read in two ways. The instruction decides which one:][Les mêmes bits peuvent se lire de deux façons. C'est l'instruction qui décide :])

#rows(head: ([], t[one byte holds][un octet contient], t[instructions][instructions]), cols: (1, 1.4, 1.4),
  (t[unsigned][non signé], t[0 to 255][0 à 255], [`divq`, `jb`, `ja`]),
  (t[signed][signé], t[-128 to 127][-128 à 127], [`idivq`, `jl`, `jg`]),
)

#lead(t[The highest bit is 1 in every negative number:][Le bit le plus haut vaut 1 dans tous les nombres négatifs :])

#rows(head: (t[one byte][un octet], t[unsigned][non signé], t[signed][signé]),
  (`0x00`, [0], [0]),
  (`0x7f`, [127], [127]),
  (`0x80`, [128], [-128]),
  (`0xff`, [255], [-1]),
)

#t[`0xff` + 1 gives `0x00`, just like -1 + 1 gives 0. One addition instruction works for both.][`0xff` + 1 donne `0x00`, comme -1 + 1 donne 0. La même addition marche pour les deux.]

= Instructions

== #t[Reading AT&T syntax][Lire la syntaxe AT&T]

#lead(t[
  AT&T syntax is the default of the GNU tools. The source comes first and the destination last. Intel syntax, described in appendix A, does the opposite.
][
  La syntaxe AT&T est celle des outils GNU. La source vient en premier et la destination en dernier. La syntaxe Intel, décrite dans l'annexe A, fait l'inverse.
])

#rows(
  (`$42`, t[a number][un nombre]),
  (`$0x2a`, t[the same number in hexadecimal][le même nombre en hexadécimal]),
  (`%rax`, t[a register][un registre]),
  (`(%rax)`, t[the memory at the address in `%rax`][la mémoire à l'adresse contenue dans `%rax`]),
  (`# text`, t[a comment][un commentaire]),
)

#lead(t[The last letter of an instruction gives the size of the operation:][La dernière lettre d'une instruction donne la taille de l'opération :])

#rows(
  (`movb`, t[8 bits, 1 byte][8 bits, 1 octet]),
  (`movw`, t[16 bits, 2 bytes][16 bits, 2 octets]),
  (`movl`, t[32 bits, 4 bytes, an `int` in C][32 bits, 4 octets, un `int` en C]),
  (`movq`, t[64 bits, 8 bytes, a `long` or a pointer][64 bits, 8 octets, un `long` ou un pointeur]),
)

== #t[Arithmetic][Arithmétique]

#lead(t[The result always replaces the destination.][Le résultat remplace toujours la destination.])

#rows(
  (`movq %rax, %rbx`, t[copy `%rax` into `%rbx`][copie `%rax` dans `%rbx`]),
  (`addq $5, %rax`, t[add 5 to `%rax`][ajoute 5 à `%rax`]),
  (`subq %rbx, %rax`, t[`%rax` becomes `%rax` - `%rbx`][`%rax` devient `%rax` - `%rbx`]),
  (`imulq %rbx, %rax`, t[multiply `%rax` by `%rbx`][multiplie `%rax` par `%rbx`]),
  (`incq %rax`, t[add 1][ajoute 1]),
  (`decq %rax`, t[subtract 1][retire 1]),
  (`negq %rax`, t[change the sign][change le signe]),
)

== #t[Calculating with lea][Calculer avec lea]

#lead(t[
  `leaq` calculates an address without reading memory. It can add and multiply in one instruction, and write to another register.
][
  `leaq` calcule une adresse sans lire la mémoire. Elle peut additionner et multiplier en une instruction, et écrire dans un autre registre.
])

#rows(
  (`leaq 1(%rdi), %rax`, [`%rdi` + 1]),
  (`leaq (%rdi, %rsi), %rax`, [`%rdi` + `%rsi`]),
  (`leaq (%rdi, %rdi, 4), %rax`, [`%rdi` × 5]),
)

#pagebreak(weak: true)
== Division

#lead(t[
  Two 64-bit numbers multiplied can need 128 bits. Division is the reverse: it starts from 128 bits, in `%rdx` and `%rax` together. The only operand is the divisor.
][
  Le produit de deux nombres de 64 bits peut prendre 128 bits. La division fait l'inverse : elle part de 128 bits, dans `%rdx` et `%rax` réunis. Le seul opérande est le diviseur.
])

#annotated(```asm
    movq $100, %rax
    xorl %edx, %edx
    movq $7, %rcx
    divq %rcx
```, (
  "1": t[lower half of the number to divide][moitié basse du nombre à diviser],
  "2": t[upper half: 0][moitié haute : 0],
  "3": t[the divisor][le diviseur],
  "4": t[14 in `%rax`, 2 in `%rdx`][14 dans `%rax`, 2 dans `%rdx`],
), c: ```c
unsigned long quotient = 100 / 7, remainder = 100 % 7;
```)

#fig("division", t[100 divided by 7 is 14, and 2 remains.][100 divisé par 7 donne 14, et il reste 2.])

#warning(t[Always prepare `%rdx`: an old value gives a wrong result, or stops the program.][Préparez `%rdx` : une ancienne valeur fausse le résultat, ou arrête le programme.])

#lead(t[For signed numbers, `cqto` prepares `%rdx` and `idivq` divides:][Pour des nombres signés, `cqto` prépare `%rdx` et `idivq` divise :])

#annotated(```asm
    movq $-100, %rax
    cqto
    movq $7, %rcx
    idivq %rcx
```, (
  "2": t[copy the sign of `%rax` into `%rdx`][copie le signe de `%rax` dans `%rdx`],
  "4": t[-14 in `%rax`, -2 in `%rdx`][-14 dans `%rax`, -2 dans `%rdx`],
), c: ```c
long quotient = -100 / 7, remainder = -100 % 7;
```)

== Bits

#rows(
  (`andq $0x0f, %rax`, t[keep only the lowest 4 bits][ne garde que les 4 bits les plus bas]),
  (`orq $0x01, %rax`, t[set the lowest bit][met le bit le plus bas à 1]),
  (`xorq %rbx, %rax`, t[flip the bits that are 1 in `%rbx`][inverse les bits qui valent 1 dans `%rbx`]),
  (`xorl %eax, %eax`, t[clear `%rax`: 2 bytes, when `movl $0, %eax` takes 5][met `%rax` à 0 : 2 octets, contre 5 pour `movl $0, %eax`]),
  (`notq %rax`, t[flip every bit][inverse tous les bits]),
  (`shlq $3, %rax`, t[shift left by 3: multiply by 8][décale de 3 à gauche : multiplie par 8]),
  (`shrq $3, %rax`, t[shift right by 3: divide by 8, unsigned][décale de 3 à droite : divise par 8, non signé]),
  (`sarq $3, %rax`, t[same, keeping the sign][pareil, en gardant le signe]),
)

= #t[Memory][La mémoire]

== #t[Where things live][Où se trouvent les choses]

#lead(t[Memory is an array of bytes, each with its own address. A running program has several areas:][La mémoire est un tableau d'octets, chacun avec son adresse. Un programme en cours possède plusieurs zones :])

#fig("memory", t[The memory of a program.][La mémoire d'un programme.])

== #t[Value or address][Valeur ou adresse]

#lead(t[A label is an address. What you get depends on the instruction:][Une étiquette est une adresse. Ce que vous obtenez dépend de l'instruction :])

#rows(
  (`movq count(%rip), %rax`, t[reads the value stored at `count`][lit la valeur rangée à `count`]),
  (`movq %rax, count(%rip)`, t[writes `%rax` to `count`][écrit `%rax` dans `count`]),
  (`leaq count(%rip), %rax`, t[gives the address of `count`][donne l'adresse de `count`]),
)

#t[`%rip` is the address of the next instruction. The distance from there to `count` is always the same, wherever Linux loads the program.][`%rip` est l'adresse de l'instruction suivante. La distance entre elle et `count` est toujours la même, où que Linux charge le programme.]

#warning(t[An instruction cannot read and write memory with `mov` in one go. Go through a register.][`mov` ne peut pas copier de mémoire à mémoire. Passez par un registre.])

== #t[Addresses with several parts][Adresses en plusieurs parties]

#lead(t[An address can be a small calculation. The scale can be 1, 2, 4 or 8.][Une adresse peut être un petit calcul. L'échelle peut valoir 1, 2, 4 ou 8.])

#lead(```text
offset(base, index, scale)  =  base + index × scale + offset
```)

#rows(
  (`(%rdi)`, t[the memory at `%rdi`][la mémoire à `%rdi`]),
  (`8(%rdi)`, t[8 bytes further][8 octets plus loin]),
  (`(%rdi, %rcx, 8)`, t[element number `%rcx` of an array of `long`][élément numéro `%rcx` d'un tableau de `long`]),
)

== #t[Smaller values][Valeurs plus petites]

#lead(t[To read a value smaller than the register, say how to fill the rest:][Pour lire une valeur plus petite que le registre, dites comment remplir le reste :])

#rows(
  (`movzbl (%rdi), %eax`, t[one byte, filled with zeros][un octet, complété par des zéros]),
  (`movsbq (%rdi), %rax`, t[one byte, keeping its sign][un octet, en gardant son signe]),
  (`movslq (%rdi), %rax`, t[an `int`, keeping its sign][un `int`, en gardant son signe]),
)

== #t[Order of the bytes][Ordre des octets]

#lead(t[
  x86 stores the lowest byte first. This is called little endian. It only shows when you read part of a value, or look at memory byte by byte.
][
  x86 range l'octet le plus bas en premier. C'est ce qu'on appelle little endian. Cela ne se voit qu'en lisant une partie d'une valeur, ou la mémoire octet par octet.
])

#fig("byte-order", t[The 8 bytes of `0x0A0B`. Reading one byte at `value` gives `0x0B`.][Les 8 octets de `0x0A0B`. Lire un octet à `value` donne `0x0B`.])

= #t[Decisions and Loops][Décisions et boucles] <loops>

== #t[Flags][Les drapeaux]

#lead(t[
  Arithmetic instructions set flags in the CPU, which describe their result. A conditional jump reads these flags.
][
  Les instructions arithmétiques règlent des drapeaux dans le processeur, qui décrivent leur résultat. Un saut conditionnel lit ces drapeaux.
])

#rows(
  ([ZF, zero], t[the result is zero][le résultat est zéro]),
  ([SF, sign], t[the result is negative][le résultat est négatif]),
  ([CF, carry], t[the unsigned result did not fit][le résultat non signé ne tient pas]),
  ([OF, overflow], t[the signed result did not fit][le résultat signé ne tient pas]),
)

#lead(t[With one byte, which holds 0 to 255 unsigned, or -128 to 127 signed:][Avec un octet, qui va de 0 à 255 non signé, ou de -128 à 127 signé :])

#rows(head: (t[calculation][calcul], t[byte][octet], t[flags][drapeaux], t[why][raison]), cols: (1, 0.7, 0.9, 2.6),
  ([5 - 5], `0x00`, [ZF], t[the result is zero][le résultat est zéro]),
  ([3 - 5], `0xfe`, [SF, CF], t[-2 is negative, and does not exist unsigned][-2 est négatif, et n'existe pas en non signé]),
  ([255 + 1], `0x00`, [ZF, CF], t[256 does not fit in an unsigned byte][256 ne tient pas dans un octet non signé]),
  ([127 + 1], `0x80`, [SF, OF], t[128 does not fit in a signed byte][128 ne tient pas dans un octet signé]),
)

#lead(t[Two instructions only set the flags, and discard the result:][Deux instructions ne font que régler les drapeaux, sans garder le résultat :])

#rows(
  (`cmpq %rsi, %rdi`, t[calculates `%rdi` - `%rsi`][calcule `%rdi` - `%rsi`]),
  (`testq %rdi, %rdi`, t[calculates `%rdi` AND `%rdi`: is it zero?][calcule `%rdi` AND `%rdi` : est-ce zéro ?]),
)

== #t[Conditional jumps][Sauts conditionnels]

#lead(t[Read the comparison from right to left. After `cmpq b, a`:][Lisez la comparaison de droite à gauche. Après `cmpq b, a` :])

#rows(head: (t[signed][signé], t[unsigned][non signé], t[jumps if][saute si]),
  (`je`, `je`, [a = b]),
  (`jne`, `jne`, [a ≠ b]),
  (`jl`, `jb`, [a < b]),
  (`jle`, `jbe`, [a ≤ b]),
  (`jg`, `ja`, [a > b]),
  (`jge`, `jae`, [a ≥ b]),
)

#rows(
  ([`jz`, `jnz`], t[other names for `je` and `jne`, clearer after `test`][autres noms de `je` et `jne`, plus clairs après `test`]),
  ([`js`, `jns`], t[jumps if the result is negative, or if it is not][saute si le résultat est négatif, ou s'il ne l'est pas]),
  (`jmp`, t[always jumps][saute toujours]),
)

#pagebreak(weak: true)
== #t[An if][Un if]

#lead(t[Compilers usually test the opposite condition, to jump over the code that should not run.][Les compilateurs testent souvent la condition inverse, pour sauter le code à ne pas exécuter.])

#side-by-side(
  ([C], ```c
long absolute(long x) {
    if (x < 0)
        x = -x;
    return x;
}
```),
  (t[Assembly][Assembleur], ```asm
absolute:
    movq %rdi, %rax
    testq %rax, %rax
    jns .Lpositive
    negq %rax
.Lpositive:
    ret
```),
)

#t[A label that starts with `.L` is private: the linker and GDB only see `absolute`. Use it for every label inside a function.][Une étiquette qui commence par `.L` est privée : l'éditeur de liens et GDB ne voient que `absolute`. Utilisez-la pour toutes les étiquettes internes d'une fonction.]

== #t[A loop][Une boucle]

#side-by-side(
  ([C], ```c
long sum_to(long n) {
    long sum = 0;
    while (n != 0) {
        sum += n;
        n--;
    }
    return sum;
}
```),
  (t[Assembly][Assembleur], ```asm
sum_to:
    xorl %eax, %eax
.Lsum_next:
    testq %rdi, %rdi
    jz .Lsum_done
    addq %rdi, %rax
    decq %rdi
    jmp .Lsum_next
.Lsum_done:
    ret
```),
)

== #t[Walking through a string][Parcourir une chaîne]

#lead(t[A C string ends with a zero byte. Move forward until you find it.][Une chaîne C se termine par un octet nul. Avancez jusqu'à le trouver.])

#side-by-side(
  ([C], ```c
long length(char *s) {
    long n = 0;
    while (s[n] != 0)
        n++;
    return n;
}
```),
  (t[Assembly][Assembleur], ```asm
length:
    xorl %eax, %eax
.Llength_next:
    cmpb $0, (%rdi, %rax)
    je .Llength_done
    incq %rax
    jmp .Llength_next
.Llength_done:
    ret
```),
)

== #t[Walking through an array][Parcourir un tableau]

#lead(t[The scale is the size of one element: 8 for a `long`, 4 for an `int`.][L'échelle est la taille d'un élément : 8 pour un `long`, 4 pour un `int`.])

#side-by-side(
  ([C], ```c
long total(long *a, long n) {
    long sum = 0;
    for (long i = 0; i < n; i++)
        sum += a[i];
    return sum;
}
```),
  (t[Assembly][Assembleur], ```asm
total:
    xorl %eax, %eax
    xorl %ecx, %ecx
.Ltotal_next:
    cmpq %rsi, %rcx
    jge .Ltotal_done
    addq (%rdi, %rcx, 8), %rax
    incq %rcx
    jmp .Ltotal_next
.Ltotal_done:
    ret
```),
)

== #t[Reading a struct][Lire une structure]

#lead(t[A struct is a block of memory. Each field is at a fixed distance from the start, its offset.][Une structure est un bloc de mémoire. Chaque champ est à une distance fixe du début, son décalage.])

#side-by-side(
  ([C], ```c
struct player {
    int id;
    long score;
};

long add_score(struct player *p,
               long points) {
    p->score += points;
    return p->score;
}
```),
  (t[Assembly][Assembleur], ```asm
add_score:
    addq %rsi, 8(%rdi)
    movq 8(%rdi), %rax
    ret
```),
)

#rows(head: (t[field][champ], t[offset][décalage], t[size][taille]), cols: (1.1, 0.7, 2.8),
  (`id`, [0], t[4 bytes][4 octets]),
  (t[unused][inutilisé], [4], t[4 bytes, so that `score` starts at a multiple of 8][4 octets, pour que `score` commence à un multiple de 8]),
  (`score`, [8], t[8 bytes][8 octets]),
)

= #t[The Stack][La pile]

#lead(t[The stack is a pile of 8-byte values: the last one added is the first one taken back. `%rsp` holds the address of the top.][La pile est un empilement de valeurs de 8 octets : la dernière ajoutée est la première reprise. `%rsp` contient l'adresse du sommet.])

#fig("push-pop", t[Two pushes and a pop.][Deux push et un pop.])

#t[Function calls need this order: the last function called is the first to return.][Les appels de fonctions ont besoin de cet ordre : la dernière appelée est la première à revenir.]

#lead(t[`pushq` and `popq` are shortcuts. Each does two things:][`pushq` et `popq` sont des raccourcis. Chacune fait deux choses :])

#side-by-side(
  (`pushq %rax`, ```asm
    subq $8, %rsp
    movq %rax, (%rsp)
```),
  (`popq %rax`, ```asm
    movq (%rsp), %rax
    addq $8, %rsp
```),
)

#lead(t[Its main use is to keep a value safe while a register is used for something else. Pop in the reverse order of the pushes:][Elle sert surtout à protéger une valeur pendant qu'un registre sert à autre chose. Dépilez dans l'ordre inverse :])

#annotated(```asm
    pushq %rdi
    pushq %rsi
    call work
    popq %rsi
    popq %rdi
```, (
  "1": t[save the first value][sauve la première valeur],
  "2": t[save the second value][sauve la deuxième valeur],
  "3": t[may change both registers][peut changer les deux registres],
  "4": t[restore the second value][restaure la deuxième valeur],
  "5": t[restore the first value][restaure la première valeur],
))

#warning(t[
  Every push needs its pop. One too many or too few, and `ret` jumps to a value that is not an address.
][
  Chaque push a besoin de son pop. Un de trop ou un de moins, et `ret` saute vers une valeur qui n'est pas une adresse.
])

= #t[Functions][Les fonctions] <functions>

== #t[Call and return][Appel et retour]

#lead(t[A function is a label, reached with `call` and left with `ret`. The stack holds the return address.][Une fonction est une étiquette, atteinte par `call` et quittée par `ret`. La pile contient l'adresse de retour.])

#fig("call-ret", t[A call and its return.][Un appel et son retour.])

== #t[The calling convention][La convention d'appel]

#lead(t[
  The System V ABI, used on Linux, defines where arguments and results go, and which registers a function must preserve:
][
  L'ABI System V, utilisée sous Linux, définit où vont les arguments et les résultats, et quels registres une fonction doit préserver :
])

#rows(
  (t[arguments][arguments], [`%rdi`, `%rsi`, `%rdx`, `%rcx`, `%r8`, `%r9`, #t[then the stack][puis la pile]]),
  (t[result][résultat], `%rax`),
  (t[preserved][préservés], [`%rbx`, `%rbp`, `%rsp`, `%r12` #t[to][à] `%r15`]),
  (t[not preserved][non préservés], t[all the others][tous les autres]),
)

#lead(t[All functions share the same 16 registers. The rule says who saves them:][Toutes les fonctions partagent les mêmes 16 registres. La règle dit qui les sauve :])

#rows(
  (t[preserved][préservés], t[the function called: it restores them before `ret`][la fonction appelée : elle les restaure avant `ret`]),
  (t[not preserved][non préservés], t[the caller, if it still needs them after the `call`][l'appelant, s'il en a encore besoin après le `call`]),
)

#lead(t[Using a preserved register:][Utiliser un registre préservé :])

#annotated(```asm
work:
    pushq %rbx
    movq $5, %rbx
    popq %rbx
    ret
```, (
  "2": t[save the caller's value][sauve la valeur de l'appelant],
  "3": t[use the register][utilise le registre],
  "4": t[restore it before returning][la restaure avant de revenir],
))

== #t[The stack frame][Le cadre de pile]

#lead(t[
  A function that needs memory takes it on the stack. `%rbp` marks a fixed point in it, while `%rsp` can still move.
][
  Une fonction qui a besoin de mémoire la prend sur la pile. `%rbp` y marque un point fixe, pendant que `%rsp` peut encore bouger.
])

#annotated(```asm
add_locals:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp

    movq $10, -8(%rbp)
    movq $20, -16(%rbp)

    movq -8(%rbp), %rax
    addq -16(%rbp), %rax
    leave
    ret
```, (
  "2": t[save the caller's `%rbp`][sauve le `%rbp` de l'appelant],
  "3": t[mark the frame][repère le cadre],
  "4": t[reserve 16 bytes for two locals][réserve 16 octets pour deux variables],
  "6": t[first local = 10][première variable = 10],
  "7": t[second local = 20][deuxième variable = 20],
  "9": t[the result: 10 + 20][le résultat : 10 + 20],
  "11": t[restore `%rsp`, then `%rbp`][restaure `%rsp`, puis `%rbp`],
), c: ```c
long add_locals(void) {
    long a = 10;
    long b = 20;
    return a + b;
}
```)

#lead(t[The first three instructions are the prologue. The last two are the epilogue.][Les trois premières instructions sont le prologue. Les deux dernières sont l'épilogue.])

#fig("frame", t[The frame of a function with eight arguments and two locals.][Le cadre d'une fonction à huit arguments et deux variables locales.])

== #t[More than six arguments][Plus de six arguments]

#lead(t[The 7th argument and the next ones go on the stack, the last one pushed first. The caller removes them after the call.][Le 7#super[e] argument et les suivants vont sur la pile, en empilant le dernier d'abord. L'appelant les retire après l'appel.])

#annotated(```asm
    pushq $80
    pushq $70
    call add_last_two
    addq $16, %rsp
    ret

add_last_two:
    movq 8(%rsp), %rax
    addq 16(%rsp), %rax
    ret
```, (
  "1": t[8th argument][8#super[e] argument],
  "2": t[7th argument][7#super[e] argument],
  "4": t[remove both arguments][retire les deux arguments],
  "8": t[7th argument: `(%rsp)` is the return address][7#super[e] argument : `(%rsp)` est l'adresse de retour],
  "9": t[8th argument][8#super[e] argument],
), c: ```c
long add_last_two(long a, long b, long c, long d,
                  long e, long f, long g, long h) {
    return g + h;
}
```)

#pagebreak(weak: true)
== #t[Recursion][Récursivité]

#lead(t[A function can call itself, as long as each call keeps its own values on the stack.][Une fonction peut s'appeler elle-même, si chaque appel garde ses propres valeurs sur la pile.])

#annotated(```asm
power_of_two:
    testq %rdi, %rdi
    jnz .Lpower_again
    movq $1, %rax
    ret
.Lpower_again:
    pushq %rdi
    decq %rdi
    call power_of_two
    popq %rdi
    addq %rax, %rax
    ret
```, (
  "2": t[is n zero?][n vaut-il zéro ?],
  "4": t[yes: the result is 1][oui : le résultat est 1],
  "7": t[keep n][garde n],
  "8": t[n - 1][n - 1],
  "9": t[calculate the power of n - 1][calcule la puissance de n - 1],
  "10": t[get n back][reprend n],
  "11": t[double the result][double le résultat],
), c: ```c
long power_of_two(long n) {
    if (n == 0)
        return 1;
    return 2 * power_of_two(n - 1);
}
```)

#lead(t[With n = 2, the stack looks like this when the last call begins:][Avec n = 2, la pile ressemble à ceci quand le dernier appel commence :])

#fig("recursion", t[Each call has its own n.][Chaque appel a son propre n.])

#lead(t[The calls then finish in reverse order. Each one takes back its n and doubles the result:][Les appels se terminent ensuite en ordre inverse. Chacun reprend son n et double le résultat :])

#rows(head: (t[call][appel], t[calculation][calcul], t[returns][renvoie]), cols: (1, 1, 1),
  ([n = 0], t[none][aucun], [1]),
  ([n = 1], [1 + 1], [2]),
  ([n = 2], [2 + 2], [4]),
)

#warning(t[Always test for the last case first. Without it, the calls never stop and the stack overflows.][Testez toujours le dernier cas en premier. Sans lui, les appels ne s'arrêtent jamais et la pile déborde.])

#pagebreak(weak: true)
== #t[Keeping the stack aligned][Garder la pile alignée]

#lead(t[The CPU reads memory in blocks of 64 bytes, called cache lines. A value of 16 bytes fits in one line if its address is a multiple of 16. Otherwise, it can be split:][Le processeur lit la mémoire par blocs de 64 octets, les lignes de cache. Une valeur de 16 octets tient dans une ligne si son adresse est un multiple de 16. Sinon, elle peut être coupée :])

#fig("cache-line", t[The same 16 bytes at two addresses.][Les mêmes 16 octets à deux adresses.])

#lead(t[A misaligned stack can crash a program:][Une pile décalée peut faire planter un programme :])

+ #t[`movaps` moves 16 bytes, and crashes if the address is not a multiple of 16.][`movaps` déplace 16 octets, et plante si l'adresse n'est pas un multiple de 16.]
+ #t[Compilers use it for values on the stack, in the C library too.][Les compilateurs l'utilisent pour des valeurs sur la pile, aussi dans la bibliothèque C.]
+ #t[They do not check the address. They rely on this rule:][Ils ne vérifient pas l'adresse. Ils comptent sur cette règle :]

#callout(t[the rule][la règle], "lightbulb", accent, t[`%rsp` is a multiple of 16 before each `call`. In hexadecimal, its last digit is 0.][`%rsp` est un multiple de 16 avant chaque `call`. En hexadécimal, son dernier chiffre est 0.])

#lead(t[`call` pushes 8 bytes, so every function starts misaligned:][`call` empile 8 octets, donc chaque fonction commence décalée :])

#fig("alignment", t[The value of `%rsp`. Its last digit must be 0 before each `call`.][La valeur de `%rsp`. Son dernier chiffre doit être 0 avant chaque `call`.])

#lead(t[One push corrects it. After that, reserve memory in multiples of 16.][Un push corrige cela. Ensuite, réservez la mémoire par multiples de 16.])

#side-by-side(
  (t[Misaligned: may crash][Décalée : peut planter], ```asm
main:
    call work
    ret
```),
  (t[Aligned][Alignée], ```asm
main:
    pushq %rbp
    call work
    popq %rbp
    ret
```),
)

#t[If a program crashes inside a C function, check this first. In GDB, just before the call, `p $rsp % 16` must print 0.][Si un programme plante dans une fonction C, vérifiez cela d'abord. Dans GDB, juste avant l'appel, `p $rsp % 16` doit afficher 0.]

= #t[Working with C][Travailler avec C]

== #t[Building with gcc][Construire avec gcc]

#lead(t[`gcc` runs the assembler and the linker, and adds the C library. The program then starts at `main`.][`gcc` lance l'assembleur et l'éditeur de liens, et ajoute la bibliothèque C. Le programme commence alors à `main`.])

```sh
gcc main.s -o main
gcc main.c add.s -o main
```

== #t[Assembly called from C][De l'assembleur appelé depuis C]

#side-by-side(
  (`main.c`, ```c
extern long add(long a, long b);

int main(void) {
    return add(25, 19);
}
```),
  (`add.s`, ```asm
.global add
.text
add:
    leaq (%rdi, %rsi), %rax
    ret

.section .note.GNU-stack,"",@progbits
```),
)

#t[The last line says that the stack holds data, never code. Put it at the end of each file you give to `gcc`. Without it, the linker makes the stack executable, which helps attackers.][La dernière ligne dit que la pile contient des données, jamais du code. Mettez-la à la fin de chaque fichier donné à `gcc`. Sans elle, l'éditeur de liens rend la pile exécutable, ce qui aide les attaquants.]

== #t[Useful functions][Fonctions utiles]

#rows(
  ([`puts(s)`], t[print a string and a newline][affiche une chaîne et un retour à la ligne]),
  ([`putchar(c)`], t[print one character][affiche un caractère]),
  ([`fopen(path, mode)`], t[open a file. Returns 0 on error][ouvre un fichier. Renvoie 0 en cas d'erreur]),
  ([`fgetc(file)`], t[read one character. Returns -1 at the end][lit un caractère. Renvoie -1 à la fin]),
  ([`fputc(c, file)`], t[write one character][écrit un caractère]),
  ([`fclose(file)`], t[close the file][ferme le fichier]),
  ([`malloc(size)`], t[reserve memory. Returns 0 on error][réserve de la mémoire. Renvoie 0 en cas d'erreur]),
  ([`free(p)`], t[give it back][la rend]),
)

#pagebreak(weak: true)
== #t[C called from assembly][Du C appelé depuis l'assembleur]

#annotated(```asm
.global main

.section .rodata
message: .asciz "Hello"
format:  .asciz "%s has %d letters\n"

.section .text
main:
    pushq %rbp
    movq %rsp, %rbp

    leaq format(%rip), %rdi
    leaq message(%rip), %rsi
    movl $5, %edx
    xorl %eax, %eax
    call printf@PLT

    xorl %eax, %eax
    popq %rbp
    ret

.section .note.GNU-stack,"",@progbits
```, (
  "9": t[save `%rbp`, and align the stack][sauve `%rbp`, et aligne la pile],
  "12": t[1st argument: the format][1#super[er] argument : le format],
  "13": t[2nd argument: the string][2#super[e] argument : la chaîne],
  "14": t[3rd argument: the number][3#super[e] argument : le nombre],
  "15": t[no floating-point arguments][aucun argument à virgule flottante],
  "18": t[return 0][renvoie 0],
), c: ```c
int main(void) {
    printf("%s has %d letters\n", "Hello", 5);
    return 0;
}
```)

#warning(t[Set `%al` to 0 before calling `printf` or `scanf`. It tells them how many floating-point arguments to expect.][Mettez `%al` à 0 avant d'appeler `printf` ou `scanf`. Il leur indique combien d'arguments à virgule flottante attendre.])

== #t[Variables of the C library][Variables de la bibliothèque C]

#lead(t[`stdin`, `stdout` and `stderr` live in the library. Get their address from a table first, then read the value:][`stdin`, `stdout` et `stderr` sont dans la bibliothèque. Prenez d'abord leur adresse dans une table, puis lisez la valeur :])

#annotated(```asm
    movq stdout@GOTPCREL(%rip), %rax
    movq (%rax), %rdi
    call fflush@PLT
```, (
  "1": t[address of `stdout`][adresse de `stdout`],
  "2": t[its value, the 1st argument][sa valeur, le 1#super[er] argument],
), c: ```c
fflush(stdout);
```)

#lead(t[The C library is loaded with your program, at an address the linker does not know. Two notations solve this:][La bibliothèque C est chargée avec votre programme, à une adresse que l'éditeur de liens ne connaît pas. Deux notations règlent cela :])

#rows(
  (`call printf@PLT`, t[calls a function through a small piece of code that finds it][appelle une fonction par un petit code qui la trouve]),
  (`stdout@GOTPCREL(%rip)`, t[reads an address from a table filled when the program starts][lit une adresse dans une table remplie au démarrage du programme]),
)

= #t[System Calls][Les appels système]

#lead(t[The CPU forbids a program to touch files, the screen or the network directly. The program asks the kernel, which checks the request and runs it:][Le processeur interdit à un programme de toucher directement aux fichiers, à l'écran ou au réseau. Le programme demande au noyau, qui vérifie la demande et l'exécute :])

#fig("syscall", t[Arguments and result of a system call.][Arguments et résultat d'un appel système.])

#rows(
  ([`%r10`, `%r8`, `%r9`], t[4th, 5th and 6th arguments][4#super[e], 5#super[e] et 6#super[e] arguments]),
  ([`%rcx`, `%r11`], t[lost: `syscall` uses them for itself][perdus : `syscall` les utilise pour elle-même]),
)

== #t[The most useful ones][Les plus utiles]

#rows(head: (`%rax`, t[name][nom], t[arguments][arguments], t[result][résultat]), cols: (0.6, 0.8, 2.1, 1.6),
  ([0], [read], [fd, buffer, size], t[bytes read, 0 at the end][octets lus, 0 à la fin]),
  ([1], [write], [fd, buffer, size], t[bytes written][octets écrits]),
  ([3], [close], [fd], [0]),
  ([9], [mmap], [addr, size, prot, flags, fd, offset], t[an address][une adresse]),
  ([60], [exit], [code], t[does not return][ne revient pas]),
  ([257], [openat], [dir, path, flags, mode], t[a file descriptor][un descripteur de fichier]),
)

== #t[Checking the result][Vérifier le résultat]

#lead(t[Test the result of every call before using it:][Testez le résultat de chaque appel avant de l'utiliser :])

#rows(
  (t[negative][négatif], t[an error: the call did nothing][une erreur : l'appel n'a rien fait]),
  (t[less than asked][moins que demandé], t[normal for `read` and `write`: continue with the rest][normal pour `read` et `write` : continuez avec le reste]),
)

#t[`strace ./program` prints every system call, with its arguments and result.][`strace ./programme` affiche chaque appel système, avec ses arguments et son résultat.]

#pagebreak(weak: true)
== #t[Writing text][Écrire du texte]

#lead(t[A file descriptor is a number that stands for an open file. Three are always open:][Un descripteur de fichier est le numéro d'un fichier ouvert. Trois existent déjà :])

#rows(
  ([0], t[standard input][entrée standard]),
  ([1], t[standard output][sortie standard]),
  ([2], t[errors][erreurs]),
)

#annotated(```asm
.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1

.section .rodata
message: .ascii "Hello\n"
length = . - message

.section .text
_start:
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    leaq message(%rip), %rsi
    movq $length, %rdx
    syscall

    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall
```, (
  "9": t[the assembler counts the bytes][l'assembleur compte les octets],
  "14": t[where to write][où écrire],
  "15": t[address of the text][adresse du texte],
  "16": t[number of bytes][nombre d'octets],
  "20": t[exit code 0][code de sortie 0],
), c: ```c
write(STDOUT_FILENO, "Hello\n", 6);
```)

== #t[Arguments of the program][Les arguments du programme]

#fig("start", t[The stack of `./greet World` when `_start` begins.][La pile de `./greet World` quand `_start` commence.])

#lead(t[`argc` counts the arguments, including the name of the program. A C `main` receives them differently:][`argc` compte aussi le nom du programme. Un `main` en C les reçoit autrement :])

#rows(head: ([], `argc`, `argv`), cols: (1, 1, 1),
  (t[at `_start`][à `_start`], `(%rsp)`, t[from `8(%rsp)`][à partir de `8(%rsp)`]),
  (t[in `main`][dans `main`], `%rdi`, `%rsi`),
)

#pagebreak(weak: true)
== #t[Opening files][Ouvrir des fichiers]

#lead(t[`openat` opens a file. Its flags say how:][`openat` ouvre un fichier. Ses options disent comment :])

#rows(head: (t[flag][option], t[value][valeur], t[meaning][sens]), cols: (1.1, 0.7, 2.8),
  ([O_RDONLY], [0], t[read only][lecture seule]),
  ([O_WRONLY], [1], t[write only][écriture seule]),
  ([O_RDWR], [2], t[read and write][lecture et écriture]),
  ([O_CREAT], [64], t[create the file if it does not exist][crée le fichier s'il n'existe pas]),
  ([O_TRUNC], [512], t[empty the file first][vide d'abord le fichier]),
)

#lead(t[Combine them with `|`, as in C. The assembler does the calculation:][Combinez-les avec `|`, comme en C. L'assembleur fait le calcul :])

#annotated(```asm
SYS_openat = 257
AT_FDCWD = -100
O_WRONLY = 1
O_CREAT = 64
O_TRUNC = 512

    movq $SYS_openat, %rax
    movq $AT_FDCWD, %rdi
    leaq path(%rip), %rsi
    movq $(O_WRONLY | O_CREAT | O_TRUNC), %rdx
    movq $0644, %r10
    syscall
```, (
  "8": t[start from the current folder][part du dossier courant],
  "9": t[the path, ending with a zero byte][le chemin, terminé par un octet nul],
  "11": t[permissions, in octal][permissions, en octal],
  "12": t[a descriptor, or an error][un descripteur, ou une erreur],
), c: ```c
int fd = openat(AT_FDCWD, path, O_WRONLY | O_CREAT | O_TRUNC, 0644);
```)

== #t[Asking for memory][Demander de la mémoire]

#lead(t[`mmap` can reserve memory without the C library. `malloc` uses it too.][`mmap` peut réserver de la mémoire sans la bibliothèque C. `malloc` s'en sert aussi.])

#annotated(```asm
SYS_mmap = 9
PROT_READ = 1
PROT_WRITE = 2
MAP_PRIVATE = 2
MAP_ANONYMOUS = 32

    movq $SYS_mmap, %rax
    xorl %edi, %edi
    movq $4096, %rsi
    movq $(PROT_READ | PROT_WRITE), %rdx
    movq $(MAP_PRIVATE | MAP_ANONYMOUS), %r10
    movq $-1, %r8
    xorl %r9d, %r9d
    syscall
```, (
  "8": t[address: chosen by the kernel][adresse : choisie par le noyau],
  "9": t[size in bytes][taille en octets],
  "12": t[no file][pas de fichier],
  "13": t[offset in the file][position dans le fichier],
), c: ```c
char *p = mmap(NULL, 4096, PROT_READ | PROT_WRITE,
               MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
```)

= #t[Debugging with GDB][Déboguer avec GDB] <gdb>

#lead(t[GDB runs a program step by step and shows its registers and memory. The `-g` option of `as` records the source lines:][GDB exécute un programme pas à pas et montre ses registres et sa mémoire. L'option `-g` de `as` enregistre les lignes du source :])

```sh
as -g hello.s -o hello.o
ld hello.o -o hello
gdb ./hello
```

== #t[Moving through the program][Avancer dans le programme]

#rows(
  (`break add`, t[stop when reaching `add`][s'arrête en arrivant à `add`]),
  (`run`, t[start the program][démarre le programme]),
  (`stepi`, t[run one instruction, entering functions][exécute une instruction, en entrant dans les fonctions]),
  (`nexti`, t[run one instruction, not entering functions][exécute une instruction, sans entrer dans les fonctions]),
  (`continue`, t[run until the next stop][continue jusqu'au prochain arrêt]),
  (`finish`, t[run until the function returns][continue jusqu'au retour de la fonction]),
)

== #t[Looking around][Regarder autour]

#rows(
  (`info registers`, t[all the registers][tous les registres]),
  (`print/d $rax`, t[one register in decimal. `/x` for hexadecimal][un registre en décimal. `/x` pour l'hexadécimal]),
  (`x/s $rdi`, t[the string at the address in `%rdi`][la chaîne à l'adresse contenue dans `%rdi`]),
  (`x/8gx $rsp`, t[the 8 values at the top of the stack][les 8 valeurs au sommet de la pile]),
  (`x/5i $rip`, t[the next 5 instructions][les 5 prochaines instructions]),
  (`layout regs`, t[a live view of the source and the registers][une vue en direct du source et des registres]),
)

== #t[When a program crashes][Quand un programme plante]

#lead(t[Type `run`, wait for the crash, then ask in this order:][Tapez `run`, attendez le plantage, puis demandez dans cet ordre :])

+ #t[`x/i $rip`: which instruction failed?][`x/i $rip` : quelle instruction a échoué ?]
+ #t[`info registers`: does it use an address that looks wrong, such as 0?][`info registers` : utilise-t-elle une adresse suspecte, comme 0 ?]
+ #t[`backtrace`: which functions led there?][`backtrace` : quelles fonctions y ont mené ?]

= #t[Writing a Program][Écrire un programme]

#lead(t[Three complete examples, using only what the previous chapters explain. The method is the same each time:][Trois exemples complets, qui n'utilisent que les chapitres précédents. La méthode est la même à chaque fois :])

+ #t[Write the program in C, or in words.][Écrivez le programme en C, ou avec des mots.]
+ #t[Choose a register for each variable.][Choisissez un registre pour chaque variable.]
+ #t[Translate one line at a time.][Traduisez une ligne à la fois.]
+ #t[Test with small values, and with 0.][Testez avec de petites valeurs, et avec 0.]

== #t[Printing a number][Afficher un nombre]

#lead(t[`write` prints bytes, not numbers. The number must become text, one digit at a time. Dividing by 10 gives the last digit as the remainder:][`write` affiche des octets, pas des nombres. Le nombre doit devenir du texte, un chiffre à la fois. Diviser par 10 donne le dernier chiffre comme reste :])

#rows(head: (t[number][nombre], t[quotient][quotient], t[remainder][reste], t[text so far][texte obtenu]),
  ([1234], [123], [4], `"4"`),
  ([123], [12], [3], `"34"`),
  ([12], [1], [2], `"234"`),
  ([1], [0], [1], `"1234"`),
)

#lead(t[The digits come out from last to first, so the buffer is filled from its end. In C:][Les chiffres sortent du dernier au premier, donc le tampon se remplit par la fin. En C :])

```c
#define DIGITS 20

char buffer[DIGITS + 1];

void print_number(unsigned long n) {
    char *p = buffer + DIGITS;
    *p = '\n';
    do {
        p--;
        *p = '0' + n % 10;
        n = n / 10;
    } while (n != 0);
    write(1, p, buffer + DIGITS + 1 - p);
}
```

#pagebreak(weak: true)
#lead(t[The number is in `%rax`, where `divq` needs it, and `p` is in `%rsi`, where `write` needs it:][Le nombre est dans `%rax`, où `divq` le veut, et `p` est dans `%rsi`, où `write` le veut :])

#annotated(```asm
.global _start

SYS_write = 1
SYS_exit = 60
STDOUT = 1
DIGITS = 20

.section .bss
buffer: .skip DIGITS + 1

.section .text
_start:
    movq $1234, %rdi
    call print_number

    movq $SYS_exit, %rax
    xorl %edi, %edi
    syscall

print_number:
    movq %rdi, %rax
    movq $10, %rcx
    leaq buffer+DIGITS(%rip), %rsi
    movb $'\n', (%rsi)
.Lnext_digit:
    xorl %edx, %edx
    divq %rcx
    addb $'0', %dl
    decq %rsi
    movb %dl, (%rsi)
    testq %rax, %rax
    jnz .Lnext_digit

    leaq buffer+DIGITS+1(%rip), %rdx
    subq %rsi, %rdx
    movq $SYS_write, %rax
    movq $STDOUT, %rdi
    syscall
    ret
```, (
  "6": t[enough for any 64-bit number][assez pour tout nombre de 64 bits],
  "9": t[the digits, and a newline][les chiffres, et un retour à la ligne],
  "13": t[the number to print][le nombre à afficher],
  "21": t[n][n],
  "22": t[the divisor][le diviseur],
  "23": t[p: the last byte of the buffer][p : le dernier octet du tampon],
  "24": t[the text ends with a newline][le texte finit par un retour à la ligne],
  "26": t[prepare the division][prépare la division],
  "27": t[n / 10 in `%rax`, n % 10 in `%rdx`][n / 10 dans `%rax`, n % 10 dans `%rdx`],
  "28": t[from the digit to its character][du chiffre à son caractère],
  "29": t[go back one byte][recule d'un octet],
  "30": t[store the character][range le caractère],
  "31": t[is anything left?][reste-t-il quelque chose ?],
  "34": t[the end of the buffer][la fin du tampon],
  "35": t[minus p: the length][moins p : la longueur],
))

```sh
as number.s -o number.o
ld number.o -o number
./number
```

#pagebreak(weak: true)
== #t[Counting lines][Compter les lignes]

#lead(t[This program counts the lines of its input. It reads 4096 bytes at a time, until `read` returns 0:][Ce programme compte les lignes de son entrée. Il lit 4096 octets à la fois, jusqu'à ce que `read` renvoie 0 :])

```c
while ((n = read(STDIN, input, SIZE)) > 0)
    for (i = 0; i < n; i++)
        if (input[i] == '\n')
            lines++;
```

#annotated(```asm
.global _start

SYS_read = 0
SYS_exit = 60
STDIN = 0
SIZE = 4096

.section .bss
input: .skip SIZE

.section .text
_start:
    xorl %ebx, %ebx
.Lread_more:
    movq $SYS_read, %rax
    movq $STDIN, %rdi
    leaq input(%rip), %rsi
    movq $SIZE, %rdx
    syscall
    testq %rax, %rax
    js .Lfailed
    jz .Lfinished

    xorl %ecx, %ecx
.Lnext_byte:
    cmpb $'\n', (%rsi, %rcx)
    jne .Lnot_a_line
    incq %rbx
.Lnot_a_line:
    incq %rcx
    cmpq %rax, %rcx
    jl .Lnext_byte
    jmp .Lread_more

.Lfinished:
    movq %rbx, %rdi
    call print_number
    xorl %edi, %edi
    jmp .Lexit
.Lfailed:
    movq $1, %rdi
.Lexit:
    movq $SYS_exit, %rax
    syscall
```, (
  "13": t[lines = 0. `syscall` does not change `%rbx`][lines = 0. `syscall` ne change pas `%rbx`],
  "19": t[n, the number of bytes, is now in `%rax`][n, le nombre d'octets, est dans `%rax`],
  "21": t[negative: an error][négatif : une erreur],
  "22": t[zero: the end of the input][zéro : la fin de l'entrée],
  "24": t[i = 0, after `syscall`, which changes `%rcx`][i = 0, après `syscall`, qui change `%rcx`],
  "26": t[is this byte a newline?][cet octet est-il un retour à la ligne ?],
  "28": t[yes: one more line][oui : une ligne de plus],
  "30": t[next byte][octet suivant],
  "32": t[while i < n][tant que i < n],
  "37": t[the function of the previous example][la fonction de l'exemple précédent],
  "38": t[exit code 0: success][code de sortie 0 : succès],
  "41": t[exit code 1: failure][code de sortie 1 : échec],
))

#pagebreak(weak: true)
== #t[Finding a crash][Trouver un plantage]

#lead(t[This program should add three numbers and return 60. It uses the `total` function of chapter #chapter(<loops>), and stops with a segmentation fault:][Ce programme devrait additionner trois nombres et renvoyer 60. Il utilise la fonction `total` du chapitre #chapter(<loops>), et s'arrête sur une erreur de segmentation :])

```asm
.global _start

SYS_exit = 60

.section .data
numbers: .quad 10, 20, 30

.section .text
_start:
    movq numbers(%rip), %rdi
    movq $3, %rsi
    call total

    movq %rax, %rdi
    movq $SYS_exit, %rax
    syscall
```

#lead(t[Build it with `as -g`, start `gdb ./sum`, and ask the three questions of chapter #chapter(<gdb>). The output is shortened here:][Construisez-le avec `as -g`, lancez `gdb ./sum`, et posez les trois questions du chapitre #chapter(<gdb>). L'affichage est raccourci ici :])

#annotated(```text
(gdb) run
Program received signal SIGSEGV

(gdb) x/i $rip
=> add (%rdi,%rcx,8),%rax

(gdb) info registers rdi rcx
rdi    0xa    10
rcx    0x0    0

(gdb) backtrace
#0  total ()
#1  _start ()
```, (
  "2": t[segmentation fault][erreur de segmentation],
  "5": t[it was reading the array][il lisait le tableau],
  "8": t[10 is not an address][10 n'est pas une adresse],
  "9": t[the first element][le premier élément],
  "13": t[`_start` gave the wrong value][`_start` a donné la mauvaise valeur],
))

#lead(t[`%rdi` holds 10, the first number, instead of the address of the array. `movq` read the memory. `leaq` gives the address:][`%rdi` contient 10, le premier nombre, au lieu de l'adresse du tableau. `movq` a lu la mémoire. `leaq` donne l'adresse :])

#side-by-side(
  (`total(numbers[0], 3)`, ```asm
    movq numbers(%rip), %rdi
```),
  (`total(numbers, 3)`, ```asm
    leaq numbers(%rip), %rdi
```),
)

#t[The program now returns 60. Check it with `echo $?`.][Le programme renvoie maintenant 60. Vérifiez avec `echo $?`.]

#counter(heading).update(0)
#set heading(numbering: "A.1")

= #t[Intel Syntax][La syntaxe Intel]

#lead(t[The Intel and AMD manuals, Windows tools and most disassemblers use Intel syntax. The instructions are the same, but the destination comes first.][Les manuels d'Intel et d'AMD, les outils Windows et la plupart des désassembleurs utilisent la syntaxe Intel. Les instructions sont les mêmes, mais la destination vient en premier.])

#rows(head: ([AT&T], [Intel]),
  (`movq $42, %rax`, `mov rax, 42`),
  (`movq %rdi, %rax`, `mov rax, rdi`),
  (`movq 8(%rsp), %rax`, `mov rax, [rsp + 8]`),
  (`movq %rax, (%rdi)`, `mov [rdi], rax`),
  (`leaq (%rdi, %rsi, 4), %rax`, `lea rax, [rdi + rsi*4]`),
  (`movzbl (%rdi), %eax`, `movzx eax, byte ptr [rdi]`),
  (`cmpb $0, (%rdi)`, `cmp byte ptr [rdi], 0`),
)

#lead(t[The register gives the size. Without a register, write it:][Le registre donne la taille. Sans registre, écrivez-la :])

#rows(
  (`byte ptr`, t[1 byte][1 octet]),
  (`dword ptr`, t[4 bytes][4 octets]),
  (`qword ptr`, t[8 bytes][8 octets]),
)

#lead(t[To use this syntax with `as`:][Pour utiliser cette syntaxe avec `as` :])

```text
.intel_syntax noprefix
```

#lead(t[Two commands show Intel syntax for a program you already have, or for your own C code:][Deux commandes montrent la syntaxe Intel d'un programme existant, ou de votre propre code C :])

```sh
objdump -d -M intel ./hello
gcc -S -O1 -masm=intel main.c
```

#t[Compiled functions often begin with `endbr64`. It marks a valid target for indirect jumps, a protection against attacks, and does nothing else.][Les fonctions compilées commencent souvent par `endbr64`. Elle marque une cible valide pour les sauts indirects, une protection contre les attaques, et ne fait rien d'autre.]

= #t[Quick Reference][Aide-mémoire]

== #t[Where values go][Où vont les valeurs]

#rows(head: ([], t[function][fonction], t[system call][appel système]),
  (t[number][numéro], [], `%rax`),
  ([1], `%rdi`, `%rdi`),
  ([2], `%rsi`, `%rsi`),
  ([3], `%rdx`, `%rdx`),
  ([4], `%rcx`, `%r10`),
  ([5], `%r8`, `%r8`),
  ([6], `%r9`, `%r9`),
  (t[result][résultat], `%rax`, `%rax`),
)

== #t[Sizes][Tailles]

#rows(head: (t[suffix][suffixe], t[bytes][octets], t[type in C][type en C], t[registers][registres]), cols: (0.8, 0.7, 1.3, 1.8),
  (`b`, [1], `char`, [`%al`, `%dil`, `%r8b`]),
  (`w`, [2], `short`, [`%ax`, `%di`, `%r8w`]),
  (`l`, [4], `int`, [`%eax`, `%edi`, `%r8d`]),
  (`q`, [8], t[`long`, pointer][`long`, pointeur], [`%rax`, `%rdi`, `%r8`]),
)

== #t[Operands][Opérandes]

#rows(
  (`$5`, t[the number 5][le nombre 5]),
  (`count(%rip)`, t[the value of a variable][la valeur d'une variable]),
  (`(%rdi)`, t[the value at the address in `%rdi`][la valeur à l'adresse contenue dans `%rdi`]),
  (`8(%rdi, %rcx, 4)`, t[the value at `%rdi` + `%rcx` × 4 + 8][la valeur à `%rdi` + `%rcx` × 4 + 8]),
  (`leaq count(%rip), %rax`, t[the address itself, not the value][l'adresse elle-même, pas la valeur]),
)

#pagebreak(weak: true)
== #t[Jumps after `cmpq b, a`][Sauts après `cmpq b, a`]

#rows(head: ([], [a = b], [a ≠ b], [a < b], [a ≤ b], [a > b], [a ≥ b]), cols: (1.5, 1, 1, 1, 1, 1, 1),
  (t[signed][signé], `je`, `jne`, `jl`, `jle`, `jg`, `jge`),
  (t[unsigned][non signé], `je`, `jne`, `jb`, `jbe`, `ja`, `jae`),
)

== #t[System calls][Appels système]

#rows(head: (`%rax`, t[name][nom], `%rdi`, `%rsi`, `%rdx`, `%r10`), cols: (0.7, 1, 1, 1, 1, 1),
  ([0], [read], [fd], [buffer], [size], []),
  ([1], [write], [fd], [buffer], [size], []),
  ([3], [close], [fd], [], [], []),
  ([60], [exit], [code], [], [], []),
  ([257], [openat], [dir], [path], [flags], [mode]),
)

== #t[Before a call to C][Avant un appel à C]

+ #t[Arguments in the right registers.][Les arguments dans les bons registres.]
+ #t[`%rsp` a multiple of 16.][`%rsp` multiple de 16.]
+ #t[`%al` at 0 for `printf` and `scanf`.][`%al` à 0 pour `printf` et `scanf`.]
+ #t[Values you still need in `%rbx`, `%r12` to `%r15`, or on the stack.][Les valeurs encore utiles dans `%rbx`, `%r12` à `%r15`, ou sur la pile.]

== #t[What the error usually means][Ce que l'erreur veut souvent dire]

#rows(
  (t[segmentation fault][erreur de segmentation], t[a wrong address, a missing `ret`, or pushes and pops that do not match][une mauvaise adresse, un `ret` oublié, ou des push et pop qui ne correspondent pas]),
  (t[floating point exception][exception en point flottant], t[a division by 0, or `%rdx` not prepared][une division par 0, ou `%rdx` non préparé]),
  (t[crash inside `printf`][plantage dans `printf`], t[the stack is not aligned][la pile n'est pas alignée]),
  (t[undefined reference][undefined reference], t[a misspelled label, or a missing `.global`][une étiquette mal écrite, ou un `.global` oublié]),
  (t[wrong exit code][mauvais code de sortie], t[a value over 255: only the lowest byte is kept][une valeur au-dessus de 255 : seul l'octet le plus bas est gardé]),
)
