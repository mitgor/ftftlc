// MIT License, see LICENSE
// Inputs, weights and output end at inaccessible pages. Exercise every
// 32-output tail, wrapping products, and partial base-128 values.
#include <stddef.h>
#include <sys/mman.h>
#include "../../../benchmarks/extended/operations.c"

// A multiple of both 4 KiB x64 and 16 KiB Apple Silicon page sizes.
enum { page = 16384 };
typedef U (*Kernel)(U *, U, U *, U *);

#define WINDOW(T, B, S)                                         \
static U window##T(U *src, U n, U *out, U *weights) {           \
    for (U i = 0; i < n; ++i) {                                 \
        U sum = B;                                              \
        for (U k = 0; k < T; ++k) sum += src[i+k] * weights[k]; \
        out[i] = sum >> S;                                      \
    }                                                           \
    return n;                                                   \
}
WINDOW(2, 0, 0)
WINDOW(3, ~0u, 31)
WINDOW(7, 0, 3)
WINDOW(8, 0x7fffffffu, 1)
WINDOW(9, 0x80000001u, 0)
WINDOW(16, 128, 8)
static Kernel volatile filters[] = {window2, window3, window7, window8, window9, window16};
static Kernel volatile decode = varints;

static U random_word(void) {
    static U x = 1234567;
    x ^= x << 13;
    x ^= x >> 17;
    x ^= x << 5;
    return x;
}

static int windows(U *input, U *coeff, U *output) {
    const U taps[] = {2, 3, 7, 8, 9, 16}, biases[] = {0, ~0u, 0, 0x7fffffffu, 0x80000001u, 128};
    const U shifts[] = {0, 31, 3, 1, 0, 8};
    for (U t = 0; t < sizeof taps / sizeof *taps; ++t) {
        U count = taps[t], *w = coeff - count;
        for (U n = 0; n <= 129; ++n) {
            U *src = input - (n + count - 1), *out = output - n;
            for (U k = 0; k < count; ++k) w[k] = random_word();
            for (U k = 0; k < n + count - 1; ++k) src[k] = random_word();
            // Check the ordinary path, exact symmetry, and a single
            // mismatched pair at each possible distance from the edge.
            U modes = count == 8 || count == 16 ? 2 + count / 2 : 1;
            for (U mode = 0; mode < modes; ++mode) {
                if (mode)
                    for (U k = 0; k < count / 2; ++k) w[count-1-k] = w[k];
                if (mode >= 2) w[count - 1 - (mode - 2)] ^= 1;
                out[-1] = 12345;
                if (filters[t](src, n, out, w) != n || out[-1] != 12345) return 3;
                for (U j = 0; j < n; ++j) {
                    U sum = biases[t];
                    for (U k = count; k; --k) sum += src[j+k-1] * w[k-1];
                    if (out[j] != (sum >> shifts[t])) return 4;
                }
            }
        }
    }
    return 0;
}

static int streams(U *input, U *output) {
    for (U n = 0; n <= 256; ++n) {
        U words = (n + 3) / 4, *src = input - words;
        for (U length = 0; length <= 5; ++length) {
            U expected[256], count = 0;
            for (U k = 0; k < words; ++k) src[k] = 0;
            for (U i = 0; i < n;) {
                U width = length ? length : 1 + random_word() % 5;
                U v = 0;
                for (U j = 0; j < width && i < n; ++j, ++i) {
                    U byte = random_word() & 127;
                    v += byte << (7 * j);
                    if (j + 1 == width) expected[count++] = v;
                    else byte |= 128;
                    src[i / 4] |= byte << (8 * (i % 4));
                }
            }
            U *out = output - count;
            out[-1] = 87654;
            if (decode(src, n, out, NULL) != count || out[-1] != 87654) return 5;
            for (U k = 0; k < count; ++k)
                if (out[k] != expected[k]) return 6;
        }
    }
    // The first one-byte result overwrites the next three input bytes.
    // The second store then clears the following word before it is read.
    U alias[8] = {0x01010101u, 0x02020202u};
    if (decode(alias, 8, alias, NULL) != 8 || alias[0] != 1) return 9;
    for (U i = 1; i < 8; ++i)
        if (alias[i] != 0) return 10;

    // A fifth continuation as the last byte must fall back without a store.
    input[-2] = 0x80808080u;
    input[-1] = 128;
    return decode(input - 2, 5, output, NULL) ? 7 : 0;
}

int main(void) {
    char *buf = mmap(NULL, 6 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (buf == MAP_FAILED) return 1;
    for (U i = 1; i < 6; i += 2)
        if (mprotect(buf + i * page, page, PROT_NONE)) return 2;
    U *src = (U *)(buf + page), *out = (U *)(buf + 5 * page);
    int err = windows(src, (U *)(buf + 3 * page), out);
    if (!err) err = streams(src, out);
    if (munmap(buf, 6 * page)) return 8;
    return err;
}
