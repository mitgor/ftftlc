/* Identical translation unit for every compiler. No changes inside codec.c. */
#include "codec.c"
#include <time.h>
#include <unistd.h>

typedef unsigned (*operation)(unsigned *, unsigned, unsigned *, unsigned *);
static operation volatile enc = gz_encode, dec = gz_decode;
static unsigned input[4][1024], packed[4][2048], scratch[1024], restored[1024];
static unsigned sizes[4];

static unsigned long long now(void) {
    struct timespec t;
    if (clock_gettime(CLOCK_MONOTONIC, &t))
        return 0;
    return t.tv_sec * 1000000000ull + t.tv_nsec;
}
static void receive(void *dst, unsigned bytes) {
    unsigned char *p = dst;
    while (bytes) {
        long n = read(0, p, bytes);
        if (n <= 0)
            _exit(70);
        p += n;
        bytes -= n;
    }
}
static void send_bytes(const void *src, unsigned bytes) {
    const unsigned char *p = src;
    while (bytes) {
        long n = write(1, p, bytes);
        if (n <= 0)
            _exit(71);
        p += n;
        bytes -= n;
    }
}
int main(void) {
    receive(input, sizeof(input));
    for (unsigned j = 0; j < 4; ++j) {
        sizes[j] = enc(input[j], 4096, packed[j], scratch);
        if (sizes[j] > 8192 || sizes[j] < 20)
            return 1;
        send_bytes(&sizes[j], 4);
        send_bytes(packed[j], sizes[j]);
        if (!dec(packed[j], sizes[j], restored, scratch))
            return 2;
        for (unsigned i = 0; i < 1024; ++i)
            if (input[j][i] != restored[i])
                return 3;
    }
    send_bytes(scratch, 1024);
    for (;;) {
        unsigned cmd[2], sum = 0;
        receive(cmd, 8);
        if (!cmd[0])
            break;
        unsigned long long start = now();
        if (cmd[0] == 1) {
            for (unsigned r = 0; r < cmd[1]; ++r)
                sum += enc(input[r & 3], 4096, packed[r & 3], scratch);
        } else {
            for (unsigned r = 0; r < cmd[1]; ++r)
                sum += dec(packed[r & 3], sizes[r & 3], restored, scratch);
        }
        unsigned long long elapsed = now() - start;
        if (!start || sum != (cmd[0] == 1 ? 7494u * (cmd[1] / 4) : cmd[1]))
            return 4;
        send_bytes(&elapsed, 8);
    }
    return 0;
}
