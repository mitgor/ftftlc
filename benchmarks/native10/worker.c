#include <stdio.h>
#include "codec.c"
#include "../suite/kernels.c"
#include "../extended/operations.c"
#include "fluid.c"

typedef U (*kernel)(U *, U, U *, U *);
/* Locate the same functions in stripped PE files for instruction tracing. */
static volatile struct {
    unsigned long long marker;
    kernel fn[11];
} dispatch = {0x51af2bc69973e8d4ULL, {decimal, histogram, fir, heapsort, gz_encode,
    gz_decode, composite, structural, varints, lookup, fluid}};
static U input[4096], out[8192], coefficients[16], scratch[1024], packed[4][2048];

int main(void) {
    U config[2];
    FILE *f = fopen("input.bin", "rb");
    if (!f || fread(config, 4, 2, f) != 2 || fread(input, 4, 4096, f) != 4096 ||
        fread(coefficients, 4, 16, f) != 16) return 1;
    fclose(f);
    U op = config[0], n = config[1];
    if (op > 10 || op == 5 || n > 16384) return 1;
    for (;;) {
        U repeats = 0, result = 0;
        int c;
        while ((c = getchar()) >= '0' && c <= '9') repeats = repeats*10 + c-'0';
        if (!repeats) return 0;
        if (op == 4) {
            for (U j = 0; j < repeats; ++j) {
                for (U i = 0; i < 4; ++i) {
                    U size = dispatch.fn[4](input + 1024 * i, 4096, packed[i], scratch);
                    if (size > 8192 || !dispatch.fn[5](packed[i], size, out + 1024 * i, scratch))
                        return 2;
                    result += size;
                }
            }
        } else {
            for (U j = 0; j < repeats; ++j)
                result += dispatch.fn[op](input, n, out, coefficients);
        }
        if (repeats == 1) {
            f = fopen("output.bin", "wb");
            if (!f || fwrite(out, sizeof out, 1, f) != 1) return 3;
            if (op == 4 && fwrite(packed, sizeof packed, 1, f) != 1) return 4;
            fclose(f);
        }
        printf("%u\n", result);
        fflush(stdout);
    }
}
