/* Compare complete buffers for independent planes, tails and overlapping outputs. */
#include <stdio.h>
#include <string.h>
#include "../../benchmarks/extended/operations.c"

static U (*volatile run)(U *, U, U *, U *) = composite;
static U buf[1024], ref[1024];

int main(void) {
    U state = 6831, trials = 0;
    for (U n = 0; n <= 257; ++n) {
        for (U offset = 0; offset < 4; ++offset) {
            U src = 24 + offset;
            U dst[] = {src - 1, src, src + 1, src + n, src + 2 * n - 1, src + 2 * n, 600 + offset};
            for (U j = 0; j < sizeof dst / sizeof dst[0]; ++j) {
                for (U k = 0; k < 1024; ++k)
                    ref[k] = state = state * 1664525u + 1013904223u;
                memcpy(buf, ref, sizeof buf);
                for (U k = 0; k < n; ++k) {
                    U x = ref[src + k], y = ref[src + n + k], a = x >> 24, v = 0xff000000u;
                    for (U z = 0; z < 24; z += 8)
                        v |= (((x >> z & 255) * a + (y >> z & 255) * (255 - a) + 127) / 255) << z;
                    ref[dst[j] + k] = v;
                }
                if (run(buf + src, n, buf + dst[j], NULL) != n || memcmp(buf, ref, sizeof buf)) {
                    printf("Mismatch n=%u src=%u dst=%u\n", n, src, dst[j]);
                    return 1;
                }
                ++trials;
            }
        }
    }
    printf("PASS %u RGBA tail, alignment and alias cases\n", trials);
    return 0;
}
