#include "codec.c"
#include "kernels.c"
#include <unistd.h>

static void transfer(void *buf, U size, U sending) {
    char *p = buf;
    while (size) {
        long n = sending ? write(1, p, size) : read(0, p, size);
        if (n <= 0) _exit(70);
        p += n;
        size -= n;
    }
}

typedef U (*kernel)(U *, U, U *, U *);
static kernel volatile operations[] = {decimal, histogram, fir, heapsort, gz_encode, gz_decode};
static U input[4096], out[8192], coefficients[16], scratch[1024], packed[4][2048];

int main(void) {
    U config[2];
    transfer(config, sizeof config, 0);
    U op = config[0], n = config[1];
    if (op > 4 || n > 16384) return 1;
    transfer(input, sizeof input, 0);
    transfer(coefficients, sizeof coefficients, 0);
    for (;;) {
        U repeats, result = 0;
        transfer(&repeats, sizeof repeats, 0);
        if (!repeats) return 0;
        if (op == 4) {
            for (U j = 0; j < repeats; ++j) {
                for (U i = 0; i < 4; ++i) {
                    U size = operations[4](input + 1024 * i, 4096, packed[i], scratch);
                    if (size > 8192 || !operations[5](packed[i], size, out + 1024 * i, scratch))
                        return 2;
                    result += size;
                }
            }
        } else {
            for (U j = 0; j < repeats; ++j)
                result += operations[op](input, n, out, coefficients);
        }
        transfer(&result, sizeof result, 1);
        if (repeats == 1) {
            transfer(out, sizeof out, 1);
            if (op == 4) transfer(packed, sizeof packed, 1);
        }
    }
}
