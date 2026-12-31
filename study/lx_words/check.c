/* Reference operations use volatile memory, compiled by Xtensa GCC. */
typedef unsigned U;
typedef U (*kernel)(U *, U, U *, U *);
extern U fir(U *, U, U *, U *), histogram(U *, U, U *, U *), heapsort(U *, U, U *, U *);
extern U dot4(U *, U, U *, U *), dot8(U *, U, U *, U *), dot12(U *, U, U *, U *);
extern U dot16(U *, U, U *, U *), large(U *, U, U *, U *), bins(U *, U, U *, U *);
static kernel fn[] = {fir, dot4, dot8, dot12, dot16, large, histogram, bins, heapsort};
static const U taps[] = {16,4,8,12,16,16}, bias[] = {128,0,1,-1,-2048,2048}, shift[] = {8,0,16,31,7,9};
static U data[768], seed = 960;
static volatile U ref[768];
U output[0x3008];
volatile U finished;

static int check(U op, U n, U x, U y, U w, U pattern) {
    for (U i = 0; i < 768; ++i) {
        seed = seed * 1664525u + 1013904223u;
        ref[i] = data[i] = pattern == 0 ? seed : pattern == 1 ? 0 : pattern == 2 ? ~0u : i;
    }
    if (op < 6) {
        for (U i = 0; i < n; ++i) {
            U sum = bias[op];
            for (U j = 0; j < taps[op]; ++j) sum += ref[x+i+j]*ref[w+j];
            ref[y+i] = sum >> shift[op];
        }
    } else if (op < 8) {
        if (op == 6) for (U j = 0; j < 256; ++j) ref[y+j] = 0;
        for (U i = 0; i < n; ++i) {
            U v = ref[x+i];
            for (U j = 0; j < 4; ++j) {
                ++ref[y+(v & 255)];
                v >>= 8;
            }
        }
    } else {
        for (U i = 0; i < n; ++i) {
            U v = ref[x+i] ^ 0x80000000u, j = i;
            while (j && ref[y+j-1] > v) {
                ref[y+j] = ref[y+j-1];
                --j;
            }
            ref[y+j] = v;
        }
    }
    U result = fn[op](data+x, n, data+y, data+w);
    if (result != (op == 6 ? 256 : n)) return 0;
    for (U i = 0; i < 768; ++i)
        if (data[i] != ref[i]) {
            output[4] = i;
            output[5] = data[i];
            output[6] = ref[i];
            return 0;
        }
    ++output[0];
    return 1;
}

void run(void) {
    U op, n, j;
    for (op = 0; op < 9; ++op)
        for (n = 0; n <= 65; ++n) {
            if (op < 6) {
                U dest[] = {450,64,65,63,256,255,257,64+n+taps[op]-1,64+n+taps[op]-2};
                for (j = 0; j < 9; ++j)
                    if (!check(op,n,64,dest[j],256,0)) goto fail;
            } else if (op < 8) {
                static const U src[] = {0,255,256,257,511,512};
                for (j = 0; j < 24; ++j)
                    if (!check(op,n,src[j%6],256,0,j/6)) goto fail;
            } else {
                for (j = 0; j < 4; ++j)
                    if (!check(op,n,0,320,0,j)) goto fail;
            }
        }
    finished = 0x1234;
    return;
fail:
    output[1] = op;
    output[2] = n;
    output[3] = j;
    finished = 0x1234;
}
