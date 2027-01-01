// MIT License, see LICENSE
// Reads must update the local. A replacement fread can also save its address.
#include <stdio.h>
static unsigned *saved;
static void bump(void) { if (saved) ++*saved; }
static void (*volatile tick)(void) = bump;

#ifdef REPLACE
__attribute__((noinline)) size_t fread(void *p, size_t width, size_t n, FILE *file) {
    saved = p;
    *saved = 42;
    return n;
}
#endif

int main(void) {
    unsigned x = 0, sum = 0;
    if (fread(&x, sizeof x, 1, stdin) != 1 || x != 42) return 1;
    for (unsigned i = 0; i != 4; ++i) {
        tick();
        sum += x;
    }
#ifdef REPLACE
    if (sum != 178) return 2;
#else
    if (sum != 168) return 3;
    unsigned y = 0;
    saved = &y;
    if (fread(&y, sizeof y, 1, stdin) != 1 || y != 10) return 4;
    for (unsigned i = 0; i != 4; ++i) {
        tick();
        sum += y;
    }
    if (sum != 218) return 5;
#endif
    return 0;
}
