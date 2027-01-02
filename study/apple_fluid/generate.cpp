#include <cstdio>
#include <cstdint>
using Byte = unsigned char;
using UInt32 = uint32_t;
#define Z7_FORCE_INLINE inline
struct CMidAlignedBuffer {
    Byte buf[(1 << 20) + (1 << 16)];
    size_t Size() const { return sizeof buf; }
    operator Byte *() { return buf; }
};
#include "generator.inc"
int main() {
    static CBenchRandomGenerator g;
    g.GenerateLz(32, 0);
    return fwrite(g.buf, 1, g.Size(), stdout) != g.Size();
}
