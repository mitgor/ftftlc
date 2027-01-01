#!/bin/sh
# Run only in an isolated offline AArch64 scratch directory with a copy
# of the reference shared library and the replay binaries. No SDR access.
set -eu
test "$#" -gt 0
gcc -O3 -ffp-contract=off check.c -o gcc-check
gcc -O3 -ffp-contract=off edges.c ./_fir_cached.so -o gcc-edges
gcc -O3 -ffp-contract=off runner.c ./_fir_cached.so -o installed
tmp=$(mktemp -d ./compare.XXXXXXXX)
trap 'rm -rf -- "$tmp"' EXIT
./gcc-check > "$tmp/reference"
./check > "$tmp/test"
cmp "$tmp/reference" "$tmp/test"
./gcc-edges > "$tmp/reference"
for e in portable.edges vector.edges; do
    "./$e" > "$tmp/test"
    cmp "$tmp/reference" "$tmp/test"
done

# Compare the warm-up too. Rotate the first process on each clip and
# reverse the complete order on the second round.
for round in 1 2; do
    order="installed vector.before portable.before portable.after vector.after"
    for clip in "$@"; do
        test "$(wc -c < "$clip")" -eq 4802400
        modes=$order
        if test "$round" = 2; then
            modes=
            for m in $order; do modes="$m $modes"; done
        fi
        first=yes
        for m in $modes; do
            echo "round $round $clip $m" >&2
            "./$m" < "$clip" > "$tmp/test"
            test "$(wc -c < "$tmp/test")" -eq 128064000
            if test "$first" = yes; then
                mv "$tmp/test" "$tmp/reference"
                cmp -n 96048000 -i 0:32016000 "$tmp/reference" "$tmp/reference"
                first=no
            else
                cmp "$tmp/reference" "$tmp/test"
            fi
        done
        order="${order#* } ${order%% *}"
    done
done
