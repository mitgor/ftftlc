// MIT License, see LICENSE
// Differential checks against the same source compiled by GCC at -O0.
#include <stdio.h>
#include "../../benchmarks/suite/kernels.c"
#include "../../benchmarks/extended/operations.c"
#include "../../benchmarks/native10/fluid.c"

static U short_filter(U *p, U n, U *out, U *w) {
    for (U i = 0; i < n; ++i) {
        U sum = 0;
        for (U j = 0; j < 8; ++j) sum += p[i + j] * w[j];
        out[i] = sum;
    }
    return n;
}

typedef U (*kernel)(U *, U, U *, U *);
static kernel volatile filters[] = {short_filter, fir};
static kernel volatile decode = varints, channel = fluid;
static U accumulate(U *input, U n, U *out, U *unused) {
    for (U i = 0; i < n; ++i) {
        U v = input[i];
        ++out[v & 255];
        ++out[(v >> 8) & 255];
        ++out[(v >> 16) & 255];
        ++out[v >> 24];
    }
    return 256;
}
static kernel volatile add_bytes = accumulate;
static kernel volatile count_bytes = histogram, long_probe = lookup;
static kernel volatile blend = composite;

// All three start in a 32-slot table. Only the first can compute
// successive offsets directly from the original five-bit index.
#define PROBE(name, mask)                                              \
    static U name(U *p, U n, U *out, U *unused) {                      \
        for (U i = 0; i < n; ++i) {                                   \
            U key = p[64 + i], slot = (key * 2654435761u) >> 27;      \
            while (p[2 * slot] && p[2 * slot] != key)                 \
                slot = (slot + 1) & mask;                             \
            out[i] = p[2 * slot + 1];                                 \
        }                                                             \
        return n;                                                     \
    }

PROBE(full, 31)
PROBE(narrow, 7)
PROBE(sparse, 23)
static kernel volatile probes[] = {full, narrow, sparse};
static U seed = 193, src[2304], out[2305];
static U random_word(void) {
    seed = seed * 1664525u + 1013904223u;
    return seed;
}

static int emit(U n) {
    return n > 2304 || out[n] != 0xdecafbad || fwrite(out, sizeof(U), n, stdout) != n;
}

int main(void) {
    // All bits may participate in wraparound. Mutate each reflected
    // coefficient in turn to exercise the general vector path as well.
    for (U which = 0; which < 2; ++which) {
        U taps = which ? 16 : 8, weights[16];
        for (U n = 0; n <= 97; ++n) {
            for (U i = 0; i < n + taps - 1; ++i) src[i] = random_word();
            for (U i = 0; i < taps / 2; ++i) weights[i] = weights[taps - 1 - i] = random_word();
            for (U k = 0; k <= taps / 2; ++k) {
                if (k) weights[k - 1] ^= 1;
                out[n] = 0xdecafbad;
                if (filters[which](src, n, out, weights) != n || emit(n)) return 1;
                if (k) weights[k - 1] ^= 1;
            }
        }
    }

    // End the input at every possible byte, including incomplete values
    // and a five-byte value with no terminator at the very end.
    unsigned char *p = (unsigned char *)src;
    U size = 0;
    for (U i = 0; i < 80; ++i) {
        for (U j = 0; j <= i % 5; ++j)
            p[size++] = (random_word() >> 25) | (j < i % 5 ? 128 : 0);
    }
    for (U j = 0; j < 5; ++j) p[size++] = 255;
    for (U n = 0; n <= size; ++n) {
        U count = 0;
        for (U i = 0; i < n; ++i) count += p[i] < 128;
        out[count] = 0xdecafbad;
        if (decode(src, n, out, NULL) != count || emit(count)) return 2;
    }

    // Compare every float bit, including both boundary rows, after
    // even and odd numbers of plane exchanges.
    float lattice_input[2304];
    for (U t = 0; t <= 12; ++t) {
        for (U i = 0; i < 2304; ++i) {
            U lane = i % 9;
            U weight = !lane ? 16 : lane == 1 || lane == 2 || lane == 5 || lane == 6 ? 4 : 1;
            lattice_input[i] = weight * (1.f + (random_word() >> 24) / 8192.f) / 36.f;
        }
        memcpy(src, lattice_input, sizeof src);
        out[2304] = 0xdecafbad;
        if (channel(src, t, out, NULL) != 2304 || emit(2304)) return 3;
    }

    // A single empty record forces up to 1,023 retries, covering the
    // back edge of the unrolled lookup and wrap around the table.
    for (U j = 0; j < 1024; ++j) {
        src[2 * j] = j == 17 ? 0 : 1;
        src[2 * j + 1] = 100 + j;
    }
    for (U i = 0; i < 256; ++i) src[2048 + i] = i + 2;
    out[256] = 0xdecafbad;
    if (long_probe(src, 256, out, NULL) != 256 || emit(256)) return 10;

    src[2 * 17] = 1;
    // Exercise both sides of the range guard and the back edge,
    // with an exact hit or an empty slot ending the chain.
    const U retries = 46;
    for (U start = 1022 - retries; start <= 1024 - retries; ++start) {
        U key = 2;
        while ((key * 2654435761u >> 22) != start) ++key;
        for (U i = 0; i < 65; ++i) src[2048 + i] = key;
        for (U steps = retries - 1; steps <= 2 * retries + 1; ++steps) {
            U last = 2 * ((start + steps) & 1023);
            for (U hit = 0; hit < 2; ++hit) {
                src[last] = hit ? key : 0;
                for (U n = 31; n <= 65; ++n) {
                    out[n] = 0xdecafbad;
                    if (long_probe(src, n, out, NULL) != n || emit(n)) return 13;
                    for (U i = 0; i < n; ++i)
                        if (out[i] != src[last + 1]) return 13;
                }
            }
            src[last] = 1;
        }
    }

    // Each masked retry can terminate before or after wrapping.
    for (U start = 1019; start < 1024; ++start) {
        U key = 2;
        while ((key * 2654435761u >> 22) != start) ++key;
        for (U i = 0; i < 64; ++i) src[2048 + i] = key;
        for (U steps = 1; steps <= 12; ++steps) {
            U last = 2 * ((start + steps) & 1023);
            for (U hit = 0; hit < 2; ++hit) {
                src[last] = hit ? key : 0;
                for (U n = 32; n <= 64; n += 32) {
                    out[n] = 0xdecafbad;
                    if (long_probe(src, n, out, NULL) != n || emit(n)) return 21;
                    for (U i = 0; i < n; ++i)
                        if (out[i] != src[last + 1]) return 21;
                }
            }
            src[last] = 1;
        }
    }

    // Forward overlap makes the next cache line of query keys depend
    // on earlier results. Also cover exact alias, backward overlap and
    // output inside the table, which must not move any record read.
    for (U i = 0; i < 1024; ++i) {
        src[2 * i] = 0;
        src[2 * i + 1] = 100 + i;
    }
    const U dest[] = {2047, 2048, 2049, 2051, 2052, 2053, 2054, 2055, 2056, 2057, 2063, 2064, 2065, 2079, 2080};
    for (U j = 0; j < sizeof dest / sizeof dest[0]; ++j) {
        for (U n = 30; n <= 97; ++n) {
            for (U i = 2047; i < 2178; ++i) src[i] = random_word();
            if (long_probe(src, n, src + dest[j], NULL) != n ||
                fwrite(src + 2047, sizeof(U), 131, stdout) != 131) return 14;
        }
    }
    for (U i = 0; i < 96; ++i) src[2048 + i] = 0;
    if (long_probe(src, 96, src, NULL) != 96 || fwrite(src, sizeof(U), 96, stdout) != 96) return 15;

    // Include empty keys, hits and collisions on smaller tables.
    for (U i = 0; i < 32; ++i) {
        src[2 * i] = i % 16 ? 1 : 0;
        src[2 * i + 1] = 100 + i;
    }
    for (U i = 0; i < 256; ++i) src[64 + i] = i;
    for (U i = 0; i < 3; ++i) {
        out[256] = 0xdecafbad;
        if (probes[i](src, 256, out, NULL) != 256 || emit(256)) return 4;
    }

    // Move the empty slot through all possible positions.
    for (U empty = 0; empty < 32; ++empty) {
        for (U j = 0; j < 32; ++j) src[2 * j] = j == empty ? 0 : 1;
        out[256] = 0xdecafbad;
        if (probes[0](src, 256, out, NULL) != 256 || emit(256)) return 9;
    }

    // A query can alias a preceding result. The next iteration must
    // see that store, even when the probe sequence crosses slot zero.
    for (U n = 0; n <= 256; ++n) {
        for (U i = 0; i <= n; ++i) src[64 + i] = random_word();
        if (probes[0](src, n, src + 65, NULL) != n || fwrite(src + 64, sizeof(U), n + 1, stdout) != n + 1) return 8;
    }

    // Exercise all remainders across the 32, 128 and 512 word cutoffs.
    // Switch distributions after the sample, including two prefixes
    // whose halves differ only in low bits of corresponding bytes.
    for (U mode = 0; mode < 6; ++mode) {
        for (U i = 0; i < 576; ++i) {
            U dense = mode >= 4 || (i < 4 ? mode & 1 : mode >> 1);
            src[i] = dense ? 0xfefefefe : (i < 4 ? 0x01020304u * (i + 1) * 31 : random_word());
        }
        if (mode >= 4) src[2] ^= mode == 4 ? 0x01010101u : 0x07070707u;
        for (U n = 0; n <= 576; ++n) {
            out[256] = 0xdecafbad;
            if (count_bytes(src, n, out, NULL) != 256 || emit(256)) return 5;
            if (mode == 3 && out[254] != 4 * n) return 5;
        }
    }

    // Exercise all aligned ranges from two to sixteen bins with counters near
    // wraparound. Flip one high bit at each byte of a complete prefix
    // and its scalar tail. A failed validation must leave no updates.
    for (U width = 2; width <= 16; width *= 2) {
        for (U base = 0; base < 256; base += width) {
            U n = 64 + (base / width) % 32;
            U pattern = width == 2 ? 0x01010000u : width == 4 ? 0x03020100u : 0x07020500u;
            for (U i = 0; i < n; ++i)
                src[i] = 0x01010101u * (base + (i & (width - 1))) ^ pattern;
            // The first two 64-bit words must differ to select the
            // narrow-range counter instead of the repeated-word path.
            if (width == 2) src[2] ^= 1;
            for (U k = 0; k <= 4 * n; ++k) {
                U flip = width << (8 * (k % 4));
                if (k < 4 * n) src[k / 4] ^= flip;
                for (U i = 0; i < 256; ++i) out[i] = 0xfffffff0u + (i & 7);
                out[256] = 0xdecafbad;
                if (add_bytes(src, n, out, NULL) != 256 || emit(256)) return 12;
                if (k < 4 * n) src[k / 4] ^= flip;
            }
        }
    }

    // After the first complete batch, include one to seven extra
    // vectors and each possible scalar suffix. Put a bad byte at the
    // last vector boundary or just past it, with both arrays shifted.
    for (U width = 4; width <= 16; width *= 2) {
        for (U n = 36; n < 64; ++n) {
            U end = n & ~3u;
            for (U bad = end - 1; bad <= end; ++bad) {
                for (U i = 0; i < n; ++i)
                    src[1 + i] = 0x01010101u * (240 + (i == 2 ? width - 1 : i % width));
                if (bad < n) src[1 + bad] ^= width;
                out[0] = out[257] = 0xdecafbad;
                for (U i = 1; i <= 256; ++i) out[i] = 0xfffffff0u;
                if (add_bytes(src + 1, n, out + 1, NULL) != 256 || out[0] != 0xdecafbad || emit(257)) return 19;
            }
        }
    }

    // A repeated byte coalesces eight updates. Include wraparound
    // and a different last scalar word after the complete batches.
    for (U byte = 0; byte < 256; ++byte) {
        for (U i = 0; i < 97; ++i) src[i] = 0x01010101u * byte;
        src[96] ^= 0x80808080u;
        for (U n = 32; n <= 97; n += 65) {
            for (U i = 0; i < 256; ++i) out[i] = 0xffffffc0u + (i & 31);
            out[256] = 0xdecafbad;
            if (add_bytes(src, n, out, NULL) != 256 || emit(256)) return 17;
        }
    }

    // Exercise every high bit in every lane of a later batch.
    // The XOR check must see the mismatch even when the last batch
    // is valid. Restart from the original counters on failure.
    for (U i = 0; i < 96; ++i) src[i] = 0xfefeffffu ^ ((i & 2) << 15);
    for (U k = 128; k < 256; ++k)
        for (U bit = 1; bit < 8; ++bit) {
            U flip = 1u << (8 * (k % 4) + bit);
            src[k / 4] ^= flip;
            for (U i = 0; i < 256; ++i) out[i] = i;
            out[256] = 0xdecafbad;
            if (add_bytes(src, 96, out, NULL) != 256 || emit(256)) return 18;
            src[k / 4] ^= flip;
        }

    // Unequal populations, including the two halves of each paired
    // bin counter. Change a byte outside the sample in the middle,
    // the last complete vector or the scalar tail.
    for (U width = 4; width <= 16; width *= 2) {
        for (U base = 0; base < 256; base += width) {
            for (U n = 512; n < 516; ++n) {
                U mask = 0x01010101u * (width - 1);
                for (U i = 0; i < n; ++i)
                    src[i] = 0x01010101u * base + (random_word() & mask);
                src[0] = 0x01010101u * base + 0x03020100u + ((width - 4) << 24);
                src[2] = src[0] ^ 1;
                U positions[] = {0, 257, (n & ~3u) - 1, n - 1};
                for (U k = 0; k < 4; ++k) {
                    U flip = k ? width << (8 * (base / width % 4)) : 0;
                    src[positions[k]] ^= flip;
                    out[256] = 0xdecafbad;
                    if (count_bytes(src, n, out, NULL) != 256 || emit(256)) return 20;
                    src[positions[k]] ^= flip;
                }
            }
        }
    }

    // Shift both arrays one word and guard both ends of the output.
    for (U width = 4; width <= 16; width *= 2) {
        for (U n = 32; n <= 67; ++n) {
            for (U i = 1; i <= n; ++i) src[i] = 0x01010101u * (i % width);
            out[0] = out[257] = 0xdecafbad;
            if (count_bytes(src + 1, n, out + 1, NULL) != 256 ||
                out[0] != 0xdecafbad || emit(257)) return 16;
        }
    }

    // Repeat a non-uniform eight-byte word with duplicate bins. Break
    // the pattern at each possible input word, including the last full
    // batch and scalar remainder. A mismatch must restart before stores.
    for (U n = 32; n <= 543; n += 73) {
        for (U i = 0; i < n; ++i) src[i] = i & 1 ? 0x0202ff00u : 0x8002ff02u;
        for (U k = 0; k <= n; ++k) {
            U flip = 1u << (k % 32);
            if (k < n) src[k] ^= flip;
            out[256] = 0xdecafbad;
            if (count_bytes(src, n, out, NULL) != 256 || emit(256)) return 11;
            if (k < n) src[k] ^= flip;
        }
    }

    // Enumerate all 256^3 combinations of alpha and two channel values.
    // The green channel reverses the weights and blue stays saturated.
    out[256] = 0xdecafbad;
    for (U a = 0; a < 256; ++a) {
        for (U x = 0; x < 256; ++x) {
            for (U y = 0; y < 256; ++y) {
                src[y] = (a << 24) | 0xff0000 | (y << 8) | x;
                src[256 + y] = 0xff0000 | (x << 8) | y;
            }
            if (blend(src, 256, out, NULL) != 256 || out[256] != 0xdecafbad) return 6;
            for (U y = 0; y < 256; ++y) {
                U red = (a * x + (255 - a) * y + 127) / 255;
                U green = (a * y + (255 - a) * x + 127) / 255;
                if (out[y] != (0xffff0000 | (green << 8) | red)) return 7;
            }
        }
    }
    return 0;
}
