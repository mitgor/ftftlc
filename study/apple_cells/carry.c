// MIT License, see LICENSE
// A single unsigned comparison feeds both an increment and other choices.
#include <stdint.h>
#include <stdio.h>

#define CHECK(T, name)                                                          \
    __attribute__((noinline)) T name(T x, T y, T a, T b) {                     \
        T sum = a + b;                                                         \
        T diff = x - y;                                                        \
        T k = x < y ? sum : sum + 1;                                           \
        T r = x < y ? y : diff;                                                \
        T m = x < y ? x : b;                                                   \
        return (r * 31 + m) ^ k;                                               \
    }

CHECK(uint32_t, word)
CHECK(uint64_t, wide)

int main(void) {
    const uint64_t edge[] = {0, 1, 2, 0x7fffffff, 0x80000000u, 0xffffffffu,
                             0x100000000ull, 1ull << 63, UINT64_MAX};
    const int n = sizeof edge / sizeof edge[0];
    for (int i = 0; i < n; ++i)
        for (int j = 0; j < n; ++j)
            for (int k = 0; k < n; ++k)
                for (int l = 0; l < n; ++l) {
                    uint64_t out[] = {word(edge[i], edge[j], edge[k], edge[l]),
                                      wide(edge[i], edge[j], edge[k], edge[l])};
                    if (fwrite(out, sizeof out, 1, stdout) != 1) return 1;
                }
    return 0;
}
