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

/* Variable start, maximum grouped factor and nonzero seed.
   The second loop also exposes its last translated byte at the exit. */
#define REDUCE(name, extra)                                                \
static U name(const Byte *data, U n, U *out) {                             \
    uint64_t h = UINT64_MAX - n;                                           \
    U x = 777;                                                             \
    for (U i = data[0] & 7; i < n; ++i) {                                 \
        x = data[i];                                                       \
        if (x - 1 <= 30) x += 17;                                          \
        h = h * 255 + x;                                                   \
    }                                                                      \
    out[0] = (U)h;                                                         \
    out[1] = (U)(h >> 32);                                                 \
    out[2] = extra;                                                        \
    return 3;                                                              \
}
REDUCE(seeded, n)
REDUCE(last_byte, x)
#undef REDUCE
static Kernel volatile reductions[] = {seeded, last_byte};

static int hash_edges(void) {
    for (U len = 0; len < 256; ++len) {
        for (U offset = 0; offset < 4; ++offset) {
            Byte *src = input + offset;
            src[0] = (Byte)len;
            for (U i = 0; i < len; ++i) src[i + 1] = (Byte)(i * 13 + len + offset);
            src[len + 1] = 0;
            src[len + 2] = 1;
            src[len + 3] = 'Z';
            if (hash(src, 3, output) != 6 || fwrite(output, 4, 6, stdout) != 6) return 1;
            for (U j = 0; j < 2; ++j)
                if (reductions[j](src, len + 3, output) != 3 || fwrite(output, 4, 3, stdout) != 3) return 1;
        }
    }

    /* A field that ends exactly at the input limit, then two invalid batches. */
    for (U i = 0; i < sizeof input; ++i) input[i] = 255;
    if (hash(input, 64, output) != 128 || fwrite(output, 4, 128, stdout) != 128) return 1;
    if (hash(input, 65, output) || hash(input, 513, output)) return 1;
    input[0] = 254;
    if (hash(input, 65, output)) return 1;

    /* The first result overwrites the next length. A later field must
       observe those stores even if the new length is larger. */
    Byte *bytes = (Byte *)output;
    for (U len = 5; len <= 12; ++len) {
        for (U i = 0; i < 288; ++i) bytes[i] = (Byte)(i * 7);
        Byte *src = bytes + 15 - len;
        src[0] = (Byte)len;
        if (hash(src, 2, output + 4) != 4 || fwrite(bytes, 1, 288, stdout) != 288) return 1;
    }
    return 0;
}

/* Distinct data in every 16-byte chunk exposes a swapped input pair.
   One bit flip per block gives a known answer for every byte position,
   including three results that must be produced by the tail. */
static int sad_positions(void) {
    for (U i = 0; i < 8192; ++i)
        input[i] = input[8192 + i] = (Byte)(i * 13 + i / 256);
    for (U pos = 0; pos < 256; ++pos) {
        for (U k = 0; k < 7; ++k)
            input[8192 + k * 256 + pos] ^= (Byte)(1u << k);
        if (difference(input, 7, output) != 7) return 1;
        for (U k = 0; k < 7; ++k) {
            if (output[k] != (1u << k)) return 1;
            input[8192 + k * 256 + pos] ^= (Byte)(1u << k);
        }
    }
    return 0;
}

#ifdef TEST_GUARD_PAGES
#include <sys/mman.h>
#include <unistd.h>

/* Exactly one field at either edge of the only accessible page. */
static int page_edges(void) {
    size_t page = getpagesize();
    Byte *arena = mmap(NULL, 3 * page, PROT_NONE, MAP_ANON | MAP_PRIVATE, -1, 0);
    if (arena == MAP_FAILED || mprotect(arena + page, page, PROT_READ | PROT_WRITE)) return 1;
    for (U n = 0; n < 256; ++n) {
        for (U side = 0; side < 2; ++side) {
            Byte *src = side ? arena + 2 * page - 1 - n : arena + page;
            src[0] = (Byte)n;
            for (U k = 0; k < n; ++k) src[1 + k] = (Byte)(n * 17 + k);
            if (hash(src, 1, output) != 2 || fwrite(output, 4, 2, stdout) != 2) return 2;
        }
    }
    /* Put the last load pair of the second SAD plane at the page end. */
    if (page >= sizeof input) {
        Byte *src = arena + 2 * page - sizeof input;
        for (U i = 0; i < sizeof input; ++i) src[i] = (Byte)(i * 31 + i / 79);
        if (difference(src, 32, output) != 32 || fwrite(output, 4, 32, stdout) != 32) return 3;
    }
    return munmap(arena, 3 * page) != 0;
}
#endif

int main(void) {
#ifdef TEST_GUARD_PAGES
    if (page_edges()) return 9;
#endif
    if (hash_edges()) return 8;
    if (sad_positions()) return 10;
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
