// A result can become a future query, including across a four-key batch.
#include <stdio.h>
#include <string.h>
#include "../../benchmarks/extended/operations.c"

static U (*volatile run)(U *, U, U *, U *) = lookup;
static U actual[2048 + 160], expected[2048 + 160];

int main(void) {
    U state = 137, cases = 0;
    for (U filled = 0; filled <= 1023; filled += 93) {
        for (U n = 29; n <= 131; ++n) {
            for (U gap = 0; gap <= 8; ++gap) {
                for (U k = 0; k < sizeof expected / sizeof *expected; ++k)
                    expected[k] = state = state * 1664525u + 1013904223u;
                // Leave at least one sentinel. A dense prefix exercises
                // repeated range tests and the masked wrap step.
                for (U k = filled; k < 1024; ++k) expected[2 * k] = 0;
                memcpy(actual, expected, sizeof actual);
                for (U i = 0; i < n; ++i) {
                    U key = expected[2048 + i];
                    U start = (key * 2654435761u) >> 22;
                    for (U j = 0; j < 1024; ++j) {
                        U at = 2 * ((start + j) % 1024);
                        if (!expected[at] || expected[at] == key) {
                            expected[2048 + gap + i] = expected[at + 1];
                            break;
                        }
                    }
                }
                if (run(actual, n, actual + 2048 + gap, NULL) != n ||
                    memcmp(actual, expected, sizeof actual)) {
                    printf("Mismatch n=%u filled=%u gap=%u\n", n, filled, gap);
                    return 1;
                }
                ++cases;
            }
        }
    }
    printf("PASS %u query alias cases\n", cases);
    return 0;
}
