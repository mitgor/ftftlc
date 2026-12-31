# NGINX header hashing on the Apple M4 Max

[All 15 results](results.md) · [Paired hash samples](results.md#paired-nginx-hash-cpu-time-in-ns-per-call) · [Measured assembly](loops.asm) · [Raw counters and hashes](run.json) · [Compiler change](https://github.com/mitgor/ftftlc/commit/5a0ec153458c83f303d7c60aa76ab6c4a7bc13eb)

The [C worker](../../compute/kernels.c) hashes 512 length-prefixed HTTP field names per call. Each byte passes through ASCII lowercasing and updates a 64-bit accumulator with `h = h * 31 + c`. The output contains both halves of every hash. This measures the arithmetic on resident data. Request parsing, network I/O and server throughput are outside the test.

Median process CPU time fell from **1.7614 to 1.4878 µs per call** on the M4 Max. The new build used 15.5% less CPU time than the prior build. Its advantage grew from 45.1% to 53.7% against Apple Clang (3.2106 µs) and from 49.3% to 57.1% against GCC (3.4720 µs). The prior build includes the [earlier four-byte optimization](../../../study/apple_neon/README.md#nginx-hashing).

The new build used less CPU time and fewer cycles in all [ten paired samples](results.md#paired-nginx-hash-cpu-time-in-ns-per-call). CPU savings ranged from 14.0% to 15.9%. Including the batches with migrations gave 1.4976 µs for the new build and 1.7688 µs for the prior one. Median retired instructions increased 7.5%, from 39,692 to 42,662, while median cycles fell 14.8%, from 5,969 to 5,087.

### How much does field order matter?

In a [continuous control](results.md#continuous-nginx-hash-control) that included migrations, the new build took 1.5209 µs against 1.7942 µs for the prior build, a 15.2% saving. A [supplemental control](results.md#continuous-nginx-hash-by-length-control) sorted the same 512 names by length, moving each independent reference answer with its input. The saving narrowed to 5.4% (1.5766 versus 1.6670 µs). The cycle advantage also narrowed, from 14.5% to 5.4%.

Sorting keeps the total bytes and tail lengths constant but makes consecutive loop trips more regular. This is consistent with the scalar tail being cheaper when lengths repeat. The two controls ran sequentially under changing system load and recorded 96.7–98.7% P-core instructions across workers. They do not measure branch misses directly. Only the original mixed order contributes to the standard results.

## Reading the machine code

[Apple Clang 21](loops.asm#L224) and [GCC 16.2](loops.asm#L280) both execute ten instructions per input byte in the inner loop. A post-indexed `LDRB` advances the pointer. Both compilers test the uppercase range and select a converted byte with `CSEL`. Clang uses `ORR` for the candidate and GCC uses `ADD`. Each forms 31 times the prior hash with a left shift by five and a subtraction, then adds the byte. Clang stores the result directly with [one indexed 64-bit store](loops.asm#L234). GCC [moves the value into SIMD registers](loops.asm#L290), shifts and interleaves its halves before a 64-bit store.

[Prior FTFTLC](https://github.com/mitgor/ftftlc/commit/bfb3aa2ab6ba94fe4927786d0cf1b74a88d78ab1) already [grouped four bytes](loops.asm#L158) with four independent input loads and four weighted table reads. Three additions combined the contributions. One `MADD` multiplied the previous hash by 31⁴ (923,521) and added their sum. The [last one to four bytes](loops.asm#L174) each required two byte loads, one dependent `MADD`, an increment, a comparison and a branch. The next field's starting offset came from that last loop.

[New FTFTLC](loops.asm#L53) loads one unaligned little-endian word. The full loop still has 16 instructions. `LSR`, `UBFX` and `UXTB` extract the four indices. The lowest weight reuses the scalar byte table. The other three weights use 32-bit entries.

```asm
ldr  w20, [x0, w4, uxtw]       // four input bytes
lsr  w21, w20, #24
ldrb w21, [x8, w21, uxtw]      // last byte, weight 1
ubfx w22, w20, #16, #8
ldr  w22, [x14, w22, uxtw #2]  // weight 31
ubfx w23, w20, #8, #8
ldr  w23, [x13, w23, uxtw #2]  // weight 961
uxtb w20, w20
ldr  w20, [x12, w20, uxtw #2]  // weight 29,791
```

For fields longer than four bytes, the [last word](loops.asm#L69) ends at the original exclusive bound. If only two bytes remain, the first two bytes in this word have already contributed. Three conditional selects suppress any repeated contributions. A five-entry table supplies the multiplier for the number of new bytes. For a six-byte field `abcdef`, the main loop hashes `abcd`. The last load reads `cdef`, and the result is `hash(abcd) * 961 + lower(e) * 31 + lower(f)`. No tail branch depends on whether one, two, three or four bytes remain. The next field uses the known end offset.

### Work per standard call

The [fixture](../../compute/fixtures.py) contains 6,476 payload bytes, including 36 four-byte names and 476 longer names. Both FTFTLC builds execute 1,310 full groups. The following counts come from the field lengths and assembly. They exclude length prefixes, outer control flow and output stores.

| Operation | Prior FTFTLC | New FTFTLC |
|---|---:|---:|
| Scalar byte updates | 1,236 | 144 |
| Final word updates | 0 | 476 |
| Payload load instructions | 6,476 | 1,930 |
| Payload bytes read, including repeats | 6,476 | 7,288 |
| Hash multiply-adds | 2,546 | 1,930 |
| Inner loop branch executions | 2,546 | 1,454 |

The new code reads 812 bytes twice and performs extra selects. It saves 1,092 inner loop branches and 616 dependent hash updates. These counts describe the work performed. The counters do not isolate branch mispredictions or the cost of each load. Short development trials also tested different group widths and keeping the scalar tail. The four-byte word with an overlapping final read gave a better cycle count than simply widening groups.

The table payload falls from 4,352 bytes to 3,348 bytes, including the shared 256-byte scalar table and 20 bytes for powers. The complete C worker shrank from 83,952 to 67,440 bytes on this build. File size also depends on Mach-O layout, page rounding and signing. The hash function itself grew.

## Bounds and correctness

The [compiler pass](../../../src/arch/byte_tables.h) matches a unit-stride unsigned loop with a single byte read, a translation proven for all 256 inputs, and a 64-bit polynomial accumulator. It accepts integer multipliers from 2 through 255. Both the largest weighted byte and the largest multiplier fit in an unsigned word because 255⁴ is below 2³². All sums and hash updates use 64-bit arithmetic.

The new macOS ARM64 path requires a dominating unsigned `start < bound` test. Only the final index and updated accumulator may escape the loop through exit phis. Other grouped loops keep a scalar exit. Lengths up to four stay on the original path. For a longer field the full loop advances by four while its starting position is strictly below `bound - 4`. Its final cursor lies between `bound - 4` and `bound - 1`. Every load is within the field. The store for each field still precedes the next length read, including when input and output overlap.

The [edge tests](../../compute/edges.c) cover lengths 0–255 at four offsets, guard pages, the 16 KiB limit, rejected batches, overlapping writes, nonzero seeds, multiplier 255 and a loop exposing its last translated byte. The [Mac check](../../compute/check-macos.sh) compares all output bytes with unoptimized Clang and checks that the extra live byte forces the scalar exit.

## Measurement

All workers used the unchanged standard sources, fixtures and reference outputs at `-O3`. The [controller](../batches.py) checks the smoke run's compiler and worker metadata and verifies the hashes of the files it uses. Each worker verifies its outputs before and after timing and checks the return sum during every batch. The five workers run concurrently. They warm up for three process CPU seconds and synchronize at the start of each sample.

macOS controls core placement. Other jobs were running. Each batch targets about 5 ms of process CPU time. The [process counters](../../suite/counters.c) must show at least 99% of instructions retired on P cores for a batch to count. The controller accepts batches in order until each sample includes at least two CPU seconds, with no speed cutoff. The report takes the median of ten samples per worker. The [archives](results.md#batches-retained) also retain every excluded batch. The [continuous control](control.json) uses the original timer and includes every interval.

The prior and new native and C++ workers have identical instruction listings from `otool -tvV` after removing the file name. Small differences on those workloads measure run variation. Compare compilers within this run because host conditions differ across studies.

## Reproduce

Follow the [standard suite prerequisites](../../README.md#standard-native-suite) on Apple Silicon. From the repository root, build the prior compiler in its own worktree.

```sh
git worktree add --detach build/hash-control bfb3aa2
sh build/hash-control/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/hash-control/build/ftftlc
sh benchmarks/compute/check-macos.sh
sh study/apple_neon/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py --hash
python3 benchmarks/apple/batch_report.py --hash --local
otool -tvV build/standard/c/ftftlc
```

The local files are in `build/standard/batches/`. On any host, `python3 benchmarks/apple/batch_report.py --hash` verifies the archive and regenerates the tables in memory for comparison with the published results. Omit `--hash` to verify the [earlier Q8 study](../q8/README.md).
