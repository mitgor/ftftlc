/* Compare the entire buffer, including future input when the store leads a plane. */
#include <stdio.h>
#include <string.h>
#include "../../benchmarks/extended/operations.c"

static U (*volatile run)(U *, U, U *, U *) = composite;
static U buf[4096], ref[4096];

int main(void) {
    U state = 27, trials = 0;
    for (U n = 1; n <= 385; ++n) {
        for (U plane = 0; plane < 2; ++plane) {
            for (U gap = 0; gap <= 40; ++gap) {
                U src = 24 + n % 4, dst = src + plane * n + gap;
                for (U k = 0; k < 4096; ++k)
                    ref[k] = state = state * 1664525u + 1013904223u;
                memcpy(buf, ref, sizeof buf);
                for (U k = 0; k < n; ++k) {
                    U x = ref[src + k], y = ref[src + n + k], a = x >> 24, v = 0xff000000u;
                    for (U z = 0; z < 24; z += 8)
                        v |= (((x >> z & 255) * a + (y >> z & 255) * (255 - a) + 127) / 255) << z;
                    ref[dst + k] = v;
                }
                if (run(buf + src, n, buf + dst, NULL) != n || memcmp(buf, ref, sizeof buf)) {
                    printf("Mismatch n=%u plane=%u gap=%u\n", n, plane, gap);
                    return 1;
                }
                ++trials;
            }
        }
    }
    printf("PASS %u forward alias cases\n", trials);
    return 0;
}
