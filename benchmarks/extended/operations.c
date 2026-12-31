/* Freestanding kernels, all source words supplied at runtime. */
typedef unsigned U;

/* Straight RGBA source over an opaque RGB backdrop, nearest rounding.
   The two arrays are consecutive. The result uses opaque alpha. */
U composite(U *p, U n, U *out, U *unused) {
    for (U i = 0; i < n; ++i) {
        U src = p[i], dst = p[i + n], a = src >> 24;
        U v = 0xff000000u;
        for (U k = 0; k < 24; k += 8) {
            U x = (src >> k) & 255, y = (dst >> k) & 255;
            U t = x * a + y * (255 - a) + 128;
            v |= ((t + (t >> 8)) >> 8) << k;
        }
        out[i] = v;
    }
    return n;
}

/* Return offsets of structural punctuation outside strings in valid JSON. */
U structural(U *p, U n, U *out, U *unused) {
    U count = 0, quoted = 0, escape = 0;
    for (U i = 0; i < n; ++i) {
        U c = (p[i >> 2] >> ((i & 3) * 8)) & 255;
        if (escape) escape = 0;
        else if (c == '"') quoted ^= 1;
        else if (quoted) escape = c == 92;
        else if (c == '{' || c == '}' || c == '[' || c == ']' || c == ',' || c == ':')
            out[count++] = i;
    }
    return count;
}

/* Decode valid, concatenated unsigned 32-bit base-128 integers. */
U varints(U *p, U n, U *out, U *unused) {
    U count = 0, shift = 0, v = 0;
    for (U i = 0; i < n; ++i) {
        U c = (p[i >> 2] >> ((i & 3) * 8)) & 255;
        v |= (c & 127) << shift;
        if (c & 128) shift += 7;
        else {
            out[count++] = v;
            shift = 0;
            v = 0;
        }
    }
    return count;
}

/* 1,024 key/value pairs, then nonzero queries. Empty slots have key 0. */
U lookup(U *p, U n, U *out, U *unused) {
    for (U i = 0; i < n; ++i) {
        U key = p[2048 + i], slot = (key * 2654435761u) >> 22;
        while (p[slot * 2] && p[slot * 2] != key)
            slot = (slot + 1) & 1023;
        out[i] = p[slot * 2 + 1];
    }
    return n;
}
