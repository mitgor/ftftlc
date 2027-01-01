// MIT License, see LICENSE
// Exact vectors must still reconstruct the last input when it escapes
// the loop. Compare all bytes including the untouched buffer suffix.
#include <stdint.h>
#include <stdio.h>

typedef unsigned char Byte;
typedef uint32_t U;

static U expand(const Byte *src, U n, Byte *dst) {
    static const U mask[8] = {
        0x2100ff00, 0xaaaaaaaa, 0x11223344, 0x48484848, 0xffff8080, 0x12491249, 0x55555555, 0x0406080a
    };
    static const Byte digits[16] = {128, 12, 0, 239, 251, 17, 7, 42, 200, 36, 44, 19, 129, 233, 178, 197};
    U j = 0, x = 0;
    for (U i = 0; i < n; ++i) {
        x = src[i];
        if (mask[x >> 5] & (1u << (x & 31))) {
            dst[j++] = 193;
            dst[j++] = digits[x >> 4];
            dst[j++] = digits[x & 15];
        } else dst[j++] = (Byte)x;
    }
    return j | (x << 16);
}

static U (*volatile run)(const Byte *, U, Byte *) = expand;
static Byte src[384], dst[1024];

int main(void) {
    for (U n = 0; n <= 320; ++n) {
        for (U j = 0; j < sizeof src; ++j) src[j] = (Byte)(n * 67 + j * 43);
        for (U j = 0; j < sizeof dst; ++j) dst[j] = (Byte)(0xa5 ^ j);
        U result = run(src + (n & 63), n, dst + (63 - (n & 63)));
        if (fwrite(&result, sizeof result, 1, stdout) != 1 || fwrite(dst, 1, sizeof dst, stdout) != sizeof dst)
            return 1;
    }
    return 0;
}
