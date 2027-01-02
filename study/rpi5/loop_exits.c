// MIT License, see LICENSE
#include <stdint.h>
#include <stdio.h>

typedef uint32_t U;
static volatile U word;
static volatile U limit;

static U add_word(U n, U seed) {
    U sum = seed;
    for (U i = 0; i < n; ++i) sum += word;
    if (sum & 1) return sum ^ 0x55555555;
    return sum + n;
}

// This form must run once even for a zero limit.
static U at_least_once(U n) {
    U i = 0, sum = 0;
    do {
        sum += word;
    } while (++i < n);
    return sum;
}

static U early_exit(U n, U stop) {
    U sum = 0;
    for (U i = 0; i < n; ++i) {
        if (sum == stop) break;
        sum += word;
    }
    return sum;
}

static U wide(uint64_t n) {
    U sum = 0;
    for (uint64_t i = 0; i < n; i++) sum += word;
    return sum;
}

int main(void) {
    for (U i = 0; i <= 513; ++i) {
        limit = i;
        word = i * 0x9e3779b9u + 1;
        U seed = 0xfffffff0u - i;
        U sum = word * i;
        U total = seed + sum;
        U expected = total & 1 ? total ^ 0x55555555 : total + i;
        if (add_word(limit, seed) != expected || wide(limit) != sum) return 1;
        if (at_least_once(limit) != (i ? sum : word)) return 2;
        U stop = word * (i / 2);
        if (early_exit(limit, stop) != stop) return 3;
        printf("%u %u\n", sum, total);
    }
    // A very large unsigned limit must not be interpreted as negative.
    word = 1;
    limit = 0xffffffffu;
    return early_exit(limit, 5) != 5;
}
