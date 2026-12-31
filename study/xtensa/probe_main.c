typedef unsigned U;
extern U span(U *, U, U, U), counted(U *, U, U, U);
U output[0x3008], finished;
static U words[201];
void run(void) {
    unsigned char *p = (unsigned char *)words;
    U passed = 0;
    for (U lane = 0; lane < 4; ++lane) {
        U a = 128 + lane, b = 3 - lane;
        for (U k = 0; k < 80; ++k)
            p[a+k] = p[b+k] = 29*k + lane;
        for (U stop = 0; stop < 80; ++stop) {
            p[b+stop] ^= 128;
            for (U n = 0; n < 80; ++n) {
                U cap = n < 73 ? n : 73;
                U same = stop < cap ? stop : cap;
                U answer = same < 4 ? 1 : same + 5;
                words[200] = 0;
                passed += span(words,a,b,a+n) == answer &&
                          counted(words,a,b,a+n) == answer &&
                          words[200] == same + (stop < cap);
            }
            p[b+stop] ^= 128;
        }
    }
    output[0] = passed;
    *(volatile U *)&finished = 0x1234;
}
