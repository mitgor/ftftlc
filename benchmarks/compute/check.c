/* Compile with and without DotProd. Volatile reads keep the oracle scalar. */
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

typedef signed char S;
typedef unsigned char B;
typedef uint32_t U;
#define TEST static __attribute__((noinline))

TEST U signed_dot(const S *a, const S *b, size_t n, U seed) {
    for (size_t i = 0; i < n; ++i) seed += a[i] * b[i];
    return seed;
}

TEST U unsigned_dot(const B *a, const B *b, size_t n, U seed) {
    for (size_t i = 0; i < n; ++i) seed += a[i] * b[i];
    return seed;
}

TEST U mixed(const S *a, const B *b, size_t n) {
    U s = 0;
    for (size_t i = 0; i < n; ++i) s += a[i] * b[i];
    return s;
}

TEST uint64_t wide(const B *a, const B *b, size_t n) {
    uint64_t s = 0;
    for (size_t i = 0; i < n; ++i) s += a[i] * b[i];
    return s;
}

TEST U differences(const B *a, const B *b, size_t n) {
    U s = 0;
    for (size_t i = 0; i < n; ++i) {
        int d = a[i] - b[i];
        s += d < 0 ? -d : d;
    }
    return s;
}

TEST U byte_sum(const B *a, size_t n) {
    U s = 19;
    for (size_t i = 0; i < n; ++i) s += a[i];
    return s;
}

TEST U count(const B *a, size_t n) {
    U s = 123;
    for (size_t i = 0; i < n; ++i) s += a[i] == 255;
    return s;
}

TEST U joint(const B *a, const B *b, size_t first, size_t n) {
    U s = 0, t = 0;
    for (size_t i = first; i < n; ++i) {
        s += a[i] * b[i];
        t += a[i] * a[i];
    }
    return s ^ t;
}

static int check(const B *a, const B *b, size_t n) {
    const volatile B *x = a, *y = b;
    U seed = 0xfffffff1u, s = seed, m = 0, d = 0, t = 19, c = 123, dot = 0, square = 0;
    uint64_t w = 0;
    for (size_t i = 0; i < n; ++i) {
        int p = x[i], q = y[i];
        s += (S)p * (S)q;
        m += (S)p * q;
        w += p * q;
        d += p > q ? p - q : q - p;
        t += p;
        c += p == 255;
        if (i >= 3) {
            dot += p * q;
            square += p * p;
        }
    }
    if (signed_dot((const S *)a, (const S *)b, n, seed) != s) return 1;
    if (unsigned_dot(a, b, n, seed) != (U)w + seed) return 2;
    if (mixed((const S *)a, b, n) != m) return 3;
    if (wide(a, b, n) != w) return 4;
    if (differences(a, b, n) != d) return 5;
    if (byte_sum(a, n) != t) return 6;
    if (count(a, n) != c) return 7;
    if (joint(a, b, 3, n) != (dot ^ square)) return 8;
    return 0;
}

static B a[300017], b[300017];
int main(void) {
    U seed = 12345;
    for (U i = 0; i < sizeof a; ++i) {
        seed = 1664525u * seed + 1013904223u;
        a[i] = i < 512 ? (B)(seed >> 24) : 255;
        b[i] = i < 512 ? (B)(seed >> 16) : 255;
    }
    for (U n = 0; n <= 257; ++n)
        for (U offset = 0; offset < 16; ++offset) {
            int error = check(a + offset, b + 15 - offset, n);
            if (error) {
                printf("check %d failed at %u, offset %u\n", error, n, offset);
                return error;
            }
        }
    return check(a + 1, a + 1, sizeof a - 1);
}
