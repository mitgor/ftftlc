// Check both table alignments at each 16-query boundary with live aliases into the next
// group, the cleanup queries and the key/value records themselves.
#include <stdio.h>
#include <string.h>
#include "../../benchmarks/extended/operations.c"

static U (*volatile probe)(U *, U, U *, U *) = lookup;
static U storage[2433], expected[2432];

int main(void) {
    U key = 1, cases = 0;
    while ((key * 2654435761u >> 22) != 1023) ++key;
    U dest[] = {0, 1, 2046, 2048, 2049, 2055, 2056, 2063, 2240};
    for (U offset = 0; offset < 2; ++offset) {
        U *actual = storage + offset;
        for (U n = 0; n <= 129; ++n) {
            for (U chain = 0; chain <= 17; ++chain) {
                for (U d = 0; d < sizeof dest / sizeof dest[0]; ++d) {
                    memset(expected, 0x5a, sizeof expected);
                    for (U j = 0; j < 1024; ++j) {
                        U distance = (j + 1) & 1023;
                        expected[2 * j] = distance < chain ? key + 1 : 0;
                        expected[2 * j + 1] = (j + 3) * 1234567u;
                    }
                    if (chain & 1) expected[2 * ((chain + 1022) & 1023)] = key;
                    for (U i = 0; i < n; ++i)
                        expected[2048 + i] = i % 3 == 0 ? key : i % 3 == 1 ? 0 : i * 98765u;
                    memcpy(actual, expected, sizeof expected);
                    for (U i = 0; i < n; ++i) {
                        U q = expected[2048 + i], start = (q * 2654435761u) / 4194304u;
                        for (U j = 0; j < 1024; ++j) {
                            U at = 2 * ((start + j) % 1024);
                            if (!expected[at] || expected[at] == q) {
                                expected[dest[d] + i] = expected[at + 1];
                                break;
                            }
                        }
                    }
                    if (probe(actual, n, actual + dest[d], NULL) != n || memcmp(actual, expected, sizeof expected)) {
                        printf("Mismatch offset=%u n=%u chain=%u destination=%u\n", offset, n, chain, dest[d]);
                        return 1;
                    }
                    ++cases;
                }
            }
        }
    }
    printf("PASS %u grouped lookup and cleanup cases\n", cases);
    return 0;
}
