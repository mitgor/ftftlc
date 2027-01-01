// MIT License, see LICENSE
// Differential checks for mixed alphabets, nonuniform masks and overlapping
// buffers. Compare the whole arena, including bytes outside the output.
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

typedef unsigned char Byte;
typedef uint32_t U;
static U arena[1024];

static U expand(const Byte* src, U n, Byte* out) {
    static const U mask[8] = {
        0x2100ff00, 0xaaaaaaaa, 0x11223344, 0x48484848, 0xffff8080, 0x12491249, 0x55555555, 0x0406080a
    };
    static const Byte digits[16] = {128, 12, 0, 239, 251, 17, 7, 42, 200, 36, 44, 19, 129, 233, 178, 197};
    U j = 0;
    for (U i = 0; i < n; ++i) {
        U x = src[i];
        if (mask[x >> 5] & (1u << (x & 31))) {
            out[j++] = 193;
            out[j++] = digits[x >> 4];
            out[j++] = digits[x & 15];
        } else out[j++] = (Byte)x;
    }
    return j;
}

static U differences(const Byte* src, U start, U* out) {
    for (size_t j = 1; j <= 53; ++j) {
        int a = src[j + 1] - src[j - 1], b = src[j + 4] - src[j + 2];
        int c = src[j + 7] - src[j + 5], d = src[j + 10] - src[j + 8];
        int e = src[j + 13] - src[j + 11], f = src[j + 16] - src[j + 14];
        out[start++] = (U)(2 * a + b + c + d + e + f);
        out[start++] = (U)(a - b + 2 * c - 2 * d + e - f);
    }
    return start;
}

static U (*volatile encode)(const Byte*, U, Byte*) = expand;
static U (*volatile gradient)(const Byte*, U, U*) = differences;

static void fill(U n) {
    for (U i = 0; i < sizeof arena; ++i) ((Byte*)arena)[i] = (Byte)(i * 193 + n * 79 + i / 3);
}
static int dump(U n) {
    return fwrite(&n, 1, sizeof n, stdout) == sizeof n && fwrite(arena, 1, sizeof arena, stdout) == sizeof arena;
}

int main(void) {
    Byte* p = (Byte*)arena;
    for (U n = 0; n <= 513; ++n) {
        for (U d = 0; d < 3; ++d) {
            fill(n);
            Byte* src = p + 256 + n % 32;
            if (!dump(encode(src, n, d == 0 ? p + 2048 : d == 1 ? src : src - 7))) return 1;
        }
    }
    for (U n = 0; n < 256; ++n) {
        fill(n);
        if (!dump(gradient(p + 512 + n % 32, n % 5, arena + n))) return 2;
    }
    return 0;
}
