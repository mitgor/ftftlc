/* QEMU startup code supplies four input blocks with 16 trailing coefficients. */
typedef unsigned U;
extern U corpus[];
extern U decimal(U *, U, U *, U *), histogram(U *, U, U *, U *);
extern U fir(U *, U, U *, U *), heapsort(U *, U, U *, U *);
U output[0x3008];
volatile U finished;

void run(void) {
    U *p = corpus;
    U *out = output;
#define APPLY(fn) do { \
    U size = fn(p + 1, p[0], out + 1, p + 4097); \
    out[0] = size; \
    out += size + 2; \
    p += 4113; \
} while (0)
    APPLY(decimal);
    APPLY(histogram);
    APPLY(fir);
    APPLY(heapsort);
    finished = 0x1234;
}
