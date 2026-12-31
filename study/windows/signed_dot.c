// MIT License, see LICENSE
// Every signed-byte pair, repeated across a whole vector to exercise
// saturation boundaries. Include a misaligned input and a scalar tail.
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

typedef uint32_t U;
static signed char data[2 * 257 * 32 + 1];
static U words[257];

static U dots(const signed char* src, U* dest, U n) {
    for (U j = 0; j < n; ++j) {
        const signed char* a = src + j * 32;
        const signed char* b = a + 257 * 32;
        int sum = 0;
        for (size_t i = 0; i < 32; ++i) sum += a[i] * b[i];
        dest[j] = (U)sum;
    }
    return n;
}
static U (*volatile kernel)(const signed char*, U*, U) = dots;

int main(void) {
    static volatile U width = 257;
    static volatile U offset = 1;
    signed char* p = data + offset;
    for (int x = -128; x <= 127; ++x) {
        for (int i = 0; i < 257 * 32; ++i) {
            p[i] = (signed char)x;
            p[i + 257 * 32] = (signed char)((i / 32) % 256 - 128);
        }
        if (kernel(p, words, width) != 257) return 3;
        for (int j = 0; j < 257; ++j)
            if (words[j] != (U)(32 * x * (j % 256 - 128))) return 1;
        if (fwrite(words, sizeof words, 1, stdout) != 1) return 2;
    }
    return 0;
}
