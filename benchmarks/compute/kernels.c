#include "worker.h"

/* FFmpeg-style sum of absolute differences for tightly packed 16x16 blocks. */
static U sad(const Byte *data, U n, U *out) {
    if (n > 32) return 0;
    for (U block = 0; block < n; ++block) {
        const Byte *a = data + block * 256, *b = a + 8192;
        U sum = 0;
        for (size_t i = 0; i < 256; ++i) {
            int d = a[i] - b[i];
            sum += d < 0 ? -d : d;
        }
        out[block] = sum;
    }
    return n;
}

/* NGINX ngx_hash_key_lc for a batch of length-prefixed HTTP field names. */
static U nginx_hash(const Byte *data, U n, U *out) {
    if (n > 512) return 0;
    U pos = 0;
    for (U field = 0; field < n; ++field) {
        if (pos == 16384) return 0;
        U end = pos + 1 + data[pos];
        if (end > 16384) return 0;
        uint64_t hash = 0;
        for (++pos; pos < end; ++pos) {
            U c = data[pos];
            if (c - 'A' <= 25) c += 'a' - 'A';
            hash = hash * 31 + c;
        }
        out[2 * field] = (U)hash;
        out[2 * field + 1] = (U)(hash >> 32);
    }
    return 2 * n;
}

/* ngx_escape_uri in URI_COMPONENT mode. The table marks bytes to escape. */
static U nginx_escape(const Byte *data, U n, U *out) {
    static const U escape[8] = {
        0xffffffff, 0xfc009fff, 0x78000001, 0xb8000001,
        0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff
    };
    static const char hex[] = "0123456789ABCDEF";
    if (n > 8192) return 0;
    Byte *dst = (Byte *)(out + 1);
    U len = 0;
    for (U i = 0; i < n; ++i) {
        U c = data[i];
        if (escape[c >> 5] & (1u << (c & 31))) {
            dst[len++] = '%';
            dst[len++] = hex[c >> 4];
            dst[len++] = hex[c & 15];
        } else {
            dst[len++] = (Byte)c;
        }
    }
    out[0] = len;
    while (len & 3) dst[len++] = 0;
    return 1 + len / 4;
}

int main(void) {
    static Kernel volatile table[] = {sad, nginx_hash, nginx_escape};
    return run(table, 3);
}
