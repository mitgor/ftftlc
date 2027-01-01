// MIT License, see LICENSE
// Exercise both sides of each 16-pixel boundary. The last two windows
// can repeat pixels anywhere in the row, but must never read past its halo.
#include <stddef.h>
#include <stdint.h>
#include <sys/mman.h>
#include <unistd.h>

typedef unsigned char Byte;
typedef uint32_t U;

#define WIDTHS(X) X(16) X(17) X(31) X(32) X(33) X(47) X(48) X(49) X(50) X(61) X(62) X(63) X(64)
#define FILTER(n)                                                                   \
    static U filter##n(const Byte* src, U k, U* dst) {                              \
        for (size_t j = 1; j <= n; ++j) {                                           \
            int a = src[j + 1] - src[j - 1];                                        \
            int b = src[j + 4] - src[j + 2];                                        \
            int c = src[j + 7] - src[j + 5];                                        \
            int d = src[j + 10] - src[j + 8];                                       \
            dst[k++] = (U)(a + b + 2 * c);                                          \
            dst[k++] = (U)(a - b + 2 * d);                                          \
        }                                                                           \
        return k;                                                                   \
    }
WIDTHS(FILTER)
#define ADDRESS(n) filter##n,
#define COUNT(n) n,
static U (*volatile filters[])(const Byte*, U, U*) = {WIDTHS(ADDRESS)};
static const U counts[] = {WIDTHS(COUNT)};

int main(void) {
    size_t page = (size_t)sysconf(_SC_PAGESIZE);
    Byte* p = mmap(NULL, 4 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (p == MAP_FAILED || mprotect(p + page, page, PROT_NONE) || mprotect(p + 3 * page, page, PROT_NONE))
        return 1;
    for (U i = 0; i < sizeof counts / sizeof counts[0]; ++i) {
        U n = counts[i];
        for (U seed = 0; seed < 32; ++seed) {
            Byte* src = p + page - (n + 11);
            U* dst = (U*)(p + 3 * page) - 2 * n;
            for (U j = 0; j < n + 11; ++j) src[j] = (Byte)(seed * 47 + j * 193 + j * j);
            dst[-1] = 123456;
            if (filters[i](src, seed, dst - seed) != seed + 2 * n || dst[-1] != 123456) return 2;
            for (U j = 0; j < n; ++j) {
                int a = src[j + 2] - src[j], b = src[j + 5] - src[j + 3];
                if (dst[2 * j] != (U)(a + b + 2 * (src[j + 8] - src[j + 6]))) return 3;
                if (dst[2 * j + 1] != (U)(a - b + 2 * (src[j + 11] - src[j + 9]))) return 4;
            }
        }
    }
    return munmap(p, 4 * page) != 0;
}
