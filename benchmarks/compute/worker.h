/* Native10 batch protocol. Each worker supplies its own table of kernels. */
#include <stdio.h>
#include <stdint.h>

typedef uint32_t U;
typedef unsigned char Byte;
typedef U (*Kernel)(const Byte *, U, U *);
static Byte input[16384];
static U output[8192];

static int run(Kernel volatile *table, U count) {
    FILE *f = fopen("input.bin", "rb");
    U op, n;
    if (!f || fread(&op, 4, 1, f) != 1 || fread(&n, 4, 1, f) != 1 ||
        fread(input, 1, sizeof input, f) != sizeof input || op >= count) return 1;
    fclose(f);
    for (;;) {
        U repeats = 0, total = 0;
        int c;
        while ((c = getchar()) >= '0' && c <= '9') repeats = repeats * 10 + c - '0';
        if (!repeats) return 0;
        for (U j = 0; j < repeats; ++j)
            total += table[op](input, n, output);
        if (repeats == 1) {
            if (!total || total > 8192) return 2;
            f = fopen("output.bin", "wb");
            if (!f || fwrite(output, 4, total, f) != total || fclose(f)) return 3;
        }
        printf("%u\n", total);
        fflush(stdout);
    }
}
