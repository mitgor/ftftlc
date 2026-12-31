/* Native differential tests. This program is never timed. */
#include <unistd.h>
#include "../../benchmarks/suite/kernels.c"

typedef U (*operation)(U *, U, U *, U *);

/* Exercise different tap counts, constants and remainder coefficients. */
#define SMOOTH(fn, width, bias, shift)                                  \
    U fn(U *samples, U size, U *dest, U *weights) {                     \
        for (U j = 0; j < size; ++j) {                                  \
            U value = bias;                                             \
            for (U t = 0; t < width; ++t)                               \
                value += samples[j + t] * weights[t];                   \
            dest[j] = value >> shift;                                   \
        }                                                               \
        return size;                                                    \
    }

SMOOTH(pair_sum, 2, 0, 0)
SMOOTH(triple, 3, 5, 6)
SMOOTH(five, 5, 0x80000000u, 31)
SMOOTH(eight, 8, 0, 7)
SMOOTH(thirteen, 13, 61, 2)

/* Similar loops where stores or coefficient offsets prevent the rewrite. */
U reversed(U *x, U n, U *y, U *w) {
    for (U i = 0; i < n; ++i) {
        U sum = 17;
        for (U k = 0; k < 8; ++k)
            sum += x[i + k] * w[7 - k];
        y[i] = sum >> 4;
    }
    return n;
}

U side_effect(U *x, U n, U *y, U *w) {
    for (U i = 0; i < n; ++i) {
        U sum = 17;
        for (U k = 0; k < 8; ++k)
            sum += x[i + k] * w[k];
        y[i] = sum >> 4;
        ++w[0];
    }
    return n;
}

#define COUNT(fn, length, delta, qual)                         \
    U fn(U *src, U n, U *bins, U *unused) {                    \
        qual U *p = bins;                                      \
        for (U j = 0; j < length; ++j) p[j] = 0;               \
        for (U j = 0; j < n; ++j) {                            \
            U u = src[j];                                      \
            ++p[u & 255];                                      \
            ++p[(u >> 8) & 255];                               \
            p[(u >> 16) & 255] += delta;                       \
            ++p[u >> 24];                                      \
        }                                                      \
        return length;                                         \
    }

COUNT(distribution, 256, 1, )
COUNT(partial, 255, 1, )
COUNT(weighted, 256, 2, )
COUNT(observable, 256, 1, volatile)

static operation volatile run[] = {
    fir, pair_sum, triple, five, eight, thirteen, reversed, side_effect,
    histogram, distribution, partial, weighted, observable
};

static U storage[1536];
static U seed = 937;

static void emit(U value) {
    if (write(1, &value, sizeof(value)) != sizeof(value)) _exit(1);
    if (write(1, storage, sizeof(storage)) != sizeof(storage)) _exit(1);
}

int main(void) {
    const U lengths[] = {0, 1, 2, 7, 8, 15, 16, 17, 30, 31, 32, 33, 47, 48, 49, 63, 64, 65,
                         127, 128, 129, 255, 256, 257, 511, 512, 513, 518, 519, 520, 521, 601};
    for (U op = 0; op < sizeof(run)/sizeof(run[0]); ++op) {
        for (U i = 0; i < sizeof(lengths)/sizeof(lengths[0]); ++i) {
            U n = lengths[i];
            for (U mode = 0; mode < 10; ++mode) {
                for (U k = 0; k < sizeof(storage)/sizeof(storage[0]); ++k) {
                    seed = seed * 1664525u + 1013904223u;
                    storage[k] = mode == 8 ? 0xaaaaaaaa : mode == 9 ? ~0u : seed;
                }
                U *src = storage + 24 + i % 4;
                U *weights = storage + 685 + i % 3;
                U *out = storage + 800 + i % 3;
                if (mode == 1) out = src;
                if (mode == 2) out = src + 1;
                if (mode == 3) out = src - 3;
                if (mode == 4) out = weights;
                if (mode == 5) out = weights + 1;
                if (mode == 6) weights = src + 2;
                if (mode == 7) out = src + n + 15;
                emit(run[op](src, n, out, weights));
            }
        }
    }
    return 0;
}
