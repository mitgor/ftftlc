// Validate live dependencies across eight-key batches and the scalar tail.
#include <stdio.h>
#include <string.h>
#include "../../benchmarks/extended/operations.c"

static U (*volatile run)(U *, U, U *, U *) = lookup;
static U storage[3073], expected[3072];

int main(void) {
    U state = 391, cases = 0;
    U lengths[] = {127, 128, 255, 256, 257, 263, 264, 265, 511, 512, 513, 768};
    U targets[] = {0, 1, 2000, 2047, 2048, 2049, 2050, 2051, 2052, 2053, 2054, 2055,
                   2056, 2057, 2063, 2064, 2079, 2080, 2176, 2303, 2304};
    for (U offset = 0; offset < 2; ++offset) {
        U *actual = storage + offset;
        for (U n = 0; n < sizeof lengths / sizeof *lengths; ++n) {
            for (U d = 0; d < sizeof targets / sizeof *targets; ++d) {
                for (U filled = 0; filled < 1024; filled += 93) {
                    for (U k = 0; k < sizeof expected / sizeof *expected; ++k)
                        expected[k] = state = state * 1664525u + 1013904223u;
                    for (U k = filled; k < 1024; ++k) expected[2 * k] = 0;
                    // Keep a sentinel outside the output range even when
                    // a result overwrites the table's last record.
                    expected[1800] = 0;
                    memcpy(actual, expected, sizeof expected);
                    for (U i = 0; i < lengths[n]; ++i) {
                        U key = expected[2048 + i], start = (key * 2654435761u) >> 22;
                        for (U j = 0; j < 1024; ++j) {
                            U at = 2 * ((start + j) % 1024);
                            if (!expected[at] || expected[at] == key) {
                                expected[targets[d] + i] = expected[at + 1];
                                break;
                            }
                        }
                    }
                    if (run(actual, lengths[n], actual + targets[d], NULL) != lengths[n] ||
                        memcmp(actual, expected, sizeof expected)) {
                        printf("Mismatch offset=%u count=%u target=%u filled=%u\n",
                               offset, lengths[n], targets[d], filled);
                        return 1;
                    }
                    ++cases;
                }
            }
        }
    }
    printf("PASS %u lookup alias and cleanup cases\n", cases);
    return 0;
}
