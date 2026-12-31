// MIT License, see LICENSE
// Exercise a fixed upper bound below the ordinary sixteen-block group.
// The first pass checks every lane and the second feeds the timing driver.
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

typedef uint32_t U;
static signed char data[4096];
static U words[16];
static volatile U lengths[] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15};

static U dots(const signed char* d, U n, U* out) {
    if (n > 15) return 0;
    for (U j = 0; j < n; ++j) {
        const signed char* a = d + j * 32;
        const signed char* b = a + 2048;
        int s = 0;
        for (size_t t = 0; t < 32; ++t) s += a[t] * b[t];
        out[j] = (U)s;
    }
    return n;
}
static U (*volatile kernel)(const signed char*, U, U*) = dots;

int main(void) {
    for (size_t j = 0; j < sizeof data; ++j) data[j] = (signed char)(j * 83 + j / 17 + 113);
    for (U n = 0; n <= 16; ++n) {
        words[n & 15] = 0xabcdef;
        U count = kernel(data, n, words);
        if (count != (n == 16 ? 0 : n) || words[n & 15] != 0xabcdef) return 1;
        for (U j = 0; j < count; ++j) {
            int ref = 0;
            for (int t = 31; t >= 0; --t) {
                size_t at = j * 32 + t;
                ref += data[at] * data[at + 2048];
            }
            if (words[j] != (U)ref) return 2;
        }
    }
    U repeats;
    while (scanf("%u", &repeats) == 1 && repeats) {
        U total = 0;
        for (U i = 0; i < repeats; ++i)
            for (U n = 0; n < 15; ++n) total += kernel(data, lengths[n], words);
        printf("%u\n", total);
        fflush(stdout);
    }
    return 0;
}
