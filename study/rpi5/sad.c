// MIT License, see LICENSE
#define main unused_worker
#include "../../benchmarks/compute/kernels.c"
#undef main

// Keep the planes and destination distinct and statically sized. Cover
// the 16-block loop, four-block cleanup and every possible tail.
// Hide the test loop bound so the kernel's own range check survives.
static volatile U requested;

int main(void) {
    for (U i = 0; i < 8192; ++i) {
        input[i] = (Byte)(i * 13 + i / 256);
        input[8192 + i] = (Byte)(i * 41 - i / 128);
    }
    for (U n = 0; n <= 32; ++n) {
        output[n] = 0xdecafbad;
        requested = n;
        if (sad(input, requested, output) != n || output[n] != 0xdecafbad) return 1;
        if (fwrite(output, sizeof(U), n, stdout) != n) return 2;
    }
    return 0;
}
