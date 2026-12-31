/* Separate correctness executable. Keep the benchmark translation unit small. */
#include "codec.c"
#include <stdio.h>
#include <string.h>

typedef unsigned (*operation)(unsigned *, unsigned, unsigned *, unsigned *);
static operation volatile enc = gz_encode, dec = gz_decode;
static unsigned (*volatile crc)(unsigned *, unsigned, unsigned *) = gz_crc;
static unsigned input[1025], packed[2049], restored[1025], scratch[1025], alias[1025];

int main(void) {
    unsigned state = 960;
    const unsigned guard = 0xba5eba11;
    input[1024] = packed[2048] = restored[1024] = scratch[1024] = alias[1024] = guard;
    if (enc(input, 4097, packed, scratch))
        return 1;
    for (unsigned n = 0; n <= 4096; n++) {
        unsigned char *p = (unsigned char *)input;
        unsigned distance = 1 + (n / 3) % 16;
        for (unsigned j = 0; j < n; j++) {
            state = state * 1664525u + 1013904223u;
            p[j] = j < distance || n % 3 == 0 || (n % 3 == 1 && j % 37 == 0) ? state >> 24 : p[j - distance];
        }
        memset(packed, 0xcc, 8192);
        memset(restored, 0xcc, 4096);
        unsigned size = enc(input, n, packed, scratch);
        if (size < 20 || size > 8192 || !dec(packed, size, restored, scratch))
            return 2;
        if (memcmp(input, restored, n))
            return 3;
        for (unsigned k = (n + 3) / 4; k < 1024; k++)
            if (restored[k] != 0xcccccccc)
                return 4;
        for (unsigned k = (size + 3) / 4; k < 2048; k++)
            if (packed[k] != 0xcccccccc)
                return 5;
        unsigned sum = crc(input, n, scratch);
        memcpy(alias, input, 4096);
        unsigned overlap = crc(alias, n, alias);
        if (memcmp(scratch, alias, 1024))
            return 6;
        unsigned record[] = {size, sum, overlap};
        if (fwrite(record, 4, 3, stdout) != 3 || fwrite(input, 1, n, stdout) != n ||
            fwrite(packed, 1, size, stdout) != size)
            return 7;
        unsigned bit = (size - 8) * 8;
        packed[bit / 32] ^= 1u << (bit % 32);
        if (dec(packed, size, restored, scratch))
            return 8;
        if (input[1024] != guard || packed[2048] != guard || restored[1024] != guard ||
            scratch[1024] != guard || alias[1024] != guard)
            return 9;
    }
    return 0;
}
