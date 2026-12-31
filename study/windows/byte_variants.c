// MIT License, see LICENSE
// Differential checks for byte windows and polynomial byte reductions.
// Emit the entire arena so a stray write to a guard is also observable.
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef uint32_t U;
typedef unsigned char Byte;
typedef uint64_t (*Hash)(const Byte*, U, U, uint64_t);
typedef U (*Window)(const Byte*, U*, U);
static U words[512];

#define HASH(fn, factor)                                                                                               \
    static uint64_t fn(const Byte* src, U start, U end, uint64_t seed) {                                               \
        for (U j = start; j < end; ++j) {                                                                              \
            U x = src[j];                                                                                              \
            if (x - 96 <= 28) x -= 17;                                                                                 \
            seed = seed * (factor) + x;                                                                                \
        }                                                                                                              \
        return seed;                                                                                                   \
    }

HASH(base2, 2)
HASH(base37, 37)
HASH(base255, 255)
HASH(base256, 256)
static Hash volatile hashes[] = {base2, base37, base255, base256};

// Include tails on both sides of vector boundaries and high signed weights.
#define WINDOW(fn, length)                                                                                             \
    static U fn(const Byte* src, U* out, U k) {                                                                        \
        const Byte* row = src + 128;                                                                                   \
        for (size_t j = 3; j < 3 + (length); ++j) {                                                                    \
            int a = (src[j - 2] - row[j + 1]) * 64;                                                                    \
            int b = (row[j] + src[j + 1]) - 8 * src[j - 1];                                                            \
            out[k++] = (U)a;                                                                                           \
            out[k++] = (U)b;                                                                                           \
        }                                                                                                              \
        return k;                                                                                                      \
    }

WINDOW(w16, 16)
WINDOW(w17, 17)
WINDOW(w18, 18)
WINDOW(w32, 32)
WINDOW(w33, 33)
WINDOW(w34, 34)
WINDOW(w65, 65)
static Window volatile windows[] = {w16, w17, w18, w32, w33, w34, w65};

// A second block width with an unaligned base. Overlapping outputs
// must see writes from earlier iterations, including across batch boundaries.
static U dots64(const Byte* src, U* out, U n) {
    for (U j = 0; j < n; ++j) {
        const signed char* a = (const signed char*)src + 64 * j;
        const signed char* b = a + 960;
        int sum = 0;
        for (size_t i = 0; i < 64; ++i) sum += a[i] * b[i];
        out[j] = (U)sum;
    }
    return n;
}
static Window volatile dot = dots64;

int main(void) {
    Byte* p = (Byte*)words;
    for (U j = 0; j < sizeof words; ++j) p[j] = (Byte)(j * 173 + 11);
    for (U h = 0; h < 4; ++h)
        for (U n = 0; n <= 256; ++n)
            for (U start = 0; start < 7; ++start) {
                uint64_t sum = hashes[h](p, start, start + n, UINT64_MAX - n);
                if (fwrite(&sum, sizeof sum, 1, stdout) != 1) return 1;
            }
    for (U w = 0; w < sizeof windows / sizeof windows[0]; ++w)
        for (U offset = 0; offset < 4; ++offset)
            for (U where = 0; where < 4; ++where) {
                const U dest[] = {1, 21, 33, 85};
                for (U j = 0; j < sizeof words; ++j) p[j] = offset == 0 ? (j < 128 ? 255 : 0) : (Byte)(j * 53 + j / 5);
                U used = windows[w](p + offset, words + dest[where], 1);
                if (fwrite(&used, 4, 1, stdout) != 1 || fwrite(words, 1, sizeof words, stdout) != sizeof words)
                    return 2;
            }
    for (U n = 0; n <= 15; ++n)
        for (U where = 0; where < 4; ++where) {
            const U dest[] = {17, 257, 490, 489};
            for (U j = 0; j < sizeof words; ++j) p[j] = where == 3 ? 128 : (Byte)(j * 71 + j / 3);
            if (dot(p + 1, words + dest[where], n) != n || fwrite(words, 1, sizeof words, stdout) != sizeof words)
                return 3;
        }
    return 0;
}
