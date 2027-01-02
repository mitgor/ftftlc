// MIT License, see LICENSE
// Every ordering through eight keys. A speculative right-child read
// during heap construction crosses into an inaccessible page.
#include <stddef.h>
#include <sys/mman.h>
#include "../../benchmarks/suite/kernels.c"

static U (*volatile sort_heap)(U *, U, U *, U *) = heapsort;
static U input[8], calls;

static int visit(U *out, U n, U pos, U used) {
    if (pos == n) {
        ++calls;
        out[-1] = 123456;
        if (sort_heap(input, n, out, NULL) != n || out[-1] != 123456) return 1;
        for (U j = 0; j < n; ++j)
            if (out[j] != j) return 1;
        return 0;
    }
    for (U j = 0; j < n; ++j) {
        if (used & (1u << j)) continue;
        input[pos] = j ^ 0x80000000u;
        if (visit(out, n, pos + 1, used | (1u << j))) return 1;
    }
    return 0;
}

int main(void) {
    enum { page = 4096 };
    char *buf = mmap(NULL, 2 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (buf == MAP_FAILED || mprotect(buf + page, page, PROT_NONE)) return 1;
    for (U n = 0; n <= 8; ++n)
        if (visit((U *)(buf + page) - n, n, 0, 0)) return 2;
    return calls != 46234 || munmap(buf, 2 * page);
}
