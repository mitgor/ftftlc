/* Extra differential tests. These are separate from the timed driver. */
#include "codec.c"
#include "../xtensa/probe.c"
#include "../x86/loops.c"
#include <stdio.h>
#include <string.h>

typedef U (*operation)(U*, U, U*, U*);
static operation volatile enc = gz_encode, dec = gz_decode;
static U (*volatile write_symbol)(U*, U, U) = gz_symbol;
static U (*volatile first)(U*, U, U, U) = span, (*volatile second)(U*, U, U, U) = counted;
static U (*volatile bits)(U) = width, (*volatile count_bits)(U, U*) = count_width;
static U input[1024], packed[2048], output[1024], scratch[1024];

int main(void) {
    unsigned char *p = (unsigned char*)input, *q = (unsigned char*)output;
    for (U d = 1; d <= 64; ++d) {
        for (U i = 0; i < 320; ++i)
            p[i] = (i % d) * 157 + 41;
        for (U n = 1; n <= 320; ++n) {
            U end = (n + 3) & ~3u;
            memset(output, 0xee, end + 4);
            U z = enc(input, n, packed, scratch);
            if (!z || !dec(packed, z, output, scratch) || memcmp(p, q, n)) return 1;
            for (U i = n; i < end; ++i)
                if (q[i]) return 2;
            if (output[end / 4] != 0xeeeeeeee) return 3;
        }
    }
    for (U s = 0; s < 288; ++s) {
        for (U pos = 0; pos < 32; ++pos) {
            U row[] = {0x55555555, 0xaaaaaaaa, 0x12345678, 0};
            row[3] = write_symbol(row, pos, s);
            if (fwrite(row, 4, 4, stdout) != 4) return 4;
        }
    }
    for (U j = 0; j <= 100; ++j) {
        memset(input, 0, sizeof(input));
        p[128 + j] = 1;
        for (U n = 0; n <= 101; ++n) {
            U a = first(input, 0, 128, n);
            U b = second(input, 0, 128, n);
            U row[] = {a, b, input[200]};
            if (fwrite(row, 4, 3, stdout) != 3) return 5;
        }
    }
    U state = 0;
    for (U j = 0; j < 65536; ++j) {
        U x = j < 96 ? (1u << (j / 3)) + j % 3 - 1 : state;
        U count = 0;
        U a = bits(x), b = count_bits(x, &count);
        U row[] = {a, b, count};
        if (fwrite(row, 4, 3, stdout) != 3) return 6;
        state = state * 1664525u + 1013904223u;
    }
    return 0;
}
