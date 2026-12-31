/* A different threshold from the codec, plus an observable side effect. */
unsigned width(unsigned x) {
    unsigned e = 1;
    while ((x >> e) >= 16) e++;
    return e;
}
unsigned count_width(unsigned x, unsigned *calls) {
    unsigned e = 1;
    while ((x >> e) >= 16) {
        ++*calls;
        e++;
    }
    return e;
}
