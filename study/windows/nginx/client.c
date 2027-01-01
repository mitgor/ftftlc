/* Local HTTP/1.1 closed-loop load. Check every response, including warmup. */
#define WIN32_LEAN_AND_MEAN
#include <winsock2.h>
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { MAX_THREADS = 8, BINS = 100001 };
static unsigned hist[MAX_THREADS][BINS], bytes;
static char expected[65536], length_header[64];
static HANDLE start_event, server;
static LONGLONG frequency, deadline;
static const char request[] =
    "GET /test.bin HTTP/1.1\r\nHost: localhost\r\nConnection: keep-alive\r\n\r\n";

static void fail(const char *what) {
    fprintf(stderr, "%s (Windows error %lu)\n", what, GetLastError());
    ExitProcess(1);
}

static LONGLONG now(void) {
    LARGE_INTEGER t;
    QueryPerformanceCounter(&t);
    return t.QuadPart;
}

static uint64_t cpu(void) {
    FILETIME start, end, kernel, user;
    if (!GetProcessTimes(server, &start, &end, &kernel, &user)) fail("GetProcessTimes");
    return (((uint64_t)kernel.dwHighDateTime << 32) | kernel.dwLowDateTime)
         + (((uint64_t)user.dwHighDateTime << 32) | user.dwLowDateTime);
}

static SOCKET dial(void) {
    SOCKET s = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    struct sockaddr_in addr = {0};
    addr.sin_family = AF_INET;
    addr.sin_port = htons(18826);
    addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    int ms = 5000, one = 1;
    if (s == INVALID_SOCKET ||
        setsockopt(s, SOL_SOCKET, SO_RCVTIMEO, (char *)&ms, sizeof ms) ||
        setsockopt(s, SOL_SOCKET, SO_SNDTIMEO, (char *)&ms, sizeof ms) ||
        setsockopt(s, IPPROTO_TCP, TCP_NODELAY, (char *)&one, sizeof one) ||
        connect(s, (struct sockaddr *)&addr, sizeof addr)) fail("connect");
    return s;
}

static DWORD WINAPI run(void *arg) {
    unsigned *bins = arg;
    char buf[65536 + 4096];
    SOCKET s = INVALID_SOCKET;
    int count = 0;
    WaitForSingleObject(start_event, INFINITE);
    for (;;) {
        LONGLONG t = now();
        if (t >= deadline) break;
        if (s == INVALID_SOCKET) s = dial();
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
        LONGLONG us = ((now() - t) * 1000000 + frequency / 2) / frequency;
        ++bins[us < BINS ? us : BINS - 1];
        if (++count == 1000) {
            closesocket(s);
            count = 0;
            s = INVALID_SOCKET;
        }
    }
    if (s != INVALID_SOCKET) closesocket(s);
    return 0;
}

int main(int argc, char **argv) {
    WSADATA wsa;
    LARGE_INTEGER f;
    if (argc != 5 || WSAStartup(MAKEWORD(2, 2), &wsa)) return 1;
    server = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, atoi(argv[1]));
    int clients = atoi(argv[2]), seconds = atoi(argv[4]);
    bytes = atoi(argv[3]);
    if (!server || clients < 1 || clients > MAX_THREADS || !bytes || bytes > sizeof expected ||
        seconds < 1 || seconds > 60 || !QueryPerformanceFrequency(&f)) return 1;
    frequency = f.QuadPart;
    for (unsigned i = 0; i < bytes; ++i) expected[i] = (char)i;
    sprintf(length_header, "\r\nContent-Length: %u\r\n", bytes);
    start_event = CreateEvent(NULL, TRUE, FALSE, NULL);
    HANDLE threads[MAX_THREADS];
    for (int j = 0; j < clients; ++j) {
        threads[j] = CreateThread(NULL, 0, run, hist[j], 0, NULL);
        if (!threads[j]) fail("CreateThread");
    }
    uint64_t prev = cpu();
    LONGLONG start = now();
    deadline = start + seconds * frequency;
    SetEvent(start_event);
    if (WaitForMultipleObjects(clients, threads, TRUE, INFINITE) != WAIT_OBJECT_0) fail("join");
    LONGLONG elapsed = now() - start;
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
