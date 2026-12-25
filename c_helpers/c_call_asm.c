// Calls the learner's assembly function with a few different arrays

extern long sum_array(const long *numbers, long count);

int main(void) {
    long three[] = {2, 3, 7};
    long negative[] = {100, -30, 5, -80, 1000};

    if (sum_array(three, 3) != 12) return 1;
    if (sum_array(negative, 5) != 995) return 2;
    if (sum_array(three, 0) != 0) return 3;
    return 0;
}
