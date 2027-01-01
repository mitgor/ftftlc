// MIT License, see LICENSE
// Put both input planes and the output against guard pages. Varying the
// length exercises every remainder for both four- and eight-block loops.
#include <stddef.h>
#include <stdint.h>
#include <sys/mman.h>

typedef uint32_t U;
enum { page = 4096 };
static void dots(const signed char* src, U* dest, U n) {
    for (U j = 0; j < n; ++j) {
        const signed char* a = src + j * 32;
        const signed char* b = a + 2 * page;
        int sum = 0;
        for (size_t t = 0; t < 32; ++t) sum += a[t] * b[t];
        dest[j] = (U)sum;
    }
}
static void (*volatile kernel)(const signed char*, U*, U) = dots;

int main(void) {
    signed char* buf = mmap(NULL, 6 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (buf == MAP_FAILED) return 1;
    for (int i = 1; i < 6; i += 2)
        if (mprotect(buf + i * page, page, PROT_NONE)) return 2;
    for (U n = 0; n <= 128; ++n) {
        signed char* src = buf + page - 32 * n;
        U* out = (U*)(buf + 5 * page) - n;
        U ref[128] = {0};
        for (U t = 0; t < n * 32; ++t) {
            int a = (int)((73 * t + n * 31 + t / 9) & 255) - 128;
            int b = (int)((t * 13 + n + t / 3) & 255) - 128;
            src[t] = (signed char)a;
            src[2 * page + t] = (signed char)b;
            ref[t / 32] += (U)(a * b);
        }
        out[-1] = 0xdecaf;
        kernel(src, out, n);
        if (out[-1] != 0xdecaf) return 3;
        for (U i = 0; i < n; ++i)
            if (out[i] != ref[i]) return 4;
    }
    return munmap(buf, 6 * page) != 0;
}
