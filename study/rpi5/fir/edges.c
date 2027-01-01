#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "params.h"
extern int rescue_fir_prepare(const float*, int64_t, float*, float*, int64_t*, int64_t*);
extern int rescue_fir_cached(const float*, int64_t, int64_t, const float*, const float*, const int64_t*, const int64_t*,
                             float*);

static float src[2 * 128 + 4], result[2 * 256 + 8], packed[120], rev[120];
static int64_t phase[5], idx[5];

int main(void) {
    uint32_t seed = 49;
    for (unsigned j = 0; j < sizeof src / sizeof *src; j++) {
        seed = 1664525u * seed + 1013904223u;
        src[j] = ((int)(seed >> 13) - 262144) * 0x1p-19f;
    }
    for (int first = 0; first < 25; ++first) {
        if (rescue_fir_prepare(h, first, packed, rev, phase, idx)) return 1;
        fwrite(packed, sizeof packed, 1, stdout);
        fwrite(rev, sizeof rev, 1, stdout);
        fwrite(phase, sizeof phase, 1, stdout);
        fwrite(idx, sizeof idx, 1, stdout);
        for (int n = 0; n <= 128; n += (n < 28 ? 1 : 5)) {
            for (int tail = 0; tail < 5; ++tail) {
                int count = 5 * ((n + 2) / 3) + tail;
                int off = 1 + ((n + tail) & 3);
                memset(result, 0xA5, sizeof result);
                if (rescue_fir_cached(src + (first & 3), n, count, packed, rev, phase, idx, result + off)) return 2;
                fwrite(result, sizeof result, 1, stdout);
            }
        }
    }
    if (!rescue_fir_cached(src, -1, 0, packed, rev, phase, idx, result)) return 3;
    phase[3] = 5;
    if (!rescue_fir_cached(src, 128, 1, packed, rev, phase, idx, result)) return 4;
    return ferror(stdout);
}
