// MIT License, see LICENSE
// Put the last valid word immediately before a protected page. An even
// length leaves one parent with a left child but no right child.
#define _GNU_SOURCE
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>
#include "../../benchmarks/suite/kernels.c"

static U (*volatile sort_heap)(U *, U, U *, U *) = heapsort;

int main(void) {
    U input[1024];
    size_t page = getpagesize();
    unsigned char *base = mmap(NULL, 2 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (page < sizeof input || base == MAP_FAILED || mprotect(base + page, page, PROT_NONE)) return 1;
    U seed = 193;
    for (U n = 0; n <= 1024; ++n) {
        U *out = (U *)(base + page) - n;
        for (U i = 0; i < n; ++i) {
            seed = seed * 1664525u + 1013904223u;
            U j = seed % (i + 1);
            if (j != i) input[i] = input[j];
            input[j] = i ^ 0x80000000u;
        }
        if (sort_heap(input, n, out, NULL) != n) return 2;
        for (U i = 0; i < n; ++i) {
            if (out[i] != i) {
                fprintf(stderr, "heap length %u failed at %u\n", n, i);
                return 3;
            }
        }
    }
    return munmap(base, 2 * page) != 0;
}
