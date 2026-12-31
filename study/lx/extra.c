/* Independent bit-at-a-time oracle linked beside the unchanged codec object. */
typedef unsigned U;
extern U gz_symbol(U *, U, U), gz_length(U *, U, U), gz_distance(U *, U, U);
extern U gz_crc(U *, U, U *);
U output[0x3008], finished;
static U dst[4], ref[4], table[258], input[256];
#define CANARY 0xa5a5a5a5u

static __attribute__((noinline)) U put(U p, U x, U bits, U reverse) {
    for (U j = 0; j < bits; ++j, ++p) {
        if (!(p & 31)) ref[p >> 5] = 0;
        ref[p >> 5] |= ((x >> (reverse ? bits - 1 - j : j)) & 1) << (p & 31);
    }
    return p;
}

static U symbol(U p, U s) {
    if (s < 144) return put(p, s + 48, 8, 1);
    if (s < 256) return put(p, s + 256, 9, 1);
    if (s < 280) return put(p, s - 256, 7, 1);
    return put(p, s - 88, 8, 1);
}

static __attribute__((noinline)) U test(U kind, U p, U x) {
    for (U j = 0; j < 4; ++j) dst[j] = ref[j] = CANARY;
    U n, end;
    if (kind == 0) {
        n = gz_symbol(dst, p, x);
        end = symbol(p, x);
    } else {
        U v = x - (kind == 1 ? 3 : 1), e = 0, group = v;
        while (group >= (kind == 1 ? 8u : 4u)) { group >>= 1; ++e; }
        if (kind == 1) {
            n = gz_length(dst, p, x);
            end = x == 258 ? symbol(p, 285) : put(symbol(p, 257 + e*4 + group), v, e, 0);
        } else {
            n = gz_distance(dst, p, x);
            end = put(put(p, e*2 + group, 5, 1), v, e, 0);
        }
    }
    if (end != n) return 0;
    for (U j = 0; j < 4; ++j) if (dst[j] != ref[j]) return 0;
    return 1;
}

static U step(U x) {
    for (U k = 0; k < 8; ++k) x = (x >> 1) ^ ((x & 1) ? 0xedb88320u : 0);
    return x;
}

void run(void) {
    for (U p = 32; p < 64; ++p) {
        for (U s = 0; s < 288; ++s) output[0] += test(0, p, s);
        for (U n = 3; n <= 258; ++n) output[1] += test(1, p, n);
    }
    for (U d = 1; d <= 32768; ++d) output[2] += test(2, 32 + (d & 31), d);
    for (U i = 0; i < 256; ++i) input[i] = i * 0x9e3779b9u;
    for (U alias = 0; alias <= 1; ++alias) {
        for (U j = 0; j < 80; ++j) {
            U n = j < 64 ? j : 1024 - (j - 64);
            for (U i = 0; i < 258; ++i) table[i] = CANARY;
            U got = gz_crc(alias ? table + 1 : input, n, table + 1);
            U ok = table[0] == CANARY && table[257] == CANARY;
            for (U i = 0; i < 256; ++i) ok &= table[i+1] == step(i);
            U state = ~0u;
            for (U i = 0; i < n; ++i) {
                U w = alias ? step(i >> 2) : input[i >> 2];
                state = step(state ^ ((w >> ((i & 3)*8)) & 255));
            }
            output[3] += ok && got == ~state;
        }
    }
    *(volatile U *)&finished = 0x1234;
}
