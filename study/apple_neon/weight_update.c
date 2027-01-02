// MIT License, see LICENSE
// Exercise both sides of a range decision, including equality and wraparound.
#include <stdint.h>
#include <stdio.h>

typedef uint32_t U;
typedef uint16_t Weight;

__attribute__((noinline)) U step(Weight *p, U range, U code, U index) {
    U w = *p;
    U split = (range >> 11) * w;
    if (code < split) {
        *p = (Weight)(w + ((2048u - w) >> 5));
        range = split;
        index *= 2;
    } else {
        *p = (Weight)(w - (w >> 5));
        code -= split;
        range -= split;
        index = 2 * index + 1;
    }
    return range ^ (code * 31) ^ index;
}

// Only the first loop carries the selected index into the next load.
// Both loops use the chosen value as the continuation test.
__attribute__((noinline)) U walk(Weight *table, U key, U factor) {
    U i = 0;
    do {
        U w = table[i];
        if (key < w * factor) {
            table[i] = (Weight)(w + 7);
            i += 3;
        } else {
            table[i] = (Weight)(w - 5);
            i += 2;
        }
    } while (i < 97);
    return i;
}

__attribute__((noinline)) U scan(Weight *table, U key, U factor) {
    U i = 0;
    do {
        U w = *table;
        if (key < w * factor) {
            *table = (Weight)(w + 7);
            i += 3;
        } else {
            *table = (Weight)(w - 5);
            i += 2;
        }
        ++table;
    } while (i < 97);
    return i;
}

// The extra write, differing addresses and conditional read must survive.
__attribute__((noinline)) U guarded(Weight *p, Weight *q, U factor, U code, const U *extra) {
    U w = *p;
    if (code >= w * factor) {
        *p = (Weight)(w + 1);
        *q = (Weight)(w - 1);
        return w + *extra;
    }
    *q = (Weight)(w + 2);
    return w;
}

int main(void) {
    U state = 1;
    Weight table[97];
    for (U j = 0; j < 97; ++j) table[j] = (Weight)(j * 1711u);
    for (U j = 0; j < 256; ++j) {
        state = state * 1664525u + 1013904223u;
        U a = walk(table, state, state ^ j);
        U b = scan(table, state, state ^ j);
        printf("%u %u\n", a, b);
        if (fwrite(table, sizeof table, 1, stdout) != 1) return 1;
    }
    state = 1;
    for (U i = 0; i < 65536; ++i) {
        state = state * 1664525u + 1013904223u;
        U split = (state >> 11) * i;
        U codes[] = {split - 1, split, split + 1, state ^ i};
        for (U k = 0; k < 4; ++k) {
            Weight p = (Weight)i, q = 0;
            U result = step(&p, state, codes[k], i);
            U flag = guarded(&p, &q, state, codes[k], codes[k] >= p * state ? &state : NULL);
            U words[] = {result, flag, p, q};
            if (fwrite(words, sizeof words, 1, stdout) != 1) return 1;
        }
    }
    return 0;
}
