// MIT License, see LICENSE
// Exercise a 32-bit query index from UINT_MAX - 3 through zero and
// compare against GCC. Reserve 16 GiB of virtual space, with only the
// first and last pages accessible. No physical backing for the gap.
#define _GNU_SOURCE
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>
typedef unsigned U;

static U wrapping(U *p, U n, U *out) {
    for (U i = 0; i < n; ++i) {
        U key = p[i - 4u], slot = (key * 2654435761u) >> 27;
        while (p[2 * slot] && p[2 * slot] != key)
            slot = (slot + 1) & 31;
        out[i] = p[2 * slot + 1];
    }
    return n;
}
static U (*volatile call)(U *, U, U *) = wrapping;

int main(void) {
    size_t page = getpagesize(), span = 1ULL << 34;
    unsigned char *map = mmap(0, span, PROT_NONE, MAP_ANONYMOUS | MAP_PRIVATE, -1, 0);
    if (map == MAP_FAILED || mprotect(map, page, PROT_READ | PROT_WRITE) ||
        mprotect(map + span - page, page, PROT_READ | PROT_WRITE)) return 1;
    U *p = (U *)map;
    for (U i = 0; i < 32; ++i) {
        p[2 * i] = i % 16 ? 1 : 0;
        p[2 * i + 1] = 100 + i;
    }
    for (U k = 0; k < 4; ++k) p[k - 4u] = k + 1;
    U out[70];
    for (U n = 0; n <= 68; ++n) {
        out[n] = 0xdecafbad;
        if (call(p, n, out) != n || out[n] != 0xdecafbad || fwrite(out, sizeof *out, n, stdout) != n) return 2;
    }
    return munmap(map, span) != 0;
}
