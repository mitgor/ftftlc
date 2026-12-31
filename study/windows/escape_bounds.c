// MIT License, see LICENSE
// Both the input and the actual output end at inaccessible pages.
// Exercise exact capacities for short inputs, tails and every byte value.
#include <stddef.h>
#include <stdint.h>
#include <sys/mman.h>

typedef uint32_t U;
typedef unsigned char Byte;

static U encode(const Byte* src, U n, Byte* dst) {
    static const U mask[8] = {0xffffffffU, 0, 0xffffffffU, 0, 0xffffffffU, 0, 0xffffffffU, 0};
    static const Byte digits[] = "0123456789abcdef";
    U len = 0;
    for (U j = 0; j < n; ++j) {
        U x = src[j];
        if (mask[x >> 5] & (1u << (x & 31))) {
            dst[len++] = ':';
            dst[len++] = digits[x >> 4];
            dst[len++] = digits[x & 15];
        } else {
            dst[len++] = (Byte)x;
        }
    }
    return len;
}
static U (*volatile convert)(const Byte*, U, Byte*) = encode;

int main(void) {
    const size_t page = 4096;
    Byte* buf = mmap(NULL, 4 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (buf == MAP_FAILED || mprotect(buf + page, page, PROT_NONE) || mprotect(buf + 3 * page, page, PROT_NONE))
        return 1;
    Byte ref[3 * 257];
    for (U mode = 0; mode < 3; ++mode)
        for (U n = 0; n <= 257; ++n) {
            Byte* src = buf + page - n;
            U len = 0;
            for (U j = 0; j < n; ++j) {
                Byte c = mode == 0 ? 32 : mode == 1 ? 0 : (Byte)(j * 17 + n);
                src[j] = c;
                if (c & 32) {
                    ref[len++] = c;
                } else {
                    ref[len++] = ':';
                    ref[len++] = "0123456789abcdef"[c / 16];
                    ref[len++] = "0123456789abcdef"[c % 16];
                }
            }
            Byte* dst = buf + 3 * page - len;
            dst[-1] = 0xa5;
            if (convert(src, n, dst) != len || dst[-1] != 0xa5) return 2;
            for (U j = 0; j < len; ++j)
                if (dst[j] != ref[j]) return 3;
        }
    return munmap(buf, 4 * page) != 0;
}
