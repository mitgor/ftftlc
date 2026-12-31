/* Compile with different guards to exercise the optimizer on unrelated C. */
#include <stdio.h>
#ifndef POLY
#define POLY 0xedb88320u
#endif
#ifndef QUAL
#define QUAL
#endif
#ifndef WIDTH
#define WIDTH 9
#endif
#ifndef EXTRA
#define EXTRA 0
#endif
#define KEEP __attribute__((noinline))

KEEP unsigned checksum(unsigned *src, unsigned len, QUAL unsigned *t) {
    for (unsigned i = 0; i < 256; ++i) {
        unsigned x = i;
        for (unsigned j = 0; j < 8; ++j)
            x = (x >> 1) ^ ((0u - (x & 1)) & POLY);
        t[i] = x;
    }
#ifdef CHANGE
    t[121] ^= 1;
#endif
    unsigned result = ~0u;
    for (unsigned i = 0; i < len; ++i) {
        unsigned byte = (src[i >> 2] >> ((i & 3) * 8)) & 255;
        result = t[(result ^ byte) & 255] ^ (result >> 8);
    }
    return ~result;
}

KEEP unsigned read_field(QUAL unsigned *a, unsigned pos) {
    unsigned lane = pos & 31, at = pos >> 5, v = a[at] >> lane;
    if (lane + WIDTH > 32)
        v |= a[at + 1 + EXTRA] << (32 - lane);
    return v & ((1u << WIDTH) - 1);
}

#ifndef BIAS
#define BIAS 28
#endif
KEEP unsigned classify(unsigned *a, unsigned n, unsigned p) {
    unsigned sum = 0;
    for (unsigned i = 0; i < n; ++i) {
        unsigned key = a[i] & 511u;
        unsigned v = 0;
        if (key < 87) {
            v = (key >> 2) + BIAS;
            p += 6;
        }
        if ((key >= 87) & (key < 259)) {
            v = (key >> 1) - 9;
            p += 5;
        }
        if ((key >= 259) & (key < 421)) {
            v = (key >> 1) + 34;
            p += 7;
        }
        if (key >= 421) {
            v = key - 312;
            p += 10;
        }
        sum += v ^ p;
    }
    return sum;
}
static unsigned buf[1024], tab[256];
int main(void) {
    for (unsigned j = 0; j < 1024; ++j)
        buf[j] = (j * 2654435761u);
    for (unsigned i = 0; i < 1024; ++i) {
        unsigned r[] = {checksum(buf, i, tab), read_field(buf, i), classify(buf, i, ~i)};
        if (fwrite(r, 4, 3, stdout) != 3)
            return 1;
    }
    return 0;
}
