#include "worker.h"

// Integer inner product of Q8_0 blocks. Keep each block's result before scaling.
static U q8(const Byte *data, U n, U *out) {
    if (n > 256) return 0;
    for (U block = 0; block < n; ++block) {
        const signed char *a = reinterpret_cast<const signed char *>(data) + block * 32;
        const signed char *b = a + 8192;
        int sum = 0;
        for (size_t i = 0; i < 32; ++i) sum += a[i] * b[i];
        out[block] = static_cast<U>(sum);
    }
    return n;
}

// Both unnormalized 3x3 Sobel derivatives, interior pixels only.
static U sobel(const Byte *data, U width, U *out) {
    if (width != 64) return 0;
    U k = 0;
    for (U y = 1; y < 63; ++y) {
        const Byte *mid = data + y * width;
        const Byte *top = mid - width, *bottom = mid + width;
        for (U x = 1; x < 63; ++x) {
            int dx = top[x+1] - top[x-1] + 2 * (mid[x+1] - mid[x-1]) + bottom[x+1] - bottom[x-1];
            int dy = bottom[x-1] - top[x-1] + 2 * (bottom[x] - top[x]) + bottom[x+1] - top[x+1];
            out[k++] = static_cast<U>(dx);
            out[k++] = static_cast<U>(dy);
        }
    }
    return k;
}

int main() {
    static Kernel volatile table[] = {q8, sobel};
    return run(table, 2);
}
