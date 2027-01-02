# Apple Silicon performance-core run

[All 15 results](results.md) · [Raw counters and hashes](performance.json) · [Escape disassembly](escape.asm) · [Backend source](../../src/arch/byte_tables.h)

See the [current 15-workload report](q8-full-stream/merged/results.md) and [ARM64 compositing and lookup study](../../study/apple_groups/README.md). This report covers the URI escape change. Later studies cover [Q8 stores](q8/README.md), [NGINX hashing](hash/README.md), [FFmpeg SAD load order](sad/README.md) and [OpenCV Sobel gradients](sobel/README.md). The [Q8 cleanup study](q8-loads/README.md) covers short inputs. The [full 256-block loop](q8-wide/README.md) uses four-register loads and stores. The [staggered load schedule](q8-ahead/README.md) starts a read from the next pair early and handles one-block calls directly. The [short-input study](q8-middle/README.md) examines a direct pair and the remaining groups of eight, four, two and one. The [eight- and 31-block study](q8-tail/README.md) covers load scheduling and the worker repeat loop. The [fixed-offset study](q8-eight/README.md) compares paired loads on both planes with the earlier streaming cleanup. The [31-block study](q8-31/README.md) measures ten Q8 lengths and compares three generations at 8, 31 and 256 blocks.

The [current Q8 loop](q8-full-stream/README.md) carries the next input pair across each 16-block iteration and handles the last group without reading ahead. Its [four rotating rounds](q8-full-stream/results.md#rotating-worker-order) cover 8, 15, 31 and 256 blocks.

The [earlier 256-block study](q8-throughput/README.md) compares carrying one load across the midpoint with restarting the load sequence after each store. It includes a [three-generation repeat](q8-throughput/results.md#three-ftftlc-generations) at 8, 31 and 256 blocks.

The [eight- and 31-block comparison](q8-pairs/README.md) measures shorter load sequences for both cleanup paths and checks the full 256-block loop against the previous assembly.

The [standalone 15-block study](q8-fifteen/README.md) compares both entries to the shared finish and checks the eight-block body and full loop against prior main. The [eight-block load order study](q8-short-loads/README.md) compares the new schedule with both earlier builds and reports CPU time separately from cycles.

## NGINX URI escaping

The [C worker](../compute/kernels.c) applies the NGINX URI component rules to 8,192 bytes. It emits 12,432 bytes plus a length word. Of the 8,192 inputs, 2,120 expand to a percent sign and two hex digits. The [fixture](../compute/fixtures.py) includes every byte value, ASCII paths, query strings and UTF-8. Python's URI quoting function supplies the reference. These are repeated calls on resident data. The test measures one compute kernel and excludes HTTP processing and network I/O.

The [measured loop](results.md#nginx-escape) used **48.4% less CPU time, 48.4% fewer cycles and 51.3% fewer instructions** than prior FTFTLC. Its median dropped from 4.3687 to 2.2545 µs. The median absolute deviation was 0.58% of the new median. The workers received about 57–58% of wall time as process CPU time during the selected intervals.

The result also held across all three escape rounds before filtering by core placement. Across all 30 intervals per compiler, the slowest new FTFTLC interval averaged 2.308 µs per call. The fastest prior FTFTLC, Clang and GCC intervals averaged 4.281, 4.729 and 5.076 µs respectively.

### Where the old loop spent work

* [Apple Clang 21](escape.asm#L205) advances the source with a post-indexed byte load. It indexes an eight-word bitmap, shifts a word by the input value and uses `TBZ` to skip expansion. The escaped path loads both hex digits and issues three byte stores.
* [GCC 16.2](escape.asm#L275) uses `UBFX` to find the bitmap word. It prepares a one-bit mask, both extra output indices and the digit indices before `TST` and `B.NE`. Its plain path uses one store.
* [Prior FTFTLC](escape.asm#L147) had already folded the bitmap into a byte predicate. A second `LDRB` feeds `CBNZ`. It still branches for each input, extracts the two nibbles and fetches two digits on the escape path.

### How the new loop works

The macOS ARM64 backend at `-O3` recognizes an unsigned byte load followed by two possible appends. One arm copies the input. The other appends a constant prefix and two bytes selected by the high and low nibbles. It checks both loop counters, the destination subscripts, the common upper bound and the order of memory operations. The bitmap and digit table must be immutable. The transformation uses the program's constants and works with other prefixes, alphabets and bitmaps.

Each packed 32-bit entry holds up to three bytes in little-endian order and the output length in the high byte. For example, a slash maps to `25 32 46 03` in memory. An unescaped letter uses just its low byte and a length of one. The new table takes 1 KiB in addition to the scalar predicate. The measured function grew from 53 to 128 instructions, including guards, register saves and the tail.

The [eight-byte loop](escape.asm#L43) has 43 instructions and one loop branch. Eight byte loads feed eight indexed word loads. A first experiment advanced the cursor after every store with a shifted add. That kept all eight additions on one dependency chain. Computing lengths in pairs made the loop faster in short trials despite retiring more instructions. The [first pair](escape.asm#L59) illustrates the schedule.

```asm
lsr w24, w5, #24           // length of the first output
add w25, w24, w4, lsr #24  // length of the pair, independent of the cursor
add w24, w7, w24           // position of the second output
str w5, [x9, w7, uxtw]
str w4, [x9, w24, uxtw]
add w7, w7, w25            // one cursor update per pair
```

The cursor now feeds four additions per eight inputs. This schedule removes the per-byte decision in the main loop. The counters measure the overall change in instructions, cycles and CPU time. They do not measure branch misses or isolate their cost.

### Bounds and overlap

Each unaligned word store can temporarily write up to three bytes past its own output. Every later iteration writes at least one byte, so processing only `(n - 3) & ~7` inputs in the fast path leaves 3–10 scalar iterations to overwrite those bytes. The last wide store fits inside the final output even for all-plain text. No spare padding is required.

The [entry guard](escape.asm#L9) requires at least 11 inputs, a 32-bit cursor large enough for `3*n` bytes, and disjoint input and maximum output ranges after masking pointer tags. Otherwise the scalar loop handles the entire input in source order. The [differential tests](../compute/edges.c) compare full buffers with Clang at `-O0`, including canaries, in-place expansion, partial overlap in both directions, unaligned inputs, a second alphabet, mutable digits, a different low-nibble mask and every length through 49. The [code generation test](../compute/check-macos.sh) checks for paired length additions in both immutable cases.

## Measurement

The [optimized compiler](https://github.com/mitgor/ftftlc/commit/2892df214146234cd8312debdcb2a0bd023a618e) is compared with [main before this change](https://github.com/mitgor/ftftlc/commit/73b1d4c1178f6cff45516178b3b0c92c1eaf04c2). The same Mac ran the new compiler's workers, that control, upstream FTLC 0.5.9, Apple Clang 21 and GNU GCC 16.2 at `-O3`. Both FTFTLC builds print the same version string. The raw file records separate compiler and worker hashes.

Comparing the prior and new FTFTLC disassemblies with `otool -tvV` showed identical instruction listings for the original ten workloads and the C++ worker. Small timing changes there reflect run variability.

The [controller](measure.py) checks the standard smoke run's binary, source and fixture hashes, then calls the unchanged [standard measurement function](../native10/run.py). Each round runs the five workers concurrently, rotating launch order. Each worker warms up for three process CPU seconds and measures ten intervals of at least two CPU seconds each. It checks the reference output before and after timing and checks the return sum for every batch.

macOS controls thread placement. The [process counters](../suite/counters.c) give the P-core and total retired instruction deltas for each interval. For each workload and compiler we take the first ten intervals with at least 99% of instructions on P cores. If any compiler falls short, all five run again, up to ten rounds. Selection uses only the counters and chronological order. The raw file retains every round. The threshold allows brief migration, and qualifying intervals can come from different rounds. Other processes were active on this machine. Frequency and scheduling can vary, so small gaps within the reported variability warrant caution.

## Reproduce

From the checkout root, prepare the [standard suite prerequisites](../README.md#standard-native-suite). To include the prior compiler, build it in a separate worktree.

```sh
git worktree add --detach build/apple-before 73b1d4c
sh build/apple-before/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/apple-before/build/ftftlc
sh benchmarks/compute/check-macos.sh
python3 benchmarks/apple/measure.py
python3 benchmarks/apple/publish.py --local
```

The local run writes `build/standard/performance.json` and `build/standard/performance.md`. To verify the published report on any host, run `python3 benchmarks/apple/publish.py`. It checks the fixture hashes against the archived suites, validates every interval and regenerates the tables in memory. To inspect the measured loop locally use `otool -tvV build/standard/c/ftftlc`. The stripped FTFTLC function starts with the 8,192-byte limit check following NGINX hash.
