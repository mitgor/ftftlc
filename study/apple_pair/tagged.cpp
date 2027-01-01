// MIT License, see LICENSE
// On Apple Silicon the input and destination may have different top bytes
// and still overlap. Check both ends of a row and unaligned inputs.
#define main unused_worker
#include "../../benchmarks/compute/kernels.cpp"
#undef main

static Kernel volatile filter = sobel;
static volatile U pitch = 64;
static U storage[11000];

int main() {
    static const U offsets[] = {0, 1, 123, 124, 125, 139, 140, 155, 156, 171, 172, 173, 1200};
    for (U offset : offsets) {
        for (U misalign = 0; misalign < 4; ++misalign) {
            Byte* arena = reinterpret_cast<Byte*>(storage);
            for (U i = 0; i < sizeof storage; ++i) arena[i] = (Byte)(i * 193 + i / 7 + offset);
            const Byte* src = arena + 496 + misalign;
#ifdef TAG_INPUT
            src = reinterpret_cast<const Byte*>(reinterpret_cast<uintptr_t>(src) | (0x25ULL << 56));
#endif
            if (filter(src, pitch, storage + offset) != 7688) return 1;
            if (fwrite(arena, 1, sizeof storage, stdout) != sizeof storage) return 2;
        }
    }
}
