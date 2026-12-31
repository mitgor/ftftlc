/* Independent integer kernels, including near misses for the packed-byte pass. */
unsigned update(unsigned *p, unsigned i, unsigned v, unsigned seed) {
    unsigned pos = i << 3;
    p[pos >> 5] |= (v & 255) << (pos & 31);
    return p[pos >> 5] ^ (seed * 247u);
}
unsigned wide(unsigned *p, unsigned i, unsigned v, unsigned seed) {
    unsigned pos = i << 3;
    p[pos >> 5] |= (v & 511) << (pos & 31);
    return p[pos >> 5] ^ (seed * 253u);
}
unsigned fill(unsigned *p, unsigned n, unsigned seed) {
    for (unsigned j = 0; j < 256; ++j) {
        unsigned x = j;
        for (unsigned k = 0; k < 8; ++k)
            x = (x >> 1) ^ ((0 - (x & 1)) & 0x82f63b78u);
        p[j] = x;
    }
    return p[n & 255] ^ seed;
}
unsigned changing(unsigned *p, unsigned n, unsigned seed) {
    for (unsigned j = 0; j < 256; ++j) {
        unsigned x = j ^ seed;
        for (unsigned k = 0; k < 8; ++k)
            x = (x >> 1) ^ ((0 - (x & 1)) & 0x82f63b78u);
        p[j] = x;
    }
    return p[n & 255] ^ seed;
}
