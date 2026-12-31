typedef unsigned U;
extern U corpus[];
extern U composite(U *, U, U *, U *), structural(U *, U, U *, U *);
extern U varints(U *, U, U *, U *), lookup(U *, U, U *, U *);
U output[0x3008];
volatile U finished;

void run(void) {
    U *p = corpus, *out = output;
#define APPLY(fn) do { \
    U size = fn(p + 1, p[0], out + 1, p + 1); \
    out[0] = size; \
    out += size + 2; \
    p += 4097; \
} while (0)
    APPLY(composite);
    APPLY(structural);
    APPLY(varints);
    APPLY(lookup);
    finished = 0x1234;
}
