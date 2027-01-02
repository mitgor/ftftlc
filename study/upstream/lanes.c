// Keep FTFTLC dot products and upstream byte reductions and conversions
// in the same translation unit. Check each vector width and scalar tail.
#include <stddef.h>
#include <stdint.h>

typedef unsigned char byte;
static unsigned product(const byte *a, const byte *b, size_t n) {
    unsigned v = 13;
    for (size_t i = 0; i < n; ++i) v += a[i] * b[i];
    return v;
}
static unsigned distance(const byte *a, const byte *b, size_t n) {
    unsigned v = 7;
    for (size_t i = 0; i < n; ++i) {
        int d = a[i] - b[i];
        v += d * d;
    }
    return v;
}
static unsigned sum(const byte *a, const byte *b, size_t n) {
    unsigned v = 19;
    for (size_t i = 0; i < n; ++i) v += a[i];
    return v;
}
static unsigned count(const byte *a, const byte *b, size_t n) {
    unsigned v = 29;
    for (size_t i = 0; i < n; ++i) v += a[i] < b[i];
    return v;
}
static void widen(double *restrict dst, const float *restrict src, size_t n) {
    for (size_t i = 0; i < n; ++i) dst[i] = src[i] * 1.25;
}
static void narrow(float *restrict dst, const double *restrict src, size_t n) {
    for (size_t i = 0; i < n; ++i) dst[i] = (float)(src[i] - 0.5);
}
static unsigned (*volatile reduce[])(const byte *, const byte *, size_t) = {product, distance, sum, count};
static void (*volatile up)(double *, const float *, size_t) = widen;
static void (*volatile down)(float *, const double *, size_t) = narrow;
int main(void) {
    byte a[260], b[260];
    double d[260];
    float x[260], y[260];
    unsigned expected[] = {13, 7, 19, 29};
    for (unsigned n = 0; n < 260; ++n) {
        d[n] = y[n] = -1;
        up(d, x, n);
        down(y, d, n);
        if (d[n] != -1 || y[n] != -1) return 1;
        for (unsigned i = 0; i < n; ++i)
            if (d[i] != x[i] * 1.25 || y[i] != (float)(x[i] * 1.25 - 0.5)) return 2;
        for (unsigned i = 0; i < 4; ++i)
            if (reduce[i](a, b, n) != expected[i]) return 3 + i;
        a[n] = (byte)(n * 17);
        b[n] = (byte)(255 - n * 7);
        int delta = a[n] - b[n];
        x[n] = delta * 0.25f;
        expected[0] += a[n] * b[n];
        expected[1] += delta * delta;
        expected[2] += a[n];
        expected[3] += a[n] < b[n];
    }
    return 0;
}
