/* A different prefix length, and a near miss with a visible store. */
typedef unsigned U;
static U octet(U *p, U i) {
    return (p[i >> 2] >> ((i & 3) * 8)) & 255;
}
static inline __attribute__((always_inline)) U prefix(U *p, U i, U j, U n) {
    U k = 0;
    while ((k < 73) & (i + k < n)) {
        if (octet(p,i+k) != octet(p,j+k)) return k;
        ++k;
    }
    return k;
}
U span(U *p, U i, U j, U n) {
    if (i >= n) return 1;
    U k = prefix(p,i,j,n);
    return k < 4 ? 1 : k + 5;
}
static inline __attribute__((always_inline)) U count_prefix(U *p, U i, U j, U n) {
    U k = 0;
    while ((k < 73) & (i + k < n)) {
        ++p[200];
        if (octet(p,i+k) != octet(p,j+k)) return k;
        ++k;
    }
    return k;
}
U counted(U *p, U i, U j, U n) {
    if (i >= n) return 1;
    U k = count_prefix(p,i,j,n);
    return k < 4 ? 1 : k + 5;
}
