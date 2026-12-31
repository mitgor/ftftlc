/* Exercise the same entry points outside the timed protocol. */
#include <stdio.h>
#include <string.h>
#include "../../benchmarks/suite/kernels.c"
#include "../../benchmarks/extended/operations.c"
#include "../../benchmarks/native10/fluid.c"

typedef U (*kernel)(U *, U, U *, U *);
static kernel volatile dispatch[] = {heapsort, varints, fluid};
static U input[4096], out[4096], expected[4096];
static U seed = 8723;
static U random_word(void) {
    seed = seed * 1664525u + 1013904223u;
    return seed ^ (seed >> 16);
}

static int check_sort(void) {
    for (U n = 0; n <= 260; ++n) {
        for (U mode = 0; mode < 6; ++mode) {
            for (U i = 0; i < n; ++i) {
                U v = mode == 0 ? i : mode == 1 ? n-i : mode == 2 ? 0 :
                    mode == 3 ? random_word()%7 : mode == 4 ? (i%2 ? ~0u : 0) : random_word();
                input[i] = v;
                v ^= 0x80000000u;
                U j = i;
                while (j && expected[j-1] > v) {
                    expected[j] = expected[j-1];
                    --j;
                }
                expected[j] = v;
            }
            out[n] = 1234567;
            if (dispatch[0](input,n,out,0) != n || memcmp(out,expected,4*n) || out[n] != 1234567)
                return 1;
        }
    }
    return 0;
}

static int check_codes(void) {
    unsigned char *p = (unsigned char *)input;
    U size = 0, values = 0;
    for (U len = 1; len <= 5; ++len) {
        for (U j = 0; j < 65; ++j) {
            U bits = len == 5 ? ~0u : (1u << (7*len))-1;
            U v = expected[values] = j == 0 ? bits : j == 1 ? 0 : random_word() & bits;
            for (U k = 1; k <= len; ++k) {
                p[size++] = (v & 127) | (k == len ? 0 : 128);
                v >>= 7;
                U count = values + (k == len);
                out[count] = 0x87654321;
                if (dispatch[1](input,size,out,0) != count || memcmp(out,expected,4*count) ||
                    out[count] != 0x87654321) return 2;
            }
            ++values;
        }
    }
    // A final incomplete five-byte group reaches the fallback without a
    // sixth shift (which would be undefined in the original C).
    memset(p+size, 0x80, 5);
    if (dispatch[1](input,size+5,out,0)!=values || memcmp(out,expected,4*values)) return 3;
    // In-place output changes subsequent input bytes. Reading beyond a
    // terminator early would return the wrong values here.
    for (U n=1; n<=32; ++n) {
        memset(input,0x01,sizeof input);
        memcpy(expected,input,sizeof input);
        for (U j=0; j<n; ++j) expected[j] = ((unsigned char*)expected)[j];
        if (dispatch[1](input,n,input,0)!=n || memcmp(input,expected,sizeof input)) return 4;
    }
    return 0;
}

static int check_flow(void) {
    FILE *f = fopen("flow.bin","wb");
    if (!f) return 5;
    float cells[2304];
    for (U trial=0; trial<18; ++trial) {
        for (U i=0; i<2304; ++i) {
            U d = i%9;
            float w = !d ? 4.f/9.f : d==1 || d==2 || d==5 || d==6 ? 1.f/9.f : 1.f/36.f;
            cells[i] = w * (1.f + (float)(random_word()&1023)/65536.f);
        }
        memcpy(input,cells,sizeof cells);
        out[2304] = 123456;
        if (dispatch[2](input,trial,out,0)!=2304 || out[2304]!=123456 ||
            fwrite(out,sizeof cells,1,f)!=1) return 6;
    }
    return fclose(f)!=0;
}

int main(void) {
    int failure = check_sort();
    if (!failure) failure = check_codes();
    if (!failure) failure = check_flow();
    if (!failure) puts("PASS: 1566 heaps, truncated and overlapping streams, 18 flow grids");
    return failure;
}
