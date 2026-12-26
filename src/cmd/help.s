.section .text

# asmlings help
cmd_help:
    call print_banner
    leaq help_text(%rip), %rdi
    xorl %esi, %esi
    call render_text
    jmp print_newline

.section .data
help_text:
    .ascii "Learn x86-64 assembly by fixing small programs.\n\n"
    .ascii "USAGE\n\n"
    .ascii "  ./asmlings\n\n"
    .ascii "Shows the current exercise, and checks it each time you save.\n\n"
    .ascii "COMMANDS\n\n"
    .ascii "| list | show all exercises and your progress\n"
    .ascii "| hint [N] [LEVEL] | show a hint, from 1 (small) to 3 (big)\n"
    .ascii "| check N | check one exercise\n"
    .ascii "| run N [ARGS] | run one exercise with your own input\n"
    .ascii "| reset N | start an exercise again, yours is kept as .bak\n"
    .ascii "| watch | same as no command\n"
    .ascii "| help | show this message\n\n"
    .ascii "N is a number or a name: 6, hello or exercises/06_hello.s\n"
    .byte 0
