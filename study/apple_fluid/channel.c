// MIT License, see LICENSE
// Differential check for warm, cold and zero-step states. The simulation
// and its boundary conditions come directly from the unchanged worker.
#include <stdio.h>
#include "../../benchmarks/native10/fluid.c"

static unsigned (*volatile simulate)(unsigned *, unsigned, unsigned *, unsigned *) = fluid;

int main(void) {
    unsigned src[16 * 16 * 9], dst[16 * 16 * 9], seed = 42;
    const unsigned steps[] = {0, 1, 2, 7, 8, 17};
    for (unsigned trial = 0; trial < 12; ++trial) {
        for (unsigned i = 0; i < 16 * 16 * 9; ++i) {
            seed = 1664525u * seed + 1013904223u;
            float w = i % 9 == 0 ? 4.0f : ((i % 9 - 1) & 2) ? 0.25f : 1.0f;
            float value = w * (1.0f + (trial ? (float)(seed >> 24) / 4096.0f : 0.0f));
            memcpy(&src[i], &value, sizeof(value));
        }
        for (unsigned j = 0; j < sizeof steps / sizeof *steps; ++j) {
            if (simulate(src, steps[j], dst, NULL) != sizeof dst / sizeof *dst) return 1;
            if (fwrite(dst, 1, sizeof dst, stdout) != sizeof dst) return 2;
        }
    }
    return 0;
}
