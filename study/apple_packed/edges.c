// MIT License, see LICENSE
// Check the carry boundary for byte expansions, including exact capacity.
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>

typedef unsigned char Byte;
typedef uint32_t U;
typedef U (*Encode)(const Byte*, U, Byte*);

#define EXPAND(fn, last)                                                                                               \
    static U fn(const Byte* src, U n, Byte* dst) {                                                                     \
        static const U mask[8] = {0, 0, 0xffffffff, 7, 0, 0xffffffff, 0, 0xffffffff};                                   \
        static const Byte alphabet[16] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, last};                    \
        U pos = 0;                                                                                                     \
        for (U j = 0; j < n; ++j) {                                                                                    \
            U x = src[j];                                                                                              \
            if (mask[x >> 5] & (1u << (x & 31))) {                                                                     \
                dst[pos++] = 255;                                                                                      \
                dst[pos++] = alphabet[x >> 4];                                                                         \
                dst[pos++] = alphabet[x & 15];                                                                         \
            } else dst[pos++] = (Byte)x;                                                                               \
        }                                                                                                              \
        return pos;                                                                                                    \
    }

EXPAND(low, 127)
EXPAND(high, 128)
EXPAND(full, 255)
static Encode volatile tests[] = {low, high, full};

int main(void) {
    size_t page = (size_t)getpagesize();
    Byte* p = mmap(NULL, 4 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0);
    if (p == MAP_FAILED || mprotect(p + page, page, PROT_NONE) || mprotect(p + 3 * page, page, PROT_NONE)) return 1;
    for (U i = 0; i < 3; ++i)
        for (U mode = 0; mode < 3; ++mode)
            for (U n = 0; n <= 257; ++n) {
                Byte* src = p + page - n;
                U bytes = n;
                for (U j = 0; j < n; ++j) {
                    U x = mode == 0 ? 255 : mode == 1 ? 15 : (j * 179 + n) & 255;
                    src[j] = (Byte)x;
                    if ((x >= 64 && x <= 98) || (x >= 160 && x < 192) || x >= 224) bytes += 2;
                }
                Byte* dst = p + 3 * page - bytes;
                dst[-1] = 77;
                if (tests[i](src, n, dst) != bytes || dst[-1] != 77) return 2;
                if (fwrite(dst, 1, bytes, stdout) != bytes) return 3;
            }
    return munmap(p, 4 * page) != 0;
}
