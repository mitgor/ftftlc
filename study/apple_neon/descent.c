// MIT License, see LICENSE
// Follow a pair of outgoing links and record the path in two chains.
#include <stdio.h>
#include <stddef.h>
#ifdef PROTECTED
#include <sys/mman.h>
#include <unistd.h>
#endif

#ifdef VOLATILE_LINK
#define LINK volatile unsigned
#else
#define LINK unsigned
#endif

__attribute__((noinline)) static unsigned walk(LINK *edges, const unsigned char *key,
    const unsigned char *route, unsigned node, unsigned steps, LINK *low, LINK *high) {
    unsigned path = 1;
    for (unsigned i = 0; i < steps; i++) {
        LINK *pair = edges + (size_t)node * 2;
#ifdef MANUAL
        __builtin_prefetch(pair);
#endif
#ifdef REVERSE
        if (key[node] >= route[i]) {
#else
        if (key[node] < route[i]) {
#endif
#ifdef READ_FIRST
            unsigned next = pair[1];
#endif
            *low = node;
#ifdef EXTRA
            *high = node;
#endif
#ifdef READ_FIRST
            node = next;
#else
            node = pair[1];
#endif
            low = pair + 1;
        } else {
            *high = node;
            node = pair[0];
            high = pair;
        }
        path = (path ^ node) * 16777619u;
        if (!node || node == 255) break;
    }
    return path + node;
}

int main(int argc, char **argv) {
    (void)argv;
    unsigned edges[514], hash = 0, x = argc;
    unsigned char keys[256], route[100];
    for (unsigned i = 0; i < 500; ++i) {
        for (unsigned j = 0; j < 514; ++j) {
            x = x * 1664525u + 1013904223u;
            edges[j] = x >> 24;
            if (j < 256) keys[j] = x >> 16;
            if (j < 100) route[j] = i % 3 == 0 ? 0 : i % 3 == 1 ? 255 : x >> 8;
        }
        // On half the trials the first store aliases the chosen child.
        unsigned root = x >> 24;
        unsigned *link = edges + (i & 1 ? root * 2 : 512);
        hash = hash * 31 + walk(edges, keys, route, root, i % 101, link + 1, link);
        for (unsigned j = 0; j < 514; ++j) hash = hash * 31 + edges[j];
    }
#ifdef PROTECTED
    // Straddle each edge of a writable page. Both the unselected link
    // destination and the unselected child are inaccessible.
    size_t page = (size_t)sysconf(_SC_PAGESIZE);
    unsigned char *map = mmap(NULL, 3 * page, PROT_NONE, MAP_ANON | MAP_PRIVATE, -1, 0);
    if (map == MAP_FAILED || mprotect(map + page, page, PROT_READ | PROT_WRITE)) return 1;
    unsigned *first = (unsigned *)(map + page) - 1;
    unsigned *last = (unsigned *)(map + 2 * page) - 1;
    keys[0] = 100;
    route[0] = 200;
    hash ^= walk(first, keys, route, 0, 1, first + 1, first);
    route[0] = 0;
    hash += walk(last, keys, route, 0, 1, last + 1, last);
    if (munmap(map, 3 * page)) return 2;
#endif
    printf("%u\n", hash);
}
