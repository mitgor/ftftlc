/* Independent tests of slicing eligibility and visible table side effects. */
typedef unsigned U;
#define KERNEL(name, change, after)                                     \
U name(U *words, U n, U *map, U *unused) {                              \
    U state = 0x12345678;                                               \
    for (U j=0; j<256; ++j) {                                           \
        U t = j;                                                        \
        for (U k=0; k<8; ++k)                                          \
            t = (t >> 1) ^ ((0u - (t & 1)) & 0x82f63b78u);              \
        map[j] = t ^ (change);                                          \
    }                                                                   \
    after;                                                              \
    for (U i=0; i<n; ++i) {                                             \
        U b = (words[i>>2] >> ((i & 3)*8)) & 255;                       \
        state = map[(state ^ b) & 255] ^ (state >> 8);                  \
    }                                                                   \
    return state;                                                       \
}
KERNEL(linear_map, 0, (void)0)
KERNEL(non_linear, (j & (j>>1)) & 1, (void)0)
KERNEL(modified_map, 0, map[120] ^= n)
