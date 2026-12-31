// Exercise the actual C++ kernels, including the guarded scalar paths.
#define main unused_worker
#include "kernels.cpp"
#undef main

// This shape has two outputs but its intermediates can exceed signed halfwords.
static U large_weights(const Byte *data, U k, U *out) {
    for (U x = 1; x < 63; ++x) {
        int a = 128 * data[x + 1] + data[x - 1];
        int b = 256 * data[x] - data[x - 1];
        out[k++] = static_cast<U>(a);
        out[k++] = static_cast<U>(b);
    }
    return k;
}

static Kernel volatile dot = q8, gradient = sobel, large = large_weights;

int main() {
    static U storage[10000];
    // A premature four-result store would replace bytes needed by the
    // next quartet. Cover both planes and a disjoint, unaligned input.
    static const U offsets[] = {32, 33, 2080, 2081, 4098};
    static const U lengths[] = {3, 4, 7, 8, 9, 15, 16, 17, 31, 32, 33, 255, 256, 257};
    for (U offset : offsets) {
        for (U n : lengths) {
            Byte *bytes = reinterpret_cast<Byte *>(storage);
            for (U i = 0; i < 17424; ++i)
                bytes[i] = (i / 32 + n) % 3 ? (Byte)(i * 13 + n) : (i < 8192 ? 128 : 127);
            if (dot(bytes + 1, n, storage + offset) != (n > 256 ? 0u : n) ||
                fwrite(bytes, 1, 17424, stdout) != 17424) return 4;
        }
    }
    for (U i = 0; i < 64; ++i) input[i] = 255;
    if (large(input, 1, output) != 125 || fwrite(output, 4, 126, stdout) != 126) return 3;
    for (U offset = 0; offset < 4; ++offset) {
        for (U n = 0; n <= (offset ? 255u : 256u); ++n) {
            for (U i = 0; i < sizeof input; ++i) input[i] = (Byte)(i * 73 + i / 7);
            U count = dot(input + offset, n, output);
            if (count != n || fwrite(output, 4, 257, stdout) != 257) return 1;
        }
        for (U where = 0; where < 4; ++where) {
            // Write over a future pixel, the next row, the bottom row or outside the image.
            static const U dest[] = {2, 20, 33, 1026};
            Byte *bytes = reinterpret_cast<Byte *>(storage);
            for (U i = 0; i < sizeof storage; ++i)
                bytes[i] = offset == 0 ? (Byte)(i * 29 + i / 5) : (Byte)((i >> offset) & 1 ? 255 : 0);
            U count = gradient(bytes + offset, 64, storage + dest[where]);
            if (count != 7688 || fwrite(storage, 1, sizeof storage, stdout) != sizeof storage) return 2;
        }
    }
    return 0;
}
