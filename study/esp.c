typedef unsigned U;
extern U corpus[4][1024];
extern U gz_encode(U*,U,U*,U*);
extern U gz_decode(U*,U,U*,U*);
static U scratch[1024];
struct result { U size, ok, packed[2048], recovered[1024]; };
struct result output[4];
volatile U finished;
void run(void) {
    for (U j = 0; j < 4; ++j) {
        struct result *r = output + j;
        r->size = gz_encode(corpus[j],4096,r->packed,scratch);
        r->ok = gz_decode(r->packed,r->size,r->recovered,scratch);
    }
    finished = 0x1234;
}
