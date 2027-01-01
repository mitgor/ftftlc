#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

struct state {
    uint64_t hi[8], lo[8];
    uint32_t x[8], bits[8];
    uint64_t gap[4096], pos, hits, last;
};

__attribute__((noinline)) uint64_t update(struct state *s) {
    uint64_t mask = 0;
    for (int i = 0; i < 8; ++i) {
        uint64_t a = s->hi[i], b = s->lo[i];
        uint32_t carry = 0u - (uint32_t)(a >> 63);
        uint32_t x = ((s->x[i] ^ (carry & 0x714523u)) << 1) | ((a >> 7) & 1);
        uint64_t h = (a << 1) | (b >> 63);
        uint64_t l = (b << 1) | s->bits[i];
        s->x[i] = x ^ ((0u - (x >> 24)) & 0x123456u);
        s->hi[i] = h;
        s->lo[i] = l;
        mask |= (uint64_t)((0x81240035u >> (h >> 59)) & 1) << i;
    }
    // Field addresses exceed the scaled offset of a 64-bit load.
    s->pos += 8;
    if (mask) {
        s->hits += mask;
        s->last = s->pos ^ s->hits;
    }
    return mask;
}

__attribute__((noinline)) uint64_t overlap(uint64_t *a) {
    uint64_t mask = 0;
    for (int i = 0; i < 8; ++i) {
        uint64_t x = a[i] << 1;
        a[i+1] = x;
        mask |= (uint64_t)((0x81240035u >> (x >> 59)) & 1) << i;
    }
    return mask;
}

__attribute__((noinline)) uint64_t test(uint64_t word) {
    uint32_t index = (uint32_t)(word >> 58) - 16u;
    return (0x810000000031ull >> (index < 64 ? index : 63)) & 1;
}

// Exercise sign extension and truncation at both widths, including
// a wrapping byte counter. Unsigned arithmetic keeps overflow defined.
__attribute__((noinline)) uint32_t narrow(void) {
    uint32_t x = 0x71acbd04u;
    for (uint8_t i = 200; i != 52; ++i) {
        uint32_t a = (uint32_t)(int8_t)x;
        uint32_t b = (uint32_t)(int16_t)(x >> 7);
        uint32_t c = (uint16_t)(x >> 3);
        x = (x << 1) ^ (a + b + c + i);
    }
    return x;
}

__attribute__((noinline)) uint64_t dispatch(uint64_t word, uint64_t v) {
    for (unsigned i = 0; i < 9; ++i) {
        switch ((uint32_t)(word >> 58)) {
        case 0: case 1: case 2: v ^= word; break;
        case 3: case 4: v += word; break;
        case 6: case 7: case 8: v ^= word; break;
        case 9: v -= word; break;
        case 62: case 63: v += 2; break;
        default: v >>= 1; break;
        }
        word += v;
    }
    return v;
}

// No single shift by the word width is valid in C. Two legal shifts
// may still discard the entire word, including its last remaining bit.
__attribute__((noinline)) static uint64_t shifts(uint64_t x) {
    uint32_t y = (uint32_t)x;
    return ((x << 31) << 33) | ((x >> 33) >> 31) | ((y << 17) << 15) | ((y >> 15) >> 17);
}

int main(void) {
    if (shifts(UINT64_MAX) != 0) return 1;
    static struct state s;
    uint32_t folded = narrow();
    fwrite(&folded, sizeof folded, 1, stdout);
    uint64_t r = 123456789;
    for (int j = 0; j < 4096; ++j) {
        for (int i = 0; i < 8; ++i) {
            r = r * 6364136223846793005ull + 1;
            s.bits[i] = (uint32_t)(r >> 63);
            s.hi[i] ^= r;
            s.lo[i] ^= r >> 1;
        }
        uint64_t a[9] = {r};
        uint64_t res[] = {update(&s), overlap(a), test((uint64_t)j << 58)};
        fwrite(res, sizeof res, 1, stdout);
        uint64_t value = dispatch((uint64_t)j << 58, r);
        fwrite(&value, sizeof value, 1, stdout);
        fwrite(&s, offsetof(struct state, gap), 1, stdout);
        fwrite(&s.pos, sizeof s.pos, 1, stdout);
        fwrite(&s.hits, sizeof s.hits, 1, stdout);
        fwrite(&s.last, sizeof s.last, 1, stdout);
        fwrite(a, sizeof a, 1, stdout);
    }
    return ferror(stdout);
}
