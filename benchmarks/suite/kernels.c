/* Freestanding ILP32-friendly kernels. All inputs arrive at runtime.
   Input, output and coefficients occupy disjoint 32-bit word buffers. */
typedef unsigned U;

U decimal(U *input, U n, U *out, U *coeff) {
    U count = 0, value = 0;
    for (U i = 0; i < n; ++i) {
        U c = (input[i >> 2] >> ((i & 3) * 8)) & 255;
        if (c == ',') {
            out[count++] = value;
            value = 0;
        } else {
            value = value * 10 + c - '0';
        }
    }
    return count;
}

U histogram(U *input, U n, U *out, U *coeff) {
    for (U i = 0; i < 256; ++i) out[i] = 0;
    for (U i = 0; i < n; ++i) {
        U v = input[i];
        ++out[v & 255];
        ++out[(v >> 8) & 255];
        ++out[(v >> 16) & 255];
        ++out[v >> 24];
    }
    return 256;
}

/* Sixteen positive taps, sum of coefficients 256. Input samples are 16-bit. */
U fir(U *input, U n, U *out, U *coeff) {
    for (U i = 0; i < n; ++i) {
        U sum = 128;
        for (U k = 0; k < 16; ++k)
            sum += input[i + k] * coeff[k];
        out[i] = sum >> 8;
    }
    return n;
}

U heapsort(U *input, U n, U *out, U *coeff) {
    for (U i = 0; i < n; ++i) out[i] = input[i] ^ 0x80000000u;
    U size = n, start = n / 2;
    while (n > 1) {
        U root, value;
        if (start) {
            root = --start;
            value = out[root];
        } else {
            root = 0;
            value = out[--n];
            out[n] = out[0];
        }
        while (root * 2 + 1 < n) {
            U child = root * 2 + 1;
            if (child + 1 < n && out[child] < out[child + 1]) ++child;
            if (out[child] <= value) break;
            out[root] = out[child];
            root = child;
        }
        out[root] = value;
    }
    return size;
}
