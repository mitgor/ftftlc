#include <stdio.h>
#include <stdlib.h>
#include "LzmaEnc.h"
#include "LzmaDec.h"

enum { DICT = 1 << 20, SIZE = DICT + (1 << 16), CAP = 2 * SIZE };
static Byte src[CAP], dst[CAP];
static void *allocate(ISzAllocPtr a, size_t n) { (void)a; return malloc(n); }
static void release(ISzAllocPtr a, void *p) { (void)a; free(p); }
static const ISzAlloc alloc = { allocate, release };

static unsigned encode(void) {
    CLzmaEncProps props;
    LzmaEncProps_Init(&props);
    props.level = 5;
    props.dictSize = DICT;
    props.numThreads = 1;
    SizeT n = CAP - 5, header = 5;
    if (LzmaEncode(dst + 5, &n, src, SIZE, &props, dst, &header, 0, NULL,
                   &alloc, &alloc) != SZ_OK || header != 5) exit(3);
    return (unsigned)n + 5;
}
static unsigned decode(SizeT size) {
    SizeT n = SIZE, used = size - 5;
    ELzmaStatus status;
    if (LzmaDecode(dst, &n, src + 5, &used, src, 5, LZMA_FINISH_END, &status,
                   &alloc) != SZ_OK || used != size - 5 || n != SIZE ||
        status != LZMA_STATUS_MAYBE_FINISHED_WITHOUT_MARK) exit(4);
    return (unsigned)n;
}
int main(void) {
    FILE *f = fopen("input.bin", "rb");
    if (!f) return 1;
    int op = fgetc(f);
    SizeT size = fread(src, 1, CAP, f);
    if (ferror(f) || !feof(f) || fclose(f) || (op == 0 ? size != SIZE : op != 1 || size <= 5)) return 2;
    for (;;) {
        unsigned repeats = 0, total = 0;
        int c;
        while ((c = getchar()) >= '0' && c <= '9') repeats = repeats * 10 + c - '0';
        if (!repeats) return 0;
        for (unsigned j = 0; j < repeats; ++j)
            total += op ? decode(size) : encode();
        if (repeats == 1) {
            f = fopen("output.bin", "wb");
            if (!f || fwrite(dst, 1, total, f) != total || fclose(f)) return 5;
        }
        printf("%u\n", total);
        fflush(stdout);
    }
}
