/* Compile twice, compare the emitted member streams byte for byte. */
#include <stdio.h>
#include <string.h>
#include "codec.c"

static unsigned (*volatile checksum)(unsigned *, unsigned, unsigned *) = gz_crc;
static unsigned data[1280], ref[1280], packed[2048], scratch[1024], decoded[1024];

static unsigned step(unsigned x) {
    for (unsigned j = 0; j < 8; ++j)
        x = (x & 1) ? (x >> 1) ^ 0xedb88320u : x >> 1;
    return x;
}

static int check_crc(unsigned n, unsigned offset) {
    memcpy(data, ref, sizeof data);
    for (unsigned i = 0; i < 256; ++i) ref[offset + i] = step(i);
    unsigned crc = ~0u;
    for (unsigned i = 0; i < n; ++i) crc = step(crc ^ ((unsigned char *)ref)[i]);
    return checksum(data, n, data + offset) != ~crc || memcmp(ref, data, sizeof data);
}

int main(void) {
    unsigned seed = 997;
    for (unsigned n = 0; n <= 4096; ++n) {
        for (unsigned i = 0; i < 1280; ++i) {
            seed = seed * 1664525u + 1013904223u;
            ref[i] = seed ^ (seed >> 11);
        }
        if (check_crc(n, 1024) || check_crc(n, 17) || check_crc(n, 0)) return 1;
        if (n > 512 && n % 127 && n < 4092) continue;
        memcpy(data, ref + 256, 4096);
        for (unsigned k = 0; k < 2; ++k) {
            if (k) memset(data, n & 255, sizeof data);
            memset(packed, 0, sizeof packed);
            unsigned size = gz_encode(data, n, packed, scratch);
            if (!size || size > sizeof packed || !gz_decode(packed, size, decoded, scratch)) return 2;
            if (memcmp(decoded, data, n) || fwrite(packed, 1, size, stdout) != size) return 3;
        }
    }
    return 0;
}
