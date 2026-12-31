/* D2Q9 two-relaxation-time lattice Boltzmann. Periodic in x, halfway
   bounce-back at y walls. Input and output are node-major binary32. */
#include <string.h>
static float lattice[2][16 * 16 * 9];
static const int dx[9] = {0, 1, 0, 1, -1, -1, 0, -1, 1};
static const int dy[9] = {0, 0, 1, 1, 1, 0, -1, -1, -1};

unsigned fluid(unsigned *input, unsigned steps, unsigned *out, unsigned *unused) {
    memcpy(lattice[0], input, sizeof lattice[0]);
    for (unsigned t = 0; t < steps; ++t) {
        float *next = lattice[1 - (t & 1)];
        for (int y = 0; y < 16; ++y) {
            for (int x = 0; x < 16; ++x) {
                int i = 9 * (16 * y + x);
                const float *f = &lattice[t & 1][i];
                float rho = f[0];
                for (int j = 1; j <= 8; ++j) rho += f[j];
                float u = (f[1] - f[5] + f[3] - f[7] - f[4] + f[8]) / rho;
                float v = (f[2] - f[6] + f[3] - f[7] + f[4] - f[8]) / rho;
                float base = 1.f - 1.5f * (u*u + v*v);
                next[i] = f[0] - 1.25f * (f[0] - (4.f/9.f) * rho * base);
                for (int j = 1; j <= 4; ++j) {
                    int a = dx[j], b = dy[j];
                    float w = (j <= 2 ? 1.f/9.f : 1.f/36.f) * rho;
                    float dot = a * u + b * v;
                    float even = 1.25f * (0.5f * (f[j] + f[j+4]) - w * (base + 4.5f * dot * dot));
                    float odd = (8.f/9.f) * (0.5f * (f[j] - f[j+4]) - 3.f * w * dot);
                    int p = y+b >= 16 ? i+j+4 : 9*(16*(y+b) + ((x+a+16)&15)) + j;
                    int q = y-b < 0 ? i+j : 9*(16*(y-b) + ((x-a+16)&15)) + j+4;
                    next[p] = f[j] - even - odd;
                    next[q] = f[j+4] - even + odd;
                }
            }
        }
    }
    memcpy(out, lattice[steps & 1], sizeof lattice[0]);
    return 16 * 16 * 9;
}
