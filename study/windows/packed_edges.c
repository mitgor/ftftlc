// MIT License, see LICENSE
// Differential checks for full-byte alphabets, symmetric rows and alias guards.
#include <stdint.h>
#include <stdio.h>

typedef unsigned char Byte;
typedef uint32_t U;
static U arena[1024];

static U expand(const Byte* src, U n, Byte* out) {
    static const U mask[8] = {0xffffffffU, 0, 0, 1, 0, 1, 0, 0xffffffffU};
    static const Byte digits[16] = {255, 128, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 255};
    U j = 0;
    for (U i = 0; i < n; ++i) {
        U x = src[i];
        if (mask[x >> 5] & (1u << (x & 31))) {
            out[j++] = 255;
            out[j++] = digits[x >> 4];
            out[j++] = digits[x & 15];
        } else out[j++] = (Byte)x;
    }
    return j;
}

static U gradients(const Byte* mid, U stride, U* out) {
    const Byte *a = mid - stride, *b = mid + stride;
    U k = 0;
    for (size_t j = 1; j <= 49; ++j) {
        int p = a[j + 1] - b[j - 1], q = b[j + 1] - a[j - 1];
        out[k++] = (U)(2 * p + 4 * q + 2 * (mid[j + 1] - mid[j - 1]));
        out[k++] = (U)(q - p + 4 * (b[j] - a[j]));
    }
    return k;
}

static U (*volatile encode)(const Byte*, U, Byte*) = expand;
static U (*volatile filter)(const Byte*, U, U*) = gradients;

int main(void) {
    Byte* p = (Byte*)arena;
    for (U n = 0; n <= 130; ++n) {
        for (U i = 0; i < sizeof arena; ++i) p[i] = (Byte)(n & 1 ? 255 : i * 31 + n);
        U bytes = encode(p + n % 4, n, p + 1024);
        if (bytes > 3 * n || fwrite(p + 1024, 1, bytes, stdout) != bytes) return 1;
    }
    for (U stride = 0; stride <= 128; stride += 32)
        for (U d = 0; d < 256; ++d) {
            for (U i = 0; i < sizeof arena; ++i) p[i] = (Byte)(i * 193 + d * 59 + i / 5);
            if (filter(p + 512 + d % 4, stride, arena + d) != 98) return 2;
            if (fwrite(arena, 1, sizeof arena, stdout) != sizeof arena) return 3;
        }
    return 0;
}
