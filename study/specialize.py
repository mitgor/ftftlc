"""Optional IR960-inspired fixed-block source experiment, separate from the compiler pass."""

from prepare import B


def tables():
    crc = []
    for x in range(256):
        for _ in range(8):
            x = (x >> 1) ^ (0xEDB88320 if x & 1 else 0)
        crc.append(x)
    enc, dec = [], [None] * 512
    for s in range(288):
        code, width = (
            (s + 48, 8)
            if s < 144
            else (s + 256, 9)
            if s < 256
            else (s - 256, 7)
            if s < 280
            else (s - 88, 8)
        )
        bits = int(f"{code:0{width}b}"[::-1], 2)
        enc.append(bits | (width << 9))
        for key in range(bits, 512, 1 << width):
            assert dec[key] is None
            dec[key] = s | (width << 9)
    assert None not in dec
    return "".join(
        f"static const unsigned {kind} {name}[] = {{"
        + ",".join(map(str, values))
        + "};\n"
        for kind, name, values in [
            ("int", "crc32_tab", crc),
            ("short", "encode_tab", enc),
            ("short", "decode_tab", dec),
        ]
    )


def specialize():
    c = (B / "codec.c").read_text()

    def replace(start, end, body):
        nonlocal c
        pos = c.index(start)
        c = c[:pos] + body + c[c.index(end, pos) :]

    # Scratch is private. Its contents are unspecified on return.
    replace("    unsigned j;", "    x = 0xffffffff;", "")
    c = c.replace("table[(x ^", "crc32_tab[(x ^")
    replace(
        "    if (s < 144)",
        "\n}",
        """    unsigned t = encode_tab[s];
    return gz_put(out,p,t & 511,t >> 9);""",
    )
    replace(
        "    k = 0;\n    while ((k < 258)",
        "        if (gz_byte",
        """    unsigned limit = n-i;
    if (limit > 258) limit = 258;
    k = 0;
    while (k < limit) {
""",
    )
    replace(
        "        v = gz_rev(gz_get(a,p,9)",
        "        if (code > 285)",
        """        v = decode_tab[gz_get(a,p,9)];
        code = v & 511;
        p += v >> 9;
        if (code == 256) {
            if (i != n || ((p+7) >> 3) != (end >> 3)) return 0;
            while (i & 3) ((unsigned char*)out)[i++] = 0;
            return 1;
        }
""",
    )
    c = c.replace("gz_put(out,i << 3,code,8);", "((unsigned char*)out)[i] = code;")
    c = c.replace(
        "gz_put(out,i << 3,gz_byte(out,i-d),8);",
        "((unsigned char*)out)[i] = ((unsigned char*)out)[i-d];",
    )
    (B / "fixed.c").write_text(tables() + c)


if __name__ == "__main__":
    specialize()
