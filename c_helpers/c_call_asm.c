// Calls the learner's assembly function with a few different values

extern long multiply3(long a, long b, long c);

int main(void) {
    if (multiply3(2, 3, 7) != 42) return 1;
    if (multiply3(10, 10, 10) != 1000) return 2;
    if (multiply3(-1, 5, 4) != -20) return 3;
    return 0;
}
