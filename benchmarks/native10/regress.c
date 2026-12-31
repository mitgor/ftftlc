/* Differential and guard tests, independent of the timing harness. */
#include <stdio.h>
#include <string.h>
#include "../extended/operations.c"

typedef U (*fn)(U *, U, U *, U *);
static fn volatile kernels[] = {composite, structural, varints};
static U seed = 42;
static U next(void) {
    seed = seed * 1664525u + 1013904223u;
    return seed;
}

/* Same load, but another consumer needs more than a byte. */
static U wider(U *p, U i) {
    U v = p[i/4] >> (8*(i%4));
    return (v & 127) + (v & 0x7f00);
}
static U (*volatile wide)(U *, U) = wider;

static U blend(U src, U dst) {
    U a = src / 16777216, result = 255;
    for (int k = 16; k >= 0; k -= 8) {
        U x = (src >> k) % 256, y = (dst >> k) % 256;
        result = result * 256 + (x*a + y*(255-a) + 127)/255;
    }
    return result;
}

int main(void) {
    U p[512], expected[512], out[512];
    const int offsets[] = {-4,-1,0,1,3,7,31,66,100,219};
    for (U n = 0; n <= 97; ++n) {
        for (U z = 0; z < sizeof offsets / sizeof offsets[0]; ++z) {
            for (U i = 0; i < 512; ++i) p[i] = next();
            for (U i = 0; i < n; i += 4)
                p[8+i] = (p[8+i] & 0xffffff) | ((i & 4) ? 0xff000000 : 0);
            memcpy(expected, p, sizeof p);
            int start = 8 + offsets[z];
            for (U i = 0; i < n; ++i)
                expected[start+i] = blend(expected[8+i], expected[8+n+i]);
            if (kernels[0](p+8,n,p+start,0) != n || memcmp(p,expected,sizeof p)) return 1;
        }
    }

    unsigned char *bytes = (unsigned char *)p;
    const char chars[] = "[],:{}x\"\\\\\", \\";
    for (U n = 0; n < 512; ++n) {
        U length = 0;
        int in = 0, escaped = 0;
        for (U j = 0; j < n; ++j) {
            U c = bytes[j] = n == 256 ? j : chars[(next() >> 8) % (sizeof chars - 1)];
            if (escaped) escaped = 0;
            else if (c == '"') in = !in;
            else if (in && c == '\\') escaped = 1;
            else if (!in && (c == 91 || c == 93 || c == 44 || c == 58 || c == 123 || c == 125))
                expected[length++] = j;
        }
        if (kernels[1](p,n,out,0) != length || memcmp(out,expected,4*length)) return 2;
    }
    for (U n = 0; n <= 400; ++n) {
        U length = 0;
        for (U j = 0; j < n; ++j) {
            U shift = next() % 32;
            U v = expected[j] = next() >> shift;
            while (v >= 128) {
                bytes[length++] = 128 + v%128;
                v /= 128;
            }
            bytes[length++] = v;
        }
        if (kernels[2](p,length,out,0) != n || memcmp(out,expected,n*4)) return 3;
        for (U i = 0; i+1 < length; ++i) {
            U check = bytes[i] & 127;
            if (i%4 != 3) check += (bytes[i+1] & 127)*256;
            if (wide(p,i) != check) return 4;
        }
    }
    puts("PASS: 980 blends, 512 scans, 401 streams and wide-use guards");
    return 0;
}
