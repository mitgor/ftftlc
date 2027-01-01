// MIT License, see LICENSE
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

// The byte and halfword views can alias. Include overlapping spans where
// moving a load across a store would change the next iteration.
__attribute__((noinline))
static void split(const uint8_t *in, int16_t *a, int16_t *b, size_t n) {
    for (size_t j = 0; j < n; ++j) {
        a[j] = (2 * in[2 * j] - 255) * 64;
        b[j] = (2 * in[2 * j + 1] - 255) * 64;
    }
}

__attribute__((noinline))
static void magnitude(const int16_t *a, const int16_t *b, int32_t *out, size_t n) {
    for (size_t j = 0; j < n; ++j)
        out[j] = (int32_t)(sqrtf((float)(a[j] * a[j] + b[j] * b[j])) * 256.0f + 0.5f);
}

enum { N = 65536 };
static uint8_t input[2 * N + 1];
static int16_t a[N + 2], b[N + 2];
static int32_t out[N + 2];
static int16_t arena[256], reference[256];

static int check(size_t n) {
    a[n + 1] = b[n + 1] = out[n + 1] = 123;
    split(input + 1, a + 1, b + 1, n);
    magnitude(a + 1, b + 1, out + 1, n);
    for (size_t j = 0; j < n; ++j) {
        int x = (int)(j & 255) * 128 - 16320, y = (int)(j >> 8) * 128 - 16320;
        volatile float energy = (float)(x * x + y * y);
        volatile float scaled = sqrtf(energy) * 256.0f;
        if (a[j + 1] != x || b[j + 1] != y || out[j + 1] != (int32_t)(scaled + 0.5f)) return 1;
    }
    return a[0] || b[0] || out[0] || a[n + 1] != 123 || b[n + 1] != 123 || out[n + 1] != 123;
}

static int overlap(int x, int y, int z, size_t n) {
    for (int j = 0; j < 256; ++j) arena[j] = reference[j] = (int16_t)(j * 631);
    volatile uint8_t *src = (uint8_t *)(reference + x);
    for (size_t i = 0; i < n; ++i) {
        reference[y + i] = 128 * src[2 * i] - 16320;
        reference[z + i] = 128 * src[2 * i + 1] - 16320;
    }
    split((uint8_t *)(arena + x), arena + y, arena + z, n);
    return memcmp(arena, reference, sizeof arena) != 0;
}

int main(void) {
    for (size_t j = 0; j < N; ++j) {
        input[2 * j + 1] = (uint8_t)j;
        input[2 * j + 2] = (uint8_t)(j >> 8);
    }
    if (check(N)) return 1;
    for (size_t n = 0; n <= 65; ++n) {
        if (check(n)) return 2;
        if (overlap(1, 2, 96, n) || overlap(1, 96, 2, n) || overlap(1, 96, 97, n)
            || overlap(1, 97, 96, n) || overlap(1, 1, 1, n)) return 3;
    }
    puts("PASS all 65536 byte pairs, tails and overlap");
}
