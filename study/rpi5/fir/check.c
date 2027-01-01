#include <stdint.h>
#include <stdio.h>
#include <string.h>
typedef float vec __attribute__((vector_size(16)));

static float sum(vec v) {
    return (v[0] + v[1]) + (v[2] + v[3]);
}

__attribute__((noinline)) static void reduce(const float* x, const float* c, float* out, int n) {
    for (int j = 0; j < n; ++j) {
        vec a, b, w;
        memcpy(&a, x + 8 * j, 16);
        memcpy(&b, x + 8 * j + 4, 16);
        memcpy(&w, c + 4 * j, 16);
        vec even = __builtin_shufflevector(a, b, 0, 2, 4, 6);
        vec odd = __builtin_shufflevector(a, b, 1, 3, 5, 7);
        out[2 * j] = sum(even * w);
        out[2 * j + 1] = sum(odd * w);
    }
}

// Different trees, mixed vectors and an intervening read must stay distinct.
__attribute__((noinline)) static void other(const float* x, float* out, int n) {
    for (int j = 0; j < n; ++j) {
        vec a, b;
        memcpy(&a, x + 8 * j, 16);
        memcpy(&b, x + 8 * j + 4, 16);
        out[4 * j] = (a[0] + a[2]) + (a[1] + a[3]);
        out[4 * j + 1] = (a[0] + a[1]) + (b[2] + a[3]);
        out[4 * j + 2] = sum(a);
        float y = x[4 * j + 2];
        out[4 * j + 3] = sum(b) + y;
    }
}

// Both arrays are private, but samples and output may overlap between iterations.
__attribute__((noinline)) static void dots(const float* x, const float* c, float* out, int n) {
    for (int i = 0; i < n; i++) {
        if (c[i] < 0) continue;
        float a[4] = {0}, b[4] = {0};
        int64_t k = i;
        const float* w = c + 24 * (i % 5);
        for (int j = 0; j < 24; j += 4, k -= 4) {
            for (int q = 0; q < 4; q++) {
                a[q] += w[j + q] * x[2 * (k - q)];
                b[q] += w[j + q] * x[2 * (k - q) + 1];
            }
        }
        float* dst = out + 2 * i;
        dst[0] = (a[0] + a[1]) + (a[2] + a[3]);
        dst[1] = (b[0] + b[1]) + (b[2] + b[3]);
    }
}

int main(void) {
    float x[517], w[257], out[260];
    uint32_t r = 1927;
    for (int t = 0; t < 256; ++t) {
        for (int j = 0; j < 517; ++j) {
            r = 1664525u * r + 1013904223u;
            x[j] = ((int)(r >> 9) - 4194304) * 0x1p-22f;
            if (j < 257) w[j] = (j % 3 ? 0x1p-20f : 0x1p12f) * x[j];
        }
        x[0] = 0x1p26f;
        x[1] = 1;
        x[2] = -0x1p26f;
        x[3] = 3;
        x[4] = -0.0f;
        x[5] = 0.0f;
        x[6] = 0x1p-140f;
        reduce(x + (t & 3), w + (t & 1), out, 64);
        fwrite(out, sizeof(float), 128, stdout);
        dots(x + 46 + (t & 3), w + (t & 1), out, 64);
        fwrite(out, sizeof(float), 128, stdout);
        dots(x + 46, x + 256, x + 48, 64);
        other(x, x, 64);
        fwrite(x, sizeof(float), 256, stdout);
    }
    // Select each tap individually. Distinct signed I and Q values expose
    // both lane swaps and reversed tap pairs, including the last group.
    for (int j = 0; j < 256; ++j) {
        x[2 * j] = j + 1;
        x[2 * j + 1] = -2 * j - 1;
    }
    for (int tap = 0; tap < 24; ++tap) {
        memset(w, 0, sizeof w);
        for (int phase = 0; phase < 5; ++phase) w[24 * phase + tap] = 1;
        dots(x + 46, w, out, 64);
        for (int i = 0; i < 128; ++i)
            if (out[i] != x[46 + i - 2 * tap]) return 1;
    }
    return ferror(stdout);
}
