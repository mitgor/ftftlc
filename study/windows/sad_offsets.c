// MIT License, see LICENSE
// A quartet of 256-byte reductions ends 15 ZMM displacements after
// the second plane starts. Exercise both limits and unaligned gaps.
#include <stdint.h>
typedef unsigned char Byte;
typedef uint32_t U;
typedef void (*Kernel)(const Byte *, U, U *);

#define SAD(GAP)                                                          \
static void sad##GAP(const Byte *src, U n, U *out) {                       \
    for (U j = 0; j < n; ++j) {                                           \
        const Byte *a = src + j * 256, *b = a + GAP;                      \
        U sum = 0;                                                        \
        for (U i = 0; i < 256; ++i) {                                     \
            int d = a[i] - b[i];                                          \
            sum += d < 0 ? -d : d;                                        \
        }                                                                 \
        out[j] = sum;                                                     \
    }                                                                     \
}
SAD(7168)
SAD(7232)
SAD(8193)
SAD(15360)
SAD(15424)

static Kernel volatile kernels[] = {sad7168, sad7232, sad8193, sad15360, sad15424};
static const U gaps[] = {7168, 7232, 8193, 15360, 15424};
static Byte data[1 + 15424 + 11 * 256];

int main(void) {
    U state = 42;
    for (U i = 0; i < sizeof(data); ++i) {
        state = state * 1664525u + 1013904223u;
        data[i] = state >> 24;
    }
    for (U k = 0; k < sizeof(gaps) / sizeof(*gaps); ++k) {
        for (U n = 0; n <= 11; ++n) {
            U out[12] = {0};
            kernels[k](data + 1, n, out);
            if (out[n]) return 1;
            for (U j = 0; j < n; ++j) {
                U expected = 0;
                for (U i = 1 + j * 256; i <= (j + 1) * 256; ++i) {
                    int d = data[i] - data[i + gaps[k]];
                    expected += d < 0 ? -d : d;
                }
                if (out[j] != expected) return 2;
            }
        }
    }
    return 0;
}
