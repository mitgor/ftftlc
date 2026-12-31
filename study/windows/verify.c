/* Edge cases outside the timing harness. Use the actual kernels through
   function pointers and independent scalar reference computations. */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../benchmarks/suite/kernels.c"
#include "../../benchmarks/extended/operations.c"

typedef U (*kernel)(U *, U, U *, U *);
static kernel volatile dispatch[] = {fir, heapsort, structural, lookup};
static U input[8192], expected[8192], out[8192], seed = 193;
static U next_word(void) {
    seed = 1664525u * seed + 1013904223u;
    return seed ^ (seed >> 13);
}

static int order(const void *a, const void *b) {
    U x = *(const U *)a, y = *(const U *)b;
    return (x > y) - (x < y);
}
static int heaps(void) {
    const U lengths[] = {0, 1, 2, 15, 128, 511, 1023, 1024, 1025, 1535, 1536, 1537, 2047, 2048, 2815, 2816, 2817, 4096};
    for (U j = 0; j < sizeof lengths / sizeof lengths[0]; ++j) {
        U n = lengths[j];
        for (U mode = 0; mode < 6; ++mode) {
            for (U i = 0; i < n; ++i) {
                input[i] = mode == 0   ? i
                           : mode == 1 ? n - i
                           : mode == 2 ? 3
                           : mode == 3 ? next_word() % 17
                           : mode == 4 ? (i & 1 ? 0u : ~0u)
                                       : next_word();
                expected[i] = input[i] ^ 0x80000000u;
            }
            qsort(expected, n, sizeof(U), order);
            out[n] = 123456;
            if (dispatch[1](input, n, out, 0) != n || out[n] != 123456 || memcmp(out, expected, 4 * n))
                return 1;
        }
    }
    return 0;
}
static int windows(void) {
    const U offsets[] = {0, 1, 4, 15, 16, 17, 128, 255, 512, 518, 1024};
    for (U n = 0; n <= 193; ++n) {
        for (U j = 0; j < sizeof offsets / sizeof offsets[0]; ++j) {
            U dst = offsets[j];
            for (U i = 0; i < 1280; ++i)
                input[i] = expected[i] = next_word();
            for (U i = 0; i < n; ++i) {
                U sum = 128;
                for (U k = 16; k; --k)
                    sum += expected[15 + i + k] * expected[511 + k];
                expected[dst + i] = sum / 256;
            }
            if (dispatch[0](input + 16, n, input + dst, input + 512) != n ||
                memcmp(input, expected, 1280 * 4))
                return 2;
        }
    }
    return 0;
}
static int scans(void) {
    const char chars[] = "[],:{}x\"\\\\, ";
    for (U k = 0; k < 5000; ++k) {
        U n = k < 256 ? k : 64 + next_word() % 256;
        U dst = k % 3 == 0 ? 0 : k % 3 == 1 ? 8 : 512;
        unsigned char *p = (unsigned char *)input;
        memset(input, 0, sizeof input);
        for (U i = 0; i < n; ++i)
            p[i] = chars[next_word() % (sizeof chars - 1)];
        if (n > 64) {
            p[0] = '"';
            U end = (k & 1) ? 32 : 64;
            U run = k % end;
            memset(p + 1, 'a', end - 1);
            memset(p + end - run, 92, run);
            p[end] = '"';
        }
        memcpy(expected, input, sizeof input);
        U total = 0, quote = 0;
        for (U i = 0; i < n; ++i) {
            U c = ((unsigned char *)expected)[i];
            if (quote && c == 92)
                ++i;
            else if (c == 34)
                quote = 1 - quote;
            else if (!quote && c && strchr("[]{}:,", c))
                expected[dst + total++] = i;
        }
        if (dispatch[2](input, n, input + dst, 0) != total || memcmp(input, expected, sizeof input)) return 3;
    }
    return 0;
}
static int probes(void) {
    for (U j = 0; j < 32; ++j) {
        for (U i = 0; i < 1024; ++i) {
            input[2 * i] = i % 7 ? next_word() : 0;
            input[2 * i + 1] = next_word();
        }
        for (U i = 0; i < 1024; ++i) {
            U key = input[2048 + i] = i % 2 ? next_word() : input[2 * i];
            U slot = (key * 2654435761u) / 4194304u;
            for (U k = 0; k < 1024; ++k) {
                U at = 2 * ((slot + k) % 1024);
                if (input[at] == 0 || input[at] == key) {
                    expected[i] = input[at + 1];
                    break;
                }
            }
        }
        if (dispatch[3](input, 1024, out, 0) != 1024 || memcmp(out, expected, 4096)) return 4;
    }
    return 0;
}
int main(void) {
    int code = heaps();
    if (!code) code = windows();
    if (!code) code = scans();
    if (!code) code = probes();
    if (code)
        printf("FAIL %d\n", code);
    else
        puts("PASS 108 heaps, 2134 FIR blocks, 5000 scans, 32768 queries");
    return code;
}
