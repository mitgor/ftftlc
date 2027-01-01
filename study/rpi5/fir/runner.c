#include <stdint.h>
#include <stdio.h>
#include <time.h>
#include <string.h>
#include "params.h"
#define N 2401200
#define M 4002000
static unsigned char raw[2 * N];
static float src[2 * N], iq[2 * M], packed[120], rev[120];
static int64_t phase[5], idx[5];
extern int rescue_fir_prepare(const float*, int64_t, float*, float*, int64_t*, int64_t*);
extern int rescue_fir_cached(const float*, int64_t, int64_t, const float*, const float*, const int64_t*, const int64_t*,
                             float*);
static double cpu(void) {
    struct timespec t;
    if (clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &t)) return -1;
    return t.tv_sec + t.tv_nsec * 1e-9;
}
int main(void) {
    if (fread(raw, 1, sizeof raw, stdin) != sizeof raw) return 1;
    for (int j = 0; j < 2 * N; j++) src[j] = ((float)raw[j] - 127.5f) / 128.f;
    if (rescue_fir_prepare(h, 0, packed, rev, phase, idx)) return 2;
    for (int k = 0; k < 4; k++) {
        memset(iq, 0x80 + k, sizeof iq);
        double t = cpu();
        if (rescue_fir_cached(src, N, M, packed, rev, phase, idx, iq)) return 3;
        double end = cpu();
        if (t < 0 || end <= t) return 4;
        fprintf(stderr, "fir %.9f\n", end - t);
        if (fwrite(iq, 1, sizeof iq, stdout) != sizeof iq) return 5;
    }
    return 0;
}
