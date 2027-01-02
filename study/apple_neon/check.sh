#!/bin/sh
# Run from the repository root after sh build-macos.sh.
set -eu
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
d=build/apple-neon-check
mkdir -p "$d"
for src in study/apple_neon/weight_update.c study/apple_neon/windows.c study/windows/byte_variants.c benchmarks/compute/edges.c benchmarks/compute/edges.cpp; do
    clang -O0 "$src" -o "$d/ref"
    "$d/ref" > "$d/expected"
    for opt in -O2 -O3 -Os; do
        build/ftftlc "$opt" "$src" -o "$d/test"
        "$d/test" > "$d/actual"
        cmp "$d/expected" "$d/actual"
        echo "PASS $src $opt"
    done
done
check_descent() {
    hints=$1
    selects=$2
    shift 2
    src=study/apple_neon/descent.c
    case "${1-}" in
        -D*) clang -O0 "$@" "$src" -o "$d/ref" ;;
        *) clang -O0 "$src" -o "$d/ref" ;;
    esac
    "$d/ref" > "$d/expected"
    build/ftftlc -g -O3 "$@" "$src" -o "$d/descent"
    "$d/descent" > "$d/actual"
    cmp "$d/expected" "$d/actual"
    otool -tv "$d/descent" | awk -v hints="$hints" -v selects="$selects" '
        /:$/ { active = $1 == "_walk:"; seen += active; next }
        active && /prfm.*pldl1keep/ { n++; hint = NR }
        active && $2 == "ldrb" && !key { key = NR }
        active && $2 == "csel" { choices++ }
        active && $2 == "str" && $3 ~ /^w/ { store = NR }
        active && $2 == "ldr" && $3 ~ /^w/ { load = NR }
        END {
            if (!seen || n+0 != hints || (hints && hint >= key)) exit 1
            if (selects && (choices < 2 || !store || load <= store)) exit 1
        }
    '
    echo "PASS paired descent (prefetch count $hints) $*"
}
check_descent 1 1
check_descent 1 1 -DREVERSE
check_descent 1 1 -DPROTECTED
check_descent 1 1 -DMANUAL
check_descent 0 0 -DVOLATILE_LINK
check_descent 0 0 -DREAD_FIRST
check_descent 0 0 -DEXTRA
check_descent 0 0 -Os
build/ftftlc -O3 -g study/apple_neon/weight_update.c -o "$d/weight"
otool -tv "$d/weight" > "$d/weight.s"
awk '
    /^_step:$/ { active = 1; next }
    active && /:$/ { active = 0 }
    active && $2 == "strh" { stores++ }
    active && $2 == "subs" { differences++ }
    active && $2 == "csel" { selects++ }
    active && $2 ~ /^(b\.|cb|tb|uxth)/ { bad = 1 }
    END { if (bad || stores != 1 || !differences || !selects) exit 1 }
' "$d/weight.s"
# The branch lets a predicted next index start a dependent lookup.
# The same decision on a sequential scan should still use selects.
awk '
    /:$/ { fn = $1; next }
    fn == "_walk:" && $2 ~ /^b\./ { branches++ }
    fn == "_walk:" && $2 == "strh" { writes++ }
    fn == "_scan:" && $2 == "csel" { selects++ }
    fn == "_scan:" && $2 == "strh" { stores++ }
    END { if (branches != 2 || writes != 2 || !selects || stores != 1) exit 1 }
' "$d/weight.s"
echo "PASS conditional weight update assembly and dependent lookups"
for lang in c cpp; do
    build/ftftlc -O3 "benchmarks/compute/kernels.$lang" -o "$d/$lang"
    otool -tvV "$d/$lang" > "$d/$lang.s"
done
grep -q 'usubl2.8h' "$d/cpp.s"
grep -q 'sshll2.4s' "$d/cpp.s"
grep -q '#0x1781' "$d/c.s"
grep -Eq 'madd[[:space:]]+x' "$d/c.s"
awk '
    $2 == "sdot.4s" { dots++ }
    dots && $2 == "addp.4s" { pairs++ }
    dots && $2 == "st1.16b" && $NF == "#64" {
        if (dots != 32 || pairs != 12) exit 1
        dots = pairs = 0
        if (++groups == 2) exit
    }
    END { if (groups != 2) exit 1 }
' "$d/cpp.s"
echo "PASS NEON and polynomial assembly"

# Compare every population on both boundary and interior rows without
# permitting the reference compiler to contract FP expressions.
channel=study/apple_fluid/channel.c
clang -O0 -ffp-contract=off "$channel" -o "$d/ref"
"$d/ref" > "$d/expected"
for tuning in "" "-lockcputype"; do
    build/ftftlc -O3 $tuning "$channel" -o "$d/channel"
    "$d/channel" > "$d/actual"
    cmp "$d/expected" "$d/actual"
done
otool -tvV "$d/channel" > "$d/channel.s"
grep -q 'fdiv\.4s' "$d/channel.s"
echo "PASS scalar reference and NEON channel outputs"

carry=study/apple_cells/carry.c
clang -O0 "$carry" -o "$d/ref"
"$d/ref" > "$d/expected"
for tuning in "" "-lockcputype"; do
    build/ftftlc -O3 -g $tuning "$carry" -o "$d/carry"
    "$d/carry" > "$d/actual"
    cmp "$d/expected" "$d/actual"
done
otool -tvV "$d/carry" > "$d/carry.s"
awk '
    /:$/ { fn = $1 }
    fn == "_word:" && $2 == "adc" && $3 ~ /^w/ { word++ }
    fn == "_wide:" && $2 == "adc" && $3 ~ /^x/ { wide++ }
    END { if (!word || !wide) exit 1 }
' "$d/carry.s"
echo "PASS 32-bit and 64-bit add-with-carry decisions"
