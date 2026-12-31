/* Exercise the original functions through a volatile dispatch. Check
   all words, including sentinels, against a separate scalar computation. */
#include <stdio.h>
#include <string.h>
#include "../../benchmarks/suite/kernels.c"
#include "../../benchmarks/extended/operations.c"

typedef U (*kernel)(U *, U, U *, U *);
static kernel volatile parse = decimal, probe = lookup;
static U actual[4096], expect[4096], seed = 14237;

static U draw(void) {
    seed = seed * 1664525u + 1013904223u;
    return seed ^ (seed >> 17);
}

static int fields(U n, U mode, U dest) {
    memset(expect, 0x5a, sizeof expect);
    unsigned char *p = (unsigned char *)(expect + 16);
    for (U j = 0; j < n; ++j) {
        U x = draw() >> 24;
        if (mode == 0) p[j] = ',';
        if (mode == 1) p[j] = '9';
        if (mode == 2) p[j] = j % 11 == 10 ? ',' : '0' + x % 10;
        if (mode == 3) p[j] = j % 31 == 30 ? ',' : '9';
        if (mode == 4) p[j] = x < 42 ? ',' : x;
        if (mode == 5) p[j] = j % 10 == 9 ? ',' : x;
    }
    memcpy(actual, expect, sizeof actual);
    U count = 0, acc = 0;
    for (U j = 0; j < n; ++j) {
        if (p[j] == ',') {
            expect[dest + count++] = acc;
            acc = 0;
        } else {
            acc = (acc << 3) + (acc << 1) + p[j] - 48u;
        }
    }
    return parse(actual + 16, n, actual + dest, 0) != count || memcmp(actual, expect, sizeof actual);
}

static int chain(U length, U dest) {
    /* Start at the last slot. Empty keys have nonzero payloads. */
    U key = 1;
    while ((key * 2654435761u >> 22) != 1023) ++key;
    for (U j = 0; j < 1024; ++j) {
        expect[2 * j] = ((j + 1) % 1024 < length) ? key + 1 : 0;
        expect[2 * j + 1] = draw();
        expect[2048 + j] = j % 4 == 0 ? key : j % 4 == 1 ? 0 : draw();
    }
    if (length % 2) expect[2 * ((length + 1022) % 1024)] = key;
    memcpy(actual, expect, sizeof actual);
    for (U j = 0; j < 1024; ++j) {
        U q = expect[2048 + j];
        U pos = (q * 2654435761u) / 4194304u;
        for (U k = 0; k < 1024; ++k) {
            U at = 2 * ((pos + k) % 1024);
            if (!expect[at] || expect[at] == q) {
                expect[dest + j] = expect[at + 1];
                break;
            }
        }
    }
    return probe(actual, 1024, actual + dest, 0) != 1024 || memcmp(actual, expect, sizeof actual);
}

int main(void) {
    for (U n = 0; n <= 512; ++n)
        for (U mode = 0; mode < 6; ++mode)
            if (fields(n, mode, 512) || fields(n, mode, 16) || fields(n, mode, 18)) return 1;
    if (probe(actual, 0, actual, 0) != 0) return 2;
    for (U n = 0; n < 64; ++n)
        if (chain(n, 3072) || chain(n, 2049)) return 3;
    if (chain(1022, 3072) || chain(1023, 3072)) return 4;
    puts("PASS 9234 byte streams, 133120 queries and empty input");
    return 0;
}
