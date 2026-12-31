/* Non-codec kernels to exercise rejection of unsafe byte-store rewrites. */
typedef unsigned U;
#define APPEND(name, start, step, clear, extra)                     \
U name(U *in, U n, U *out, U *scratch) {                            \
    U i = start;                                                    \
    while (i < n) {                                                 \
        U p = i << 3;                                               \
        U b = (in[i >> 2] >> (p & 31)) & 255;                      \
        if (clear && !(p & 31)) out[p >> 5] = 0;                    \
        out[p >> 5] |= b << (p & 31);                               \
        extra;                                                      \
        i += step;                                                  \
    }                                                               \
    return i;                                                       \
}
APPEND(all_lanes, 0, 1, 1, (void)0)
APPEND(skip_first, 1, 1, 1, (void)0)
APPEND(missing_clear, 0, 1, 0, (void)0)
APPEND(holes, 1, 2, 1, (void)0)
APPEND(interference, 0, 1, 1, out[i >> 2] |= 0x80808080u)
U near_page(U *in, U n, U *out, U *scratch) {
    if (n < 258) return (n + 255) >> 8;
    return n;
}
U within_page(U *in, U n, U *out, U *scratch) {
    if (n < 256) return (n + 256) >> 8;
    return n;
}
