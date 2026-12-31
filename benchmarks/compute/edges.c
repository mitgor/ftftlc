#define main unused_worker
#include "kernels.c"
#undef main

/* Unsigned bytes may alias the output words. Test both input planes. */
static U blocks(const Byte *data, U n, U *out) {
    for (U block = 0; block < n; ++block) {
        const Byte *a = data + block * 32, *b = a + 1024;
        U sum = 0;
        for (size_t i = 0; i < 32; ++i) sum += a[i] * b[i];
        out[block] = sum;
    }
    return n;
}

/* Neither a mutable bitmap nor a translation above 255 can use a byte table. */
static U bits[8] = {1, 2, 4, 8, 16, 32, 64, 128};
static U classify(const Byte *data, U n, U *out) {
    U used = 0;
    for (U i = 0; i < n; ++i) {
        U x = data[i];
        if (bits[x >> 5] & (1u << (x & 31))) out[used++] = i;
    }
    return used;
}

static U wide_hash(const Byte *data, U n, U *out) {
    uint64_t acc = 17;
    for (U i = 0; i < n; ++i) {
        U x = data[i];
        if (x - 200 <= 55) x += 100;
        acc = acc * 37 + x;
    }
    out[0] = (U)acc;
    out[1] = (U)(acc >> 32);
    return 2;
}

static Kernel volatile dot = blocks, hash = nginx_hash, escape = nginx_escape;
static Kernel volatile select_bits = classify, wide = wide_hash;
static Kernel volatile difference = sad;

/* Different prefix, bitmap and alphabet. No caller-supplied padding. */
static Byte mutable_digits[] = "fedcba9876543210";
#define EXPAND(name, digits, low_mask)                                     \
static U name(const Byte *src, U n, Byte *dst) {                           \
    static const U mask[8] = {0, 7, 0x80000000, 127, 3, 5, 6, 9};          \
    U pos = 0;                                                             \
    for (U i = 0; i < n; ++i) {                                            \
        U c = src[i];                                                      \
        if (mask[c >> 5] & (1u << (c & 31))) {                             \
            dst[pos++] = '~';                                              \
            dst[pos++] = digits[c >> 4];                                   \
            dst[pos++] = digits[c & low_mask];                             \
        } else dst[pos++] = (Byte)c;                                       \
    }                                                                      \
    return pos;                                                            \
}
static const Byte alphabet[] = "fedcba9876543210";
EXPAND(plain, alphabet, 15)
EXPAND(mutable, mutable_digits, 15)
EXPAND(other_mask, alphabet, 14)
#undef EXPAND
static U (*volatile expand[])(const Byte *, U, Byte *) = {plain, mutable, other_mask};

static int tails(void) {
    /* Compare the whole arena, including canaries. Exercise aliases in
       both directions, in-place expansion and disjoint unaligned spans. */
    static const U starts[] = {17, 68, 71, 72, 73, 83, 257};
    Byte *bytes = (Byte *)output;
    for (U mode = 0; mode < 3; ++mode) {
        mutable_digits[2] = (Byte)('Z' - mode);
        for (U n = 0; n <= 49; ++n) {
            for (U j = 0; j < sizeof starts / sizeof starts[0]; ++j) {
                for (U fn = 0; fn < 4; ++fn) {
                    for (U i = 0; i < 320; ++i) bytes[i] = 0xa5;
                    Byte *src = bytes + starts[j];
                    for (U i = 0; i < n; ++i)
                        src[i] = mode == 0 ? 'A' : mode == 1 ? ' ' : (Byte)(i * 13 + n);
                    U length = fn == 3 ? escape(src, n, output + 17) : expand[fn](src, n, bytes + 72);
                    if (fwrite(&length, 4, 1, stdout) != 1 || fwrite(bytes, 1, 320, stdout) != 320) return 7;
                }
            }
        }
    }
    return 0;
}

int main(void) {
    if (tails()) return 7;
    /* Check every tail, overlapping writes into future blocks of either
       plane, maximum differences, and an unaligned but disjoint input. */
    for (U n = 0; n <= 32; ++n) {
        static const U offsets[] = {66, 2114, 4098};
        for (U j = 0; j < 3; ++j) {
            Byte *bytes = (Byte *)output;
            for (U i = 0; i < 16640; ++i)
                bytes[i] = n == 32 ? (i > 8192 ? 255 : 0) : (Byte)(i * 13 + i / 17 + n);
            if (difference(bytes + 1, n, output + offsets[j]) != n ||
                fwrite(bytes, 1, 16640, stdout) != 16640) return 6;
        }
    }
    /* A store at word 32 or 288 would overlap block four of the
       first or second unsigned input plane respectively. */
    static const U positions[] = {8, 32, 264, 288, 520};
    for (U n = 0; n <= 17; ++n) {
        for (U j = 0; j < sizeof positions / sizeof positions[0]; ++j) {
            U pos = positions[j];
            Byte *bytes = (Byte *)output;
            for (U i = 0; i < 2304; ++i) bytes[i] = (Byte)(i * 13 + n);
            if (dot(bytes + 1, n, output + pos) != n || fwrite(bytes, 1, 2304, stdout) != 2304) return 1;
        }
    }
    U pos = 0;
    for (U n = 0; n < 5; ++n) {
        static const U lengths[] = {0, 1, 255, 31, 32};
        input[pos++] = (Byte)lengths[n];
        for (U i = 0; i < lengths[n]; ++i) input[pos++] = (Byte)(i + n - 2);
    }
    if (hash(input, 5, output + 1) != 10 || fwrite(output, 4, 12, stdout) != 12) return 2;
    for (U i = 0; i < 256; ++i) input[i] = (Byte)i;
    if (wide(input, 256, output) != 2 || fwrite(output, 4, 2, stdout) != 2) return 4;
    for (U j = 0; j < 2; ++j) {
        U count = select_bits(input, 256, output);
        if (count != 8 || fwrite(output, 4, count, stdout) != count) return 5;
        for (U i = 0; i < 8; ++i) bits[i] <<= 3;
    }
    for (U mode = 0; mode < 3; ++mode) {
        for (U i = 0; i < 8192; ++i) input[i] = mode == 0 ? (Byte)i : mode == 1 ? 'A' : 255;
        for (U n = 0; n <= 8192; n = n ? n * 2 : 1) {
            U words = escape(input, n, output);
            if (!words || words > 6145 || fwrite(output, 4, words + 1, stdout) != words + 1) return 3;
        }
    }
    return 0;
}
