// The C functions of the exercises that call C. They work like the usual ones,
// but always crash when %rsp is not a multiple of 16 at the call. The usual
// ones only crash sometimes, so the mistake could go unseen.

#include <stdarg.h>
#include <stdio.h>

// A frame starts 16 bytes below the %rsp of the call
#define CHECK_STACK() \
    if ((unsigned long)__builtin_frame_address(0) % 16) *(volatile int *)0 = 0

int puts(const char *text) {
    CHECK_STACK();
    return fprintf(stdout, "%s\n", text);
}

unsigned long strlen(const char *text) {
    CHECK_STACK();
    unsigned long length = 0;
    while (text[length]) length++;
    return length;
}

// Recent C libraries give scanf another name: ask for this one
int strict_scanf(const char *format, ...) __asm__("scanf");

int strict_scanf(const char *format, ...) {
    CHECK_STACK();
    va_list arguments;
    va_start(arguments, format);
    int count = vfscanf(stdin, format, arguments);
    va_end(arguments);
    asm("xorl %%esi, %%esi" : : : "rsi");   // not preserved: never keep n there
    return count;
}

int printf(const char *format, ...) {
    CHECK_STACK();
    va_list arguments;
    va_start(arguments, format);
    int count = vfprintf(stdout, format, arguments);
    va_end(arguments);
    return count;
}
