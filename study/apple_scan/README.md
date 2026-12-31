# Apple Silicon code generation for heapsort, JSON and gzip

[All ten workloads](https://github.com/mitgor/ftftlc/blob/ba3cfb6bb373300cea467c62b77dabfa145b6c1e/study/windows/results/summary.md) · [Raw M4 Max counters](https://github.com/mitgor/ftftlc/blob/ba3cfb6bb373300cea467c62b77dabfa145b6c1e/study/windows/results/apple.json) · [Paired compiler samples](paired.json) · [Compiler changes](https://github.com/mitgor/ftftlc/commit/b74e4a827d623bb9607af54f5b68daeead07cf83)

This study records [PR #3](https://github.com/mitgor/ftftlc/pull/3). See the [subsequent lookup and decimal measurements](../apple_probe/README.md) for the current compiler.

On an Apple M4 Max, the revised compiler used 3.226 µs to scan a JSON document, 8.954 µs to sort 1,024 keys and 50.396 µs for four gzip round trips. It had the lowest median process CPU time on nine of ten workloads and the lowest retired instruction count on eight. Clang led lookup. The 0.11% CPU gap to FTLC on decimal was smaller than FTFTLC’s 0.30% median absolute deviation.

| Task | FTFTLC CPU | Best competing CPU | Less CPU time | FTFTLC instructions | FTFTLC cycles |
|---|---:|---:|---:|---:|---:|
| Heapsort | 8.954 µs | FTLC 9.798 µs | 8.6% | 168,896 | 34,784 |
| JSON scan | 3.226 µs | Clang 11.174 µs | 71.1% | 51,717 | 12,539 |
| Gzip | 50.396 µs | GCC 121.853 µs | 58.6% | 654,076 | 196,852 |

On heapsort, Clang retired 169,102 instructions, only 0.12% more than FTFTLC. Yet it took 44,152 cycles versus 34,784. A load that depends on a just-selected index can delay the next comparison even if it costs only one instruction. The assembly below shows how the compiler removes that dependency. The counters measure the whole task, so they cannot assign a precise cycle saving to one instruction.

## Isolating the change

The earlier M4 Max results came from a different scheduling and clock regime. To test the compiler changes directly, we also ran the worker from [merged PR #2](https://github.com/mitgor/ftftlc/commit/1baeb38ddc314294e486380ca384b1bca1b193d7) alongside the new worker. Each row gives the **reduction** in the median per task relative to that control. The workers used identical inputs, a three CPU-second warmup and ten samples of at least two CPU seconds each. Every batch checked the return value. The harness also checked full outputs before and after timing.

| Task | CPU time reduction | Cycle reduction | Instruction reduction |
|---|---:|---:|---:|
| Heapsort | 8.33% | 8.35% | 4.03% |
| JSON scan | 68.29% | 68.36% | 66.56% |
| Gzip | 7.66% | 7.34% | 4.71% |

Within each pair, the scheduled share differed by less than 0.7 percentage points. Both workers retired at least 98% of instructions on performance cores. The control worker matched the previous report’s SHA-256. The new worker matched the four-compiler run. The three other compilers produced the same worker hashes as in the previous report.

The two-worker experiment and the four-compiler comparison have different contention. Compare within an experiment. These are repeated, cache-resident inputs with no affinity or frequency lock. Changes in clock speed, core assignment, branch history and memory pressure can affect CPU time. The [CSV](https://github.com/mitgor/ftftlc/blob/ba3cfb6bb373300cea467c62b77dabfa145b6c1e/study/windows/results/native.csv) includes elapsed time, median absolute deviation, clock rate inferred from cycles per CPU nanosecond and performance-core instruction share.

## What changed in the generated code

The passes examine control flow, types and data dependencies. They do not look up source names or fixture values. The excerpts below come from the optimized Mach-O worker. Labels replace branch addresses.

### Heapsort on 1,024 unsigned keys

The [shared pass](../../src/arch/selected_load.h) forwards both the winning child index and its loaded value. The parent comparison no longer waits for an indexed reload of the winner. The previous iteration already checked the next left index. Carrying it forward avoids recomputing it from the parent. When both incoming bounds checks establish adjacency, the compiler sets `x14 = x2 + 4` before the descent. Both children can then use the same scaled index.

```asm
add  w8, w13, #1
ldr  w7, [x2, w13, uxtw #2]
cmp  w8, w9
b.hs single_child
ldr  w6, [x14, w13, uxtw #2]
cmp  w7, w6
csel w8, w8, w13, lo
csel w7, w6, w7, lo
```

The guard keeps the second load inside the valid range. The two-child case falls through. A trial with the Windows small-heap branch was slower on this fixture, so the Apple path uses two conditional selects at every depth. The Windows cutoff remains specific to x64.

### JSON structural offsets

The [quoted scan](../../src/arch/quoted_scan.h) processes 32 bytes per block. The test scans 13,474 bytes and writes 2,081 punctuation offsets outside strings. It does no syntax validation or object construction.

```asm
ldp      q25, q26, [x19]
cmeq.16b v27, v25, v17
cmeq.16b v28, v26, v17
// Further comparisons and ORs combine the punctuation classes.
and.16b  v27, v27, v16
and.16b  v28, v28, v16
addp.16b v27, v27, v28
addp.16b v27, v27, v27
addp.16b v27, v27, v27
fmov     w19, s27
```

NEON comparisons produce all-zero or all-one bytes. A repeating vector of weights 1 through 128 in powers of two assigns each lane a unique bit within each group of eight. Three pairwise additions pack the 32 results into four bytes without carries. The same operation produces masks for quote and escape characters.

The Windows and Apple paths share the scalar mask logic. Addition detects odd escape runs and prefix XOR tracks quoted spans across blocks. Clearing the lowest set bit after each store emits offsets in order. Overlapping buffers, short tails and ambiguous escapes outside a string use the original scalar code. An ambiguous block resumes before any offsets for that block are written.

### Gzip on four 4 KiB inputs

One task encodes and decodes each of four blocks using the [pinned fixed-Huffman implementation](https://github.com/mitgor/ir960/blob/34ad6790870142b133899958ed8d2f70cf93d54b/ports/rtems/gzip/codec.c). The previous compiler already processed 32 bytes with four `crc32x` instructions. Two other costs remained.

* The [inliner](../../src/ir/inline.cpp) now considers a bounded, nonconstant argument that controls branches in a modest acyclic helper, even when the hot call has just been exposed inside a loop. The literal path loads a byte with `ldrb`, compares it with 144, and uses `rbit` and a shift by 23 or 24 to reverse nine or eight bits. The wider symbol path still calls the helper.
* The [CRC pass](../../src/arch/a64/crc32.h) proves the complete reflected IEEE polynomial recurrence, the 256-entry range and a single ordinary table store. It rejects escaping loop values. It copies a 1 KiB pooled constant in 16 steps. This preserves the caller-visible table and the lookup for an odd tail byte.

```asm
ldp q16, q17, [x12]
ldp q18, q19, [x12, #0x20]
stp q16, q17, [x11]
stp q18, q19, [x11, #0x20]
```

There is a space cost. Across the complete worker, Mach-O `__text` grew from 29,268 to 30,068 bytes and `__TEXT,__const` from 1,004 to 1,996 bytes. Both files occupied 83,952 bytes on disk.

## Reproduce

Check out `ba3cfb6` and follow the [macOS instructions](https://github.com/mitgor/ftftlc/blob/ba3cfb6bb373300cea467c62b77dabfa145b6c1e/study/windows/README.md#macos) from the repository root. The run uses macOS 27.2.1, FTLC 0.5.9, Apple Clang 21.0.0 and Homebrew GCC 16.2.0. The worker build uses plain `-O3 -Ibuild` with each compiler's default CPU target.

For the paired test, first build commit `1baeb38` in a separate checkout with the same prepared codec. Compile the worker there with `FTLC_NOCACHE=1 build/ftftlc -O3 -Ibuild benchmarks/native10/worker.c -o build/cycles/ftftlc` after creating the output directory. Copy that executable to `build/apple-next/baseline` in this checkout. The four-compiler run supplies the current binary and counter library. Run `python3 study/apple_scan/compare.py --run` to collect fresh samples under `build/apple-next`. With no arguments the script checks the archived samples and worker hashes offline.

The following additional tests run separately from timing. The [codec test](check.c) checks every length from 0 through 4,096 against a bitwise CRC reference with three table placements, including overlap. It also checks 1,092 round trips and compares the concatenated member bytes with scalar Clang.

```sh
set -e
export FTLC_NOCACHE=1 FTLC_VERIFY_IR=1
D=build/apple-next
mkdir -p "$D"
build/ftftlc -O3 benchmarks/native10/regress.c -o "$D/regress"
"$D/regress"
build/ftftlc -O3 -Ibuild study/apple_scan/check.c -o "$D/check"
clang -O0 -Ibuild study/apple_scan/check.c -o "$D/ref"
"$D/ref" > "$D/expected"
"$D/check" > "$D/actual"
cmp "$D/expected" "$D/actual"
size -m "$D/baseline" build/cycles/ftftlc
llvm-objdump -d --no-show-raw-insn build/cycles/ftftlc
```
