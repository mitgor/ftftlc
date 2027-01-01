/* Linux counterpart of ../client.c with identical HTTP checks and workload. */
#define _GNU_SOURCE
#include <arpa/inet.h>
#include <netinet/tcp.h>
#include <pthread.h>
#include <sys/time.h>
#include <time.h>
#include <unistd.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { MAX_THREADS = 8, BINS = 100001 };
static unsigned hist[MAX_THREADS][BINS], bytes;
static char expected[65536], length_header[64];
static pthread_barrier_t barrier;
static clockid_t server;
static int64_t frequency, deadline;
static const char request[] =
    "GET /test.bin HTTP/1.1\r\nHost: localhost\r\nConnection: keep-alive\r\n\r\n";

static void fail(const char *what) {
    perror(what);
    exit(1);
}

static int64_t stamp(clockid_t clock) {
    struct timespec t;
    if (clock_gettime(clock, &t)) fail("clock_gettime");
    return (int64_t)t.tv_sec * 1000000000 + t.tv_nsec;
}

static int64_t now(void) { return stamp(CLOCK_MONOTONIC); }
static uint64_t cpu(void) { return stamp(server) / 100; }

static int dial(void) {
    int s = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    struct sockaddr_in addr = {0};
    addr.sin_family = AF_INET;
    addr.sin_port = htons(18826);
    addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    struct timeval ms = {5, 0};
    int one = 1;
    if (s == -1 ||
        setsockopt(s, SOL_SOCKET, SO_RCVTIMEO, (char *)&ms, sizeof ms) ||
        setsockopt(s, SOL_SOCKET, SO_SNDTIMEO, (char *)&ms, sizeof ms) ||
        setsockopt(s, IPPROTO_TCP, TCP_NODELAY, (char *)&one, sizeof one) ||
        connect(s, (struct sockaddr *)&addr, sizeof addr)) fail("connect");
    return s;
}

static void *run(void *arg) {
    unsigned *bins = arg;
    char buf[65536 + 4096];
    int s = -1;
    int count = 0;
    pthread_barrier_wait(&barrier);
    for (;;) {
        int64_t t = now();
        if (t >= deadline) break;
        if (s == -1) s = dial();
        int sent = 0;
        while (sent < (int)sizeof request - 1) {
            int n = send(s, request + sent, (int)sizeof request - 1 - sent, 0);
            if (n <= 0) fail("send");
            sent += n;
        }
        unsigned used = 0, header = 0;
        do {
            int n = recv(s, buf + used, sizeof buf - 1 - used, 0);
            if (n <= 0) fail("recv");
            used += n;
            if (!header) {
                buf[used] = 0;
                char *end = strstr(buf, "\r\n\r\n");
                if (!end) continue;
                header = (unsigned)(end - buf) + 4;
                if (strncmp(buf, "HTTP/1.1 200 OK\r\n", 17) || !strstr(buf, length_header) ||
                    !strstr(buf, "\r\nConnection: keep-alive\r\n")) fail("HTTP header");
            }
        } while (!header || used < header + bytes);
        if (used != header + bytes || memcmp(buf + header, expected, bytes)) fail("HTTP body");
        int64_t us = ((now() - t) * 1000000 + frequency / 2) / frequency;
        ++bins[us < BINS ? us : BINS - 1];
        if (++count == 1000) {
            close(s);
            count = 0;
            s = -1;
        }
    }
    if (s != -1) close(s);
    return 0;
}

int main(int argc, char **argv) {
    if (argc != 5 || clock_getcpuclockid(atoi(argv[1]), &server)) return 1;
    int clients = atoi(argv[2]), seconds = atoi(argv[4]);
    bytes = atoi(argv[3]);
    if (clients < 1 || clients > MAX_THREADS || !bytes || bytes > sizeof expected ||
        seconds < 1 || seconds > 60) return 1;
    frequency = 1000000000;
    for (unsigned i = 0; i < bytes; ++i) expected[i] = (char)i;
    sprintf(length_header, "\r\nContent-Length: %u\r\n", bytes);
    pthread_t threads[MAX_THREADS];
    if (pthread_barrier_init(&barrier, NULL, clients + 1)) fail("barrier");
    for (int j = 0; j < clients; ++j)
        if (pthread_create(&threads[j], NULL, run, hist[j])) fail("create");
    uint64_t prev = cpu();
    int64_t start = now();
    deadline = start + seconds * frequency;
    pthread_barrier_wait(&barrier);
    for (int j = 0; j < clients; ++j)
        if (pthread_join(threads[j], NULL)) fail("join");
    int64_t elapsed = now() - start;
    uint64_t ticks = cpu() - prev;
    printf("{\"elapsed_ticks\":%lld,\"frequency\":%lld,\"cpu_100ns\":%llu,\"latency_us\":[",
           (long long)elapsed, (long long)frequency, (unsigned long long)ticks);
    int sep = 0;
    for (int i = 0; i < BINS; ++i) {
        unsigned sum = 0;
        for (int j = 0; j < clients; ++j) sum += hist[j][i];
        if (sum) printf("%s[%d,%u]", sep++ ? "," : "", i, sum);
    }
    puts("]}");
    return 0;
}
