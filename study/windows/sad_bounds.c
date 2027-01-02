// MIT License, see LICENSE
// Check every four-block remainder against a scalar reference. Each plane
// and the output end immediately before an inaccessible page.
#include <stdint.h>
#include <stddef.h>
#include <sys/mman.h>

typedef uint32_t U;
typedef unsigned char Byte;
enum { page = 4096 };
typedef void (*Kernel)(const Byte *, U, U *);

#define DEFINE_SAD(N)                                                       \
static void sad##N(const Byte *src, U n, U *out) {                          \
    for (U j = 0; j < n; ++j) {                                            \
        const Byte *a = src + j * N, *b = a + 2 * page;                     \
        U sum = 0;                                                         \
        for (size_t i = 0; i < N; ++i) {                                   \
            int d = a[i] - b[i];                                           \
            sum += d < 0 ? -d : d;                                         \
        }                                                                  \
        out[j] = sum;                                                      \
    }                                                                      \
}
DEFINE_SAD(64)
DEFINE_SAD(128)
DEFINE_SAD(256)
static Kernel volatile kernels[] = {sad64, sad128, sad256};

int main(void) {
    Byte *buf = mmap(NULL, 6 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (buf == MAP_FAILED) return 1;
    for (U j = 1; j < 6; j += 2)
        if (mprotect(buf + j * page, page, PROT_NONE)) return 2;
    for (U k = 0; k < 3; ++k) {
        U width = 64u << k;
        for (U n = 0; n <= page / width; ++n) {
            Byte *src = buf + page - width * n;
            U *dst = (U *)(buf + 5 * page) - n;
            for (U mode = 0; mode < 3; ++mode) {
                U expected[64] = {0};
                for (U j = 0; j < n * width; ++j) {
                    int x = mode ? (mode == 1 ? 255 : 0) : (j * 17 + j / 3 + n) & 255;
                    int y = mode ? 255 - x : (j * 9 + j / 7 + 3 * n) & 255;
                    src[j] = (Byte)x;
                    src[2 * page + j] = (Byte)y;
                    expected[j / width] += x < y ? y - x : x - y;
                }
                dst[-1] = 0x1234abcd;
                for (U i = 0; i < n; ++i) dst[i] = ~0u;
                kernels[k](src, n, dst);
                if (dst[-1] != 0x1234abcd) return 3;
                for (U i = 0; i < n; ++i)
                    if (dst[i] != expected[i]) return 4;
            }
        }
    }
    return munmap(buf, 6 * page) != 0;
}
