// MIT License, see LICENSE
#define main unused_worker
#include "../../benchmarks/compute/kernels.cpp"
#undef main

// Keep the disjoint global arrays visible to the optimizer. Test every
// combination of the 32-block body, quartet, pair and single-block tail.
// Hide the test loop bound so the kernel's own range check survives.
static volatile U requested;

int main() {
    for (U i = 0; i < sizeof input; ++i)
        input[i] = i % 7 ? (Byte)(i * 13 + i / 32) : (i < 8192 ? 128 : 127);
    for (U n = 0; n <= 256; ++n) {
        for (U i = 0; i <= 256; ++i) output[i] = 0xdecafbad;
        requested = n;
        if (q8(input, requested, output) != n) return 1;
        for (U i = n; i <= 256; ++i)
            if (output[i] != 0xdecafbad) return 2;
        if (fwrite(output, sizeof(U), n, stdout) != n) return 3;
    }
    return 0;
}
