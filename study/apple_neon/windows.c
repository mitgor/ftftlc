// MIT License, see LICENSE
// Differential checks for two signed outputs, unaligned rows and aliases.
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

typedef uint32_t U;
typedef unsigned char Byte;
typedef U (*Filter)(const Byte*, U*, U);
static U arena[1024];

#define FILTER(name, n, scale)                                                                                         \
    static U name(const Byte* src, U* dest, U k) {                                                                     \
        const Byte* row = src + 128;                                                                                   \
        for (size_t j = 2; j < 2 + (n); ++j) {                                                                         \
            int a = src[j + 2] - row[j - 1];                                                                           \
            int b = row[j + 1] - src[j - 2];                                                                           \
            dest[k++] = (U)((scale) * a + b);                                                                          \
            dest[k++] = (U)(4 * b - a);                                                                                \
        }                                                                                                              \
        return k;                                                                                                      \
    }

FILTER(w15, 15, 2)
FILTER(w16, 16, 2)
FILTER(w17, 17, 2)
FILTER(w31, 31, 2)
FILTER(w32, 32, 2)
FILTER(w33, 33, 2)
FILTER(w48, 48, 2)
FILTER(w63, 63, 2)
FILTER(w64, 64, 2)
FILTER(w65, 65, 2)
FILTER(large, 61, 128)
static Filter volatile filters[] = {w15, w16, w17, w31, w32, w33, w48, w63, w64, w65, large};

int main(void) {
    Byte* p = (Byte*)arena;
    for (U f = 0; f < sizeof filters / sizeof filters[0]; ++f)
        for (U offset = 0; offset < 4; ++offset)
            for (U d = 0; d < 4; ++d) {
                const U dest[] = {1, 25, 34, 96};
                for (U j = 0; j < sizeof arena; ++j)
                    p[j] = offset == 0 ? (j < 128 ? 255 : 0) : (Byte)(j * 179 + j / 5 + f);
                U used = filters[f](p + offset, arena + dest[d], 1);
                if (fwrite(&used, 4, 1, stdout) != 1 || fwrite(arena, 1, sizeof arena, stdout) != sizeof arena)
                    return 1;
            }
    return 0;
}
