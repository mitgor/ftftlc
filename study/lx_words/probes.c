/* Compile separately from the benchmark. */
typedef unsigned U;
#define DOT(name, taps, bias, shift) \
U name(U *x, U n, U *y, U *w) { \
    for (U i = 0; i < n; ++i) { \
        U v = bias; \
        for (U j = 0; j < taps; ++j) v += x[i+j] * w[j]; \
        y[i] = v >> shift; \
    } \
    return n; \
}
DOT(dot4, 4, 0, 0)
DOT(dot8, 8, 1, 16)
DOT(dot12, 12, -1, 31)
DOT(dot16, 16, -2048, 7)
DOT(large, 16, 2048, 9)

U bins(U *x, U n, U *y, U *w) {
    for (U i = 0; i < n; ++i) {
        U v = x[i];
        ++y[v & 255];
        ++y[(v >> 8) & 255];
        ++y[(v >> 16) & 255];
        ++y[v >> 24];
    }
    return n;
}
