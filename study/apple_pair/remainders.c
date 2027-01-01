// MIT License, see LICENSE
// Exercise both signednesses, every remainder and an odd upper bound.
#include <stdint.h>
#include <stdio.h>
typedef uint32_t U;
enum { blocks = 257, gap = 32 * blocks + 13 };
static unsigned char input[gap + blocks * 32];
static U output[blocks + 1];

#define DOTS(name, T)                                                          \
    static U name(U n) {                                                       \
        if (n > blocks) return 0;                                              \
        for (U j = 0; j < n; ++j) {                                            \
            const T* a = (const T*)input + j * 32;                             \
            const T* b = a + gap;                                              \
            int s = 0;                                                         \
            for (size_t t = 0; t < 32; ++t) s += a[t] * b[t];                  \
            output[j] = (U)s;                                                  \
        }                                                                      \
        return n;                                                              \
    }

DOTS(signed_dots, signed char)
DOTS(unsigned_dots, unsigned char)
static U (*volatile kernels[])(U) = {signed_dots, unsigned_dots};

int main(void) {
    for (U k = 0; k < 2; ++k)
        for (U n = 0; n <= blocks + 1; ++n) {
            for (U i = 0; i < sizeof input; ++i)
                input[i] = (unsigned char)(i * 197 + i / 7 + n * 79);
            for (U i = 0; i <= blocks; ++i) output[i] = 0x7e889922;
            if (kernels[k](n) != (n <= blocks ? n : 0)) return 1;
            if (fwrite(output, 1, sizeof output, stdout) != sizeof output) return 2;
        }
    // Check low-word stores for signed -1, a large negative sum and
    // the largest unsigned sum, including all three residual slots.
    for (U i = 0; i < sizeof input; ++i) input[i] = 0;
    input[0] = 255;
    input[gap] = 1;
    for (U i = 32; i < 64; ++i) {
        input[i] = 128;
        input[gap + i] = 127;
        input[i + 32] = input[gap + i + 32] = 255;
    }
    output[3] = 0x7e889922;
    if (kernels[0](3) != 3 || output[0] != (U)-1 || output[1] != (U)(-128 * 127 * 32) ||
        output[2] != 32 || output[3] != 0x7e889922) return 3;
    if (kernels[1](3) != 3 || output[0] != 255 || output[1] != 128 * 127 * 32 ||
        output[2] != 255 * 255 * 32 || output[3] != 0x7e889922) return 4;
    // A direct pair must stop before the third word. Check distinct
    // high and low halves with both signed and unsigned products.
    output[2] = 0x7e889922;
    if (kernels[0](2) != 2 || output[0] != (U)-1 || output[1] != (U)(-128 * 127 * 32) ||
        output[2] != 0x7e889922) return 7;
    if (kernels[1](2) != 2 || output[0] != 255 || output[1] != 128 * 127 * 32 ||
        output[2] != 0x7e889922) return 8;
    // A one-block call must write exactly one word, even at the
    // signed minimum or unsigned maximum product for every byte.
    output[1] = 0x7e889922;
    for (U i = 0; i < 32; ++i) {
        input[i] = 128;
        input[gap + i] = 127;
    }
    if (kernels[0](1) != 1 || output[0] != (U)(-128 * 127 * 32) || output[1] != 0x7e889922) return 5;
    for (U i = 0; i < 32; ++i) input[i] = input[gap + i] = 255;
    if (kernels[1](1) != 1 || output[0] != 255 * 255 * 32 || output[1] != 0x7e889922) return 6;
    return 0;
}
