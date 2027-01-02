// MIT License, see LICENSE
// Fresh inputs for CPU calibration. Keep the standard fixtures out of selection.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include "../../benchmarks/suite/kernels.c"
#include "../../benchmarks/extended/operations.c"

static uint64_t now(void) {
    struct timespec t;
    if (clock_gettime(CLOCK_MONOTONIC, &t)) exit(2);
    return (uint64_t)t.tv_sec * 1000000000 + t.tv_nsec;
}
static U seed = 0x11acb701;
static U draw(void) {
    seed ^= seed << 13;
    seed ^= seed >> 17;
    seed ^= seed << 5;
    return seed;
}
static volatile U sink;

// One random cycle with exactly one link per cache line. Also time
// sequential scans of the same memory, including the zero-filled words.
static void memory(U kib, U line) {
    U count = kib * 1024 / sizeof(U), step = line / sizeof(U);
    U *a = calloc(count, sizeof(U));
    if (!a) exit(3);
    for (U j = step; j < count; j += step) {
        U slot = draw() % (j / step) * step;
        a[j] = a[slot];
        a[slot] = j;
    }
    U index = 0, links = count / step;
    for (U i = 0; i < links; ++i) index = a[index];
    if (index) exit(4);
    U hops = links < 262144 ? 262144 : links;
    uint64_t start = now();
    for (U i = 0; i < hops; ++i) index = a[index];
    sink = index;
    uint64_t middle = now();
    U sum = 0, scans = count < (1u << 23) ? (1u << 23) / count : 1;
    for (U j = 0; j < scans; ++j) {
        for (U i = 0; i < count; ++i) sum += a[i];
        sink = sum;
    }
    uint64_t end = now();
    printf("%u %u %llu %u %llu\n", kib, hops, (unsigned long long)(middle - start),
           scans * count * (U)sizeof(U), (unsigned long long)(end - middle));
    free(a);
}

typedef U (*Kernel)(U*, U, U*, U*);
static Kernel volatile kernels[] = {heapsort, lookup};
static U input[8192], output[4096], reference[4096];

static int compare(const void *p, const void *q) {
    U x = *(const U *)p, y = *(const U *)q;
    return (x > y) - (x < y);
}
static void trial(U kind, U n) {
    if (kind) {
        // Linear probing at 62.5% occupancy, half hits and half misses.
        for (U k = 1; k <= 640; ++k) {
            U key = k * 17389u, slot = (key * 2654435761u) >> 22;
            while (input[2 * slot]) slot = (slot + 1) & 1023;
            input[2 * slot] = key;
            input[2 * slot + 1] = k;
        }
        for (U i = 0; i < n; ++i) {
            U k = draw() % 1280 + 1;
            input[2048 + i] = k * 17389u;
            reference[i] = k <= 640 ? k : 0;
        }
    } else {
        for (U i = 0; i < n; ++i) {
            input[i] = draw();
            reference[i] = input[i] ^ 0x80000000u;
        }
        qsort(reference, n, sizeof(U), compare);
    }
    U calls = 0;
    uint64_t start = now(), elapsed;
    do {
        for (int j = 0; j < 32; ++j)
            sink = kernels[kind](input, n, output, NULL);
        calls += 32;
        elapsed = now() - start;
    } while (elapsed < 60000000);
    if (sink != n) exit(5);
    for (U i = 0; i < n; ++i)
        if (output[i] != reference[i]) exit(6);
    printf("%u %llu\n", calls, (unsigned long long)elapsed);
}

int main(int argc, char **argv) {
    if (argc != 3) return 1;
    U mode = (U)atoi(argv[1]), arg = (U)atoi(argv[2]);
    if (mode == 2 && (arg == 32 || arg == 64 || arg == 128)) {
        for (U kib = 4; kib <= 262144; kib *= 2) memory(kib, arg);
    } else if (mode < 2 && arg && arg <= 4096) {
        trial(mode, arg);
    } else return 1;
    return 0;
}
