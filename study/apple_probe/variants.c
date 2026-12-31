/* Compare the complete result stream, including two guard words, to
   Clang -O0. Each variant has a different radix or probe range. */
#include <stdio.h>
#include <string.h>
typedef unsigned U;
static U buf[4096], out[4096], seed = 413;
static U rnd(void) {
    seed = 1664525u * seed + 1013904223;
    return seed ^ (seed >> 11);
}
typedef U (*fn)(U*, U, U*);
#define FIELDS(id, rad, sep, bias)                                                                                     \
    U id(U* p, U n, U* q) {                                                                                            \
        U v = 0, k = 0;                                                                                                \
        for (U j = 0; j < n; ++j) {                                                                                    \
            U x = p[j / 4] >> (8 * (j % 4)) & 255;                                                                     \
            if (x == sep) {                                                                                            \
                q[k++] = v;                                                                                            \
                v = 0;                                                                                                 \
            } else                                                                                                     \
                v = v * rad + x - bias;                                                                                \
        }                                                                                                              \
        return k;                                                                                                      \
    }
FIELDS(base7, 7, 9, 65)
FIELDS(base12, 12, 32, 1)
FIELDS(base17, 17, 255, 37)
FIELDS(base36, 36, 0, 97)
#define TABLE(name, shift, mult)                                                                                       \
    U name(U* p, U n, U* q) {                                                                                          \
        for (U i = 0; i < n; ++i) {                                                                                    \
            U key = p[2048 + i], s = key * mult >> shift;                                                              \
            while (p[2 * s] && p[2 * s] != key) s = (s + 1) & ((1u << (32 - shift)) - 1);                              \
            q[i] = p[2 * s + 1];                                                                                       \
        }                                                                                                              \
        return n;                                                                                                      \
    }
TABLE(slots256, 24, 35791u)
TABLE(slots128, 25, 16777619u)
TABLE(slots512, 23, 2246822519u)
static fn volatile funcs[] = {base7, base12, base17, base36, slots256, slots128, slots512};
int main(void) {
    for (U j = 0; j < 7; ++j)
        for (U round = 0; round < 384; ++round) {
            for (U i = 0; i < 4096; ++i) buf[i] = rnd();
            /* Keep an empty slot every eight records so every miss terminates. */
            for (U i = 0; i < 1024; ++i)
                if (i % 8 == 0) buf[i * 2] = 0;
            memset(out, 0xcc, sizeof out);
            U m = funcs[j](buf, round * 3, out);
            if (m > 4094) return 1;
            if (fwrite(&m, sizeof m, 1, stdout) != 1 || fwrite(out, sizeof(U), m + 2, stdout) != m + 2) return 2;
        }
    return 0;
}
