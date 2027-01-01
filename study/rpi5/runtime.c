// MIT License, see LICENSE
// Exercise the emitted Linux runtime through indirect calls, including the
// aligned bulk loop and both overlapping directions at a protected page.
#include <stdatomic.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

static void *(*volatile copy)(void *, const void *, size_t) = memcpy;
static void *(*volatile move)(void *, const void *, size_t) = memmove;
static atomic_uint counter;

static int check(unsigned char *p, size_t src, size_t dst, size_t n, int disjoint) {
    for (size_t i = 0; i < 4096; ++i) p[i] = (unsigned char)(i * 73 + i / 7);
    if ((disjoint ? copy : move)(p + dst, p + src, n) != p + dst) return 1;
    for (size_t i = 0; i < 4096; ++i) {
        size_t j = i >= dst && i < dst + n ? src + (i - dst) : i;
        if (p[i] != (unsigned char)(j * 73 + j / 7)) {
            fprintf(stderr, "copy failed at %zu (src %zu dst %zu length %zu)\n", i, src, dst, n);
            return 1;
        }
    }
    return 0;
}

int main(void) {
    if (atomic_fetch_add(&counter, 7) != 0) return 1;
    unsigned expected = 7;
    if (!atomic_compare_exchange_strong(&counter, &expected, 9) || atomic_load(&counter) != 9) return 2;

    size_t page = getpagesize();
    unsigned char *base = mmap(NULL, 2 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (page < 4096 || base == MAP_FAILED || mprotect(base + page, page, PROT_NONE)) return 3;
    unsigned char *p = base + page - 4096;
    for (size_t n = 0; n <= 1152; ++n) {
        size_t end = 4096 - n, gap = 1 + n % 67;
        if (check(p, n % 16, end, n, 1) || check(p, end, n % 16, n, 1) ||
            check(p, end, end - gap, n, 0) || check(p, end - gap, end, n, 0) ||
            check(p, end, end, n, 0)) return 4;
    }
    return munmap(base, 2 * page) != 0;
}
