#!/bin/sh
# Run from the checkout root after build-macos.sh.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
# Exercise page boundaries on the Mac without requiring mmap on Windows.
edges=-DTEST_GUARD_PAGES
dir=build/compute
mkdir -p "$dir"
check_codegen() {
    build/ftftlc -O3 "$@" benchmarks/compute/check.c -o "$dir/check"
    "$dir/check"
    otool -tvV "$dir/check" > "$dir/check.s"
}
check_codegen -march=armv8-a+dotprod+nodotprod
if grep -E '[[:space:]](s|u)dot[.[:space:]]' "$dir/check.s"; then
    echo "Unexpected DotProd instruction with +nodotprod" >&2
    exit 1
fi
check_codegen
for op in sdot udot addv; do
    grep -Eq "[[:space:]]$op[.[:space:]]" "$dir/check.s"
done

# Compare full byte streams, including untouched words around the output.
for lang in c cpp; do
    src=benchmarks/compute/edges.$lang
    clang -O0 "$edges" "$src" -o "$dir/reference"
    "$dir/reference" > "$dir/reference.bin"
    build/ftftlc -O3 "$edges" "$src" -o "$dir/edges"
    "$dir/edges" > "$dir/edges.bin"
    cmp "$dir/reference.bin" "$dir/edges.bin"
    otool -tvV "$dir/edges" > "$dir/edges.$lang.s"
    grep -Eq '[[:space:]]addp\.4s' "$dir/edges.$lang.s"
    build/ftftlc -O3 "$edges" -march=armv8-a+nodotprod "$src" -o "$dir/no-dot"
    "$dir/no-dot" > "$dir/no-dot.bin"
    cmp "$dir/reference.bin" "$dir/no-dot.bin"
done
grep -Eq '[[:space:]]zip1\.8h' "$dir/edges.cpp.s"
# Sobel has 16 MLAs. The 33-pixel mixed case adds two per half
# in one output only, including the repeated tail.
test "$(grep -Ec '[[:space:]]mla\.8h[[:space:]]' "$dir/edges.cpp.s")" -eq 28
# Each of the 16 SAD windows loads two pairs from each plane. Check
# offsets in the disassembly without fixing register numbers.
awk '
    $2 == "ldp" && $3 ~ /^q/ {
        offset[++loads] = $6
        next
    }
    $2 == "uabd.16b" && loads == 4 {
        lo = windows ? sprintf("#0x%x]", windows * 64) : ""
        hi = sprintf("#0x%x]", windows * 64 + 32)
        if (offset[1] != lo || offset[2] != hi || offset[3] != hi || offset[4] != lo) exit 1
        windows++
    }
    { loads = 0 }
    $2 == "uabd.16b" { diffs++ }
    $2 == "udot.4s" && diffs {
        if (++dots == 64) exit
    }
    END { if (windows != 16 || diffs != 64 || dots != 64) exit 1 }
' "$dir/edges.c.s"
# Per immutable alphabet, four shifted adds address second stores
# and four advance by packed pair lengths. Mutable digits stay scalar.
test "$(grep -Ec '[[:space:]]add[[:space:]].*lsr #24$' "$dir/edges.c.s")" -eq 16
build/ftftlc -O3 "$edges" --emit-ir benchmarks/compute/edges.c > "$dir/edges.ir"
awk '
    /^func / { fn = $2; sub(/[.(].*/, "", fn); seen[fn] = 1 }
    / = Shr .*, 24$/ { lengths[fn]++ }
    / = Shr .*, 56$/ { high[fn]++ }
    /:i64 = Select .*, 0$/ { masked[fn]++ }
    /:i64 = Mul .*, 4228250625$/ { grouped[fn]++ }
    END {
        # Two four-byte windows with three optional terms in the last one.
        # An extra live byte still requires a scalar exit after grouping.
        if (lengths["nginx_hash"] != 2 || masked["nginx_hash"] != 3 ||
            grouped["seeded"] != 1 || masked["seeded"] != 3 ||
            grouped["last_byte"] != 1 || masked["last_byte"]) exit 1
        # Eight length extracts and byte 3 use shift 24. Byte 7 uses shift 56.
        if (lengths["nginx_escape"] != 9 || lengths["plain"] != 9 ||
            high["nginx_escape"] != 1 || high["plain"] != 1 ||
            !seen["mutable"] || lengths["mutable"] ||
            !seen["other_mask"] || lengths["other_mask"]) exit 1
    }
' "$dir/edges.ir"

# Two runs of 16 results use post-indexed four-register transfers.
# Check the eight and four, both pairs and both single results separately.
build/ftftlc -O3 benchmarks/compute/kernels.cpp -o "$dir/q8-schedule"
otool -tvV "$dir/q8-schedule" > "$dir/q8-schedule.s"
awk '
    $2 == "cmp" && $3 ~ /^w[0-9]+,$/ && $4 == "#0x3" { short_test = NR; count = $3 }
    $2 == "b.ls" && short_test == NR - 1 { direct = substr($3, 3) }
    # The standalone fifteen reads two blocks from the original base
    # and joins the long remainder just after its first A load.
    !groups && direct && $2 == "cmp" && $3 == count && $4 == "#0xf" { short15 = NR }
    short15 && NR > short15 && NR <= short15 + 6 {
        n = NR - short15
        if (n == 1 && $2 != "b.ne") exit 1
        if ((n == 2 || n == 3) && ($2 != "ldp" || $3 !~ /^q/)) exit 1
        if (n == 4 && ($2 != "add" || $NF != "#0x40")) exit 1
        if (n == 5 && $2 != "mov") exit 1
        if (n == 6 && $2 == "b") shared = substr($3, 3)
        next
    }
    groups == 8 && $2 == "and" && $4 == count && $5 == "#0xf" { rem = $3 }
    rem && $2 == "cmp" && $3 == rem && $4 == "#0xf" { longest = NR }
    longest && $2 == "b.eq" && longest == NR - 1 { target = substr($3, 3) }
    groups == 11 && target && $1 ~ (target "$") { stream = 1 }
    stream {
        if (shared && $1 ~ (shared "$") && blocks == 1 && $2 == "ld1.16b") common = 1
        if ($2 == "ld1.16b" && $NF == "#64") blocks++
        if ($2 == "ldp" && $3 ~ /^q/) triple++
        if ($2 == "sdot.4s") products++
        if ($2 == "stp" && $3 ~ /^q/ && products == 24 && blocks == 14 && triple == 2) first++
        if ($2 == "str" && $3 ~ /^q/ && products == 24) third++
        if ($2 == "str" && $3 ~ /^d/ && products == 30) two++
        if ($2 == "str" && $3 ~ /^s/ && products == 30) one++
        if ($2 == "b") {
            if (blocks != 14 || triple != 2 || first != 1 || third != 1 || two != 1 || one != 1) exit 1
            stream = 0
            complete = 1
        }
        next
    }
    groups == 11 && direct && $1 ~ (direct "$") { short_pair = 1 }
    (groups == 9 || groups == 10) && $2 == "tst" && $3 == count {
        if (NR != store + 1 || $4 != (groups == 9 ? "#0x7" : "#0x3")) exit 1
        check = NR
    }
    $2 == "b.eq" && check && check == NR - 1 { exact++ }
    groups >= 8 && $2 == "tbz" { tests[$4]++ }
    groups >= 8 && $2 == "tbnz" && $4 == "#0x0," { odd++ }
    # The first read supplies both the loop and the peeled group.
    !groups && shared && $2 == "ld1.16b" && !preload { preload = NR; preload_regs = $3 $4 $5 $6 $7 $8 $9 }
    preload && NR == preload + 1 && $2 == "sub" && $NF == "#0x10" { left = $3 }
    left && NR == preload + 2 && $2 == "cbnz" && $3 == left { enter = substr($NF, 3) }
    enter && !groups && $2 == "b" { peeled = substr($NF, 3) }
    enter && $1 ~ (enter "$") && $2 == "mov" { setup = NR }
    setup && NR == setup + 2 && $2 == "ld1.16b" { loop = $1 }
    !groups && reads == 15 && $2 == "ld1.16b" && preload_regs == ($3 $4 $5 $6 $7 $8 $9) { carry = 1 }
    groups == 4 && NR == midpoint + 1 && $2 == "sub" && $3 == left && $4 == left && $NF == "#0x10" { dec = NR }
    dec && NR == dec + 1 && $2 == "cbnz" && $3 == left && loop ~ (substr($NF, 3) "$") { back = NR }
    back && $1 ~ (peeled "$") && $2 == "ld1.16b" && groups == 4 && !reads { joined = 1 }
    $2 == "ld1.16b" && $NF == "#64" { reads++ }
    $2 == "st1.16b" && $NF == "#64" {
        # The full entry carries one read across the first store.
        if (reads != (groups ? 15 : 17) || dots != 32 || pairs != 12) exit 1
        if (!groups) midpoint = NR
        reads = dots = pairs = 0
        groups += 4
    }
    groups >= 8 && $2 == "ldp" && $3 ~ /^q/ {
        paired++
        loads = (last_load == NR - 1 ? loads + 1 : 1)
        last_load = NR
    }
    groups == 8 && $2 == "movi.2d" && !zeros {
        # Six blocks from the leading plane and two from the other.
        if (reads != 2 || paired != 4) exit 1
    }
    groups == 8 && reads && $0 ~ /\[sp/ { exit 1 }
    groups >= 8 && $2 == "movi.2d" { zeros++ }
    $2 == "sdot.4s" { dots++ }
    dots && $2 == "addp.4s" { pairs++ }
    dots && $2 == "stp" && $3 ~ /^q/ {
        if (groups != 8 || reads != 4 || paired != 8 || zeros != 8 || dots != 16 || pairs != 6) exit 1
        store = NR
        reads = paired = loads = zeros = dots = pairs = 0
        groups++
    }
    dots && $2 == "str" && $3 ~ /^q/ {
        if (groups != 9 || reads || paired != 8 || zeros != 4 || dots != 8 || pairs != 3) exit 1
        store = NR
        reads = paired = loads = zeros = dots = pairs = 0
        groups++
    }
    dots && $2 == "str" && $3 ~ /^d/ {
        if (groups < 10 || loads != 4 || zeros != 2 || dots != 4 || pairs != 2) exit 1
        loads = zeros = dots = pairs = 0
        groups++
    }
    groups == 12 && $2 == "addv.4s" {
        if (dots != 2) exit 1
        result = $3
        getline
        if ($2 != "str" || $3 != result || $3 !~ /^s/) exit 1
        dots = 0
        if (++tail == 2) exit
    }
    END {
        if (!common || !carry || !joined || !complete || exact != 2 || !short_pair || !tests["#0x3,"] || !tests["#0x2,"] || !tests["#0x1,"] ||
            !odd || tail != 2) exit 1
    }
' "$dir/q8-schedule.s"

# The Sobel multiplier precedes the row loop. The vertical MLA
# consumes the diagonal subtraction and feeds the first interleave.
awk '
    $2 == "movi.8h" && $4 == "#0x2" { constant = NR }
    constant && $2 == "mul" && $3 ~ /^w/ { row = NR }
    $2 == "mla.8h" && prev == "sub.8h" { vertical++ }
    $2 == "zip1.8h" && prev == "mla.8h" { pairs++ }
    { prev = $2 }
    END { if (!constant || row <= constant || vertical != 8 || pairs != 8) exit 1 }
' "$dir/q8-schedule.s"
