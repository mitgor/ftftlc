// MIT License, see LICENSE
// Differential test for literal or three-byte expansion. Each record
// contains the returned count and the entire buffer, including canaries.
#include <stdint.h>
#include <stdio.h>

typedef unsigned char Byte;
typedef uint32_t U;

static U expand(const Byte *src, U n, Byte *dst) {
    static const U mask[8] = {
#ifdef COMPLEX
        // Nine distinct, nonempty high-nibble rows need the fallback.
        0x00020001, 0x00080004, 0x00200010, 0x00800040, 0x00000100, 0, 0, 0
#else
        // Eight distinct nonempty rows, with repeats and empty rows.
        0x00020001, 0x00080004, 0x00200010, 0x00800040, 0x00010002, 0, 0x00800080, 0
#endif
    };
    static const Byte digits[16] = {128, 12, 0, 239, 251, 17, 7, 42, 200, 36, 44, 19, 129, 233, 178, 197};
    U j = 0;
    for (U i = 0; i < n; ++i) {
        U x = src[i];
        if (mask[x >> 5] & (1u << (x & 31))) {
            dst[j++] = 193;
            dst[j++] = digits[x >> 4];
            dst[j++] = digits[x & 15];
        } else dst[j++] = (Byte)x;
    }
    return j;
}

static U (*volatile encode)(const Byte *, U, Byte *) = expand;
static Byte buf[2048];

static int record(U n, U pattern, U mode) {
    for (U i = 0; i < sizeof buf; ++i) buf[i] = (Byte)(i * 193 + n * 79 + i / 3);
    Byte *src = buf + 128 + (n & 31);
    Byte *out = mode == 0 ? buf + 800 + (pattern & 15) : mode == 1 ? src : mode == 2 ? src - 7 : src + n;
    // The mask for the first eight lanes runs through all 256 controls.
    // The next eight use its complement. 0 expands, 255 is a literal.
    for (U i = 0; i < n; ++i) {
        if (pattern < 256)
            src[i] = (((pattern >> (i & 7)) ^ (i >> 3)) & 1) ? 0 : 255;
        else if (pattern == 256) src[i] = (Byte)i;
        else if (pattern == 257) src[i] = 255;
        else if (pattern == 258) src[i] = 0;
    }
    U len = encode(src, n, out);
    return fwrite(&len, sizeof len, 1, stdout) == 1 && fwrite(buf, 1, sizeof buf, stdout) == sizeof buf;
}

int main(void) {
    for (U pattern = 0; pattern < 256; ++pattern)
        if (!record(40 + pattern % 32, pattern, 0)) return 1;
    for (U n = 0; n <= 319; ++n)
        for (U p = 256; p < 260; ++p)
            for (U mode = 0; mode < 4; ++mode)
                if (!record(n, p, mode)) return 1;
    return 0;
}
