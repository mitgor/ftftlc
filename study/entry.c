#ifdef FIXED
#include "fixed.c"
#else
#include "codec.c"
#endif
/* Keep the exact four-argument ABI and avoid specializing the workload. */
typedef unsigned (*operation)(unsigned *, unsigned, unsigned *, unsigned *);
operation volatile enc = gz_encode, dec = gz_decode;
static unsigned input[4][1024], packed[4][2048], scratch[1024], restored[1024];
#include <stdio.h>
#include <time.h>
static unsigned long long now(void) {
    struct timespec t;
    if (clock_gettime(CLOCK_MONOTONIC, &t)) return 0;
    return t.tv_sec * 1000000000ull + t.tv_nsec;
}
int main(void) {
    unsigned sizes[4], sum = 0;
    if (fread(input, sizeof(input), 1, stdin) != 1) return 1;
    for (unsigned j = 0; j < 4; ++j) {
        sizes[j] = enc(input[j],4096,packed[j],scratch);
        if (!dec(packed[j],sizes[j],restored,scratch)) return 2;
        for (unsigned i = 0; i < 1024; ++i)
            if (input[j][i] != restored[i]) return 3;
    }
    unsigned long long start = now();
    for (unsigned r = 0; r < 2048; ++r)
        sum += enc(input[r&3],4096,packed[r&3],scratch);
    unsigned long long mid = now();
    for (unsigned r = 0; r < 2048; ++r)
        sum += dec(packed[r&3],sizes[r&3],restored,scratch);
    unsigned long long end = now();
    if (sum != 512 * 7494 + 2048 || !start || mid <= start || end <= mid) return 4;
    printf("%llu %llu\n",mid-start,end-mid);
    return 0;
}
