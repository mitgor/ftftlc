// Forward dependence test. Output starts 16 pixels into the background.
#include <stdio.h>
#include <string.h>
#include "../../benchmarks/extended/operations.c"

static U (*volatile blend)(U *, U, U *, U *) = composite;
static U original[4096], pixels[4096 + 16];

int main(void) {
    U header[2];
    FILE *f = fopen("input.bin", "rb");
    if (!f || fread(header, sizeof header, 1, f) != 1 || header[0] != 6 || header[1] != 2048 ||
        fread(original, sizeof original, 1, f) != 1) return 1;
    fclose(f);
    for (;;) {
        int c;
        U repeats = 0, total = 0;
        while ((c = getchar()) >= '0' && c <= '9') repeats = repeats * 10 + c - '0';
        if (!repeats) return 0;
        // Restore once per batch. The first 16 background pixels remain intact.
        // Each later background pixel was produced 16 iterations ago.
        memcpy(pixels, original, sizeof original);
        U *out = pixels + header[1] + 16;
        for (U j = 0; j < repeats; ++j) total += blend(pixels, header[1], out, NULL);
        if (repeats == 1) {
            f = fopen("output.bin", "wb");
            if (!f || fwrite(out, sizeof(U), header[1], f) != header[1]) return 2;
            fclose(f);
        }
        printf("%u\n", total);
        fflush(stdout);
    }
}
