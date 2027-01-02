#!/bin/sh
# From the repository root, after sh build-linux.sh and python3 study/prepare.py.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
cc=build/ftftlc
d=build/rpi5-check
mkdir -p "$d"
python3 - <<'PY'
import ctypes, platform, sys
if sys.platform != "linux" or platform.machine() != "aarch64":
    sys.exit("Run this test on ARM64 Linux")
caps = ctypes.CDLL(None).getauxval(16)
if not all(caps & (1 << bit) for bit in (7, 8, 20)):
    sys.exit("Execution requires CRC32, LSE and dot products")
PY

features() {
    "$cc" "$@" -dM -E study/rpi5/runtime.c > "$d/defines"
    awk '/^#define __ARM_FEATURE_(ATOMICS|CRC32|DOTPROD) 1$/ {print $2}' "$d/defines" | sort
}
features -mcpu=rpi5 > "$d/pi"
test "$(wc -l < "$d/pi")" -eq 3
features -mcpu=cortex-a76 > "$d/a76"
cmp "$d/pi" "$d/a76"
features -mcpu=native > "$d/native"
cmp "$d/pi" "$d/native"
features -mcpu=rpi5+nocrc+crc+nolse+lse+nodotprod+dotprod > "$d/overrides"
cmp "$d/pi" "$d/overrides"
features -mcpu=rpi5 -march=armv8-a > "$d/reset"
test ! -s "$d/reset"
features > "$d/default"
test ! -s "$d/default"
echo "PASS feature defaults, native capabilities and CPU overrides"

for profile in rpi5 rpi5+nodotprod+nocrc+nolse; do
    for src in study/rpi5/runtime.c benchmarks/compute/kernels.c benchmarks/compute/kernels.cpp study/apple_scan/check.c; do
        name=${src##*/}
        "$cc" -mcpu="$profile" -O3 -g -Ibuild "$src" -o "$d/$name.exe"
        objdump -d "$d/$name.exe" > "$d/$name.s"
    done
    "$d/runtime.c.exe"
    "$d/check.c.exe" > "$d/$profile.gz"
    if [ "$profile" = rpi5 ]; then
        grep -qw ldaddal "$d/runtime.c.s"
        grep -qw casal "$d/runtime.c.s"
        grep -qw crc32x "$d/check.c.s"
        grep -qw usubl2 "$d/kernels.cpp.s"
        # Short Q8 groups appear in descending order. Each block uses
        # a distinct accumulator, reused for the second 16-byte half.
        awk '$3 == "sdot" { r[++n]=$4; if (n==20) exit }
             END { if (n!=20) exit 1
                   for (k=4;k>0;k--) {
                       for (i=1;i<=k;i++) {
                           if (r[start+i]!=r[start+i+k]) exit 1
                           for (j=1;j<i;j++) if (r[start+i]==r[start+j]) exit 1
                       }
                       start+=2*k
                   } }' "$d/kernels.cpp.s"
        # A76 interleaves four independent SAD accumulators twice per group.
        awk '$3 == "uabd" { diff++ }
             $3 == "udot" { r[++n]=$4; if (n==8) exit }
             END { if (diff!=8 || n!=8) exit 1
                   for (i=1;i<=4;i++) if (seen[r[i]]++ || r[i]!=r[i+4]) exit 1 }' "$d/kernels.c.s"
        # SAD cleanup and the Q8 three-block and single-block exits
        # store ADDV results directly from SIMD registers.
        for lang in c cpp; do
            expected=1
            if [ "$lang" = cpp ]; then expected=2; fi
            awk -v expected="$expected" '$3 == "addv" { reg=$4; next }
                 reg && $3 == "str" && $4 == reg { hits++ }
                 { reg="" }
                 END { if (hits<expected) exit 1 }' "$d/kernels.$lang.s"
        done
    else
        if grep -Ew 'sdot|udot|crc32[bx]' "$d/runtime.c.s" "$d/kernels.c.s" "$d/kernels.cpp.s" "$d/check.c.s"; then exit 1; fi
        grep -qw ldaxr "$d/runtime.c.s"
        cmp "$d/rpi5.gz" "$d/$profile.gz"
    fi
    echo "PASS $profile assembly, atomics, memory and CRC"
done

for src in study/rpi5/loop_exits.c study/rpi5/kernels.c study/rpi5/sad.c study/rpi5/q8.cpp benchmarks/compute/edges.c benchmarks/compute/edges.cpp study/apple_neon/windows.c \
           study/windows/byte_variants.c study/word_loops/probes.c study/apple_probe/check.c study/apple_groups/check.c benchmarks/native10/regress.c; do
    gcc -Ibuild -O0 -ffp-contract=off "$src" -o "$d/ref"
    "$d/ref" > "$d/expected"
    for opt in -O2 -O3 -Os; do
        "$cc" -mcpu=rpi5 "$opt" -Ibuild "$src" -o "$d/test"
        "$d/test" > "$d/actual"
        cmp "$d/expected" "$d/actual"
        # Check that the length sweeps actually exercise the large loops.
        if [ "$opt" = -O3 ]; then
            case "$src" in
                study/rpi5/q8.cpp|study/rpi5/sad.c)
                    "$cc" -mcpu=rpi5 "$opt" -g -Ibuild "$src" -o "$d/lengths"
                    "$d/lengths" > "$d/actual"
                    cmp "$d/expected" "$d/actual"
                    objdump -d "$d/lengths" > "$d/lengths.s"
                    ;;
            esac
            case "$src" in
                study/rpi5/q8.cpp) test "$(grep -cw sdot "$d/lengths.s")" -ge 64 ;;
                study/rpi5/sad.c) test "$(grep -cw udot "$d/lengths.s")" -ge 512 ;;
            esac
        fi
        if [ "$src" = study/rpi5/kernels.c ] && [ "$opt" = -O3 ]; then
            "$cc" -mcpu=rpi5 "$opt" -g -Ibuild "$src" -o "$d/blend"
            objdump -d "$d/blend" > "$d/blend.s"
            # Two bins use eight UDOTs per batch and four bins use
            # three more. Each eight-bin scan tests bit 2 and uses
            # eight signed dot products to accumulate paired bins.
            awk '/^[0-9a-f]+ <histogram([.][^>]*)?>:/ { histogram=1 }
                 /^$/ { histogram=0 }
                 histogram && $3 == "udot" { u++ }
                 histogram && $3 == "sdot" { s++ }
                 histogram && $3 == "cmtst" { t++ }
                 END { exit !(u>=11 && s>=24 && t>=3) }' "$d/blend.s"
            "$cc" -mcpu=rpi5+nodotprod "$opt" -Ibuild "$src" -o "$d/no-dot"
            "$d/no-dot" > "$d/actual"
            cmp "$d/expected" "$d/actual"
            if objdump -d "$d/no-dot" | grep -Eqw 'sdot|udot'; then exit 1; fi
            # All five terminating bytes branch back to the same
            # 32-byte-aligned decoder entry, even with other functions linked.
            awk '/^[0-9a-f]+ <varints([.][^>]*)?>:/ { decoder=1 }
                 /^$/ { decoder=0 }
                 decoder && $3 ~ /^b[.](lo|cc)$/ && $4 ~ /[02468ace]0$/ { hits[$4]++ }
                 END { for (target in hits) if (hits[target]>=5) exit 0
                       exit 1 }' "$d/blend.s"
            for op in tbl umull2 umlal2 urshr raddhn2; do
                grep -qw "$op" "$d/blend.s"
            done
        fi
    done
    echo "PASS $src"
done

"$cc" -mcpu=rpi5 -O3 study/windows/verify.c -o "$d/verify"
"$d/verify"
"$cc" -mcpu=rpi5 -O3 -g study/rpi5/heap.c -o "$d/heap"
"$d/heap"
objdump -d "$d/heap" | sed -n '/<heapsort>:/,/^$/p' > "$d/heap.s"
# The hot descent selects both the current and the prospective child.
grep -qw csinc "$d/heap.s"
grep -qw cinc "$d/heap.s"
echo "PASS heap lengths 0 through 1024 at a protected page"
