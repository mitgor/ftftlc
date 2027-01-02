# Raspberry Pi 5 on 64-bit Linux

See the [0.5.0 results](../release05/results.md) for all 15 workloads against upstream FTLC 0.6.2, Clang and GCC. The studies below preserve their original versions and inputs.

The [BCM2712](https://www.raspberrypi.com/products/raspberry-pi-5/) has four Cortex-A76 cores, 512 KiB of L2 per core and a shared 2 MiB L3. This port builds Linux user programs. It uses the existing little-endian AArch64 Linux ABI and runtime, including unsigned plain `char`, static ELF or `-pie`, and the page size supplied by the kernel. The [ARM64 Linux limitations](../../docs/targets/a64-linux.md) still apply, including limited inline assembly and no `<arm_neon.h>`.

The [0.3.0 release](https://github.com/mitgor/ftftlc/releases/tag/v0.3.0) includes `ftftlc-rpi5` for macOS ARM64, Linux ARM64 and Linux x64. Pick the archive for the computer running the compiler. On the board, unpack the Linux ARM64 archive and run `./ftftlc-rpi5 -O3 hello.c -o hello` followed by `./hello`. The [earlier board measurements](results/latest/summary.md) cover the updated compiler after 0.3.0. The [pre-release measurements](results/blocks/summary.md) remain available.

## Offline ADS-B studies

The [portable cached FIR](fir/independent.md) used 2.47% less median process
CPU than the installed NEON library on 94 independent windows with exact
FP32 output. Its paired dot products are enabled by the Cortex-A76 profile
at `-O3`. [Stream1090](stream1090/independent.md) used 15.2% less CPU
on a separate decoder replay and matched all 2,466 ordered payloads and
timestamps. Add `-flane-masks` for the decoder's experimental bit extraction
and I/Q conversion passes. Timing results cover individual processing stages.

## Build and run

Run these commands from the checkout root on 64-bit Raspberry Pi OS, another ARM64 or x86-64 Linux host, or Apple Silicon macOS.

```sh
sh build.sh --rpi5
printf '#include <stdio.h>\nint main(void) { puts("Hello, Pi 5"); }\n' > build/hello.c
build/ftftlc-rpi5 -O3 build/hello.c -o build/hello
```

The compiler runs on the machine that built it. Run `./build/hello` on the Pi, copying the executable there first when cross-compiling. This build has its own output directory for generated files and leaves the normal driver and ILP32 exporter in place.

On ARM64 Linux the regular driver can also select the profile.

```sh
sh build-linux.sh
build/ftftlc -O3 -mcpu=rpi5 study/rpi5/runtime.c -o build/check
./build/check
```

Use the CPU option at both compilation and link time. FTFTLC defers machine code generation until the final link.

| Option | Selection |
|---|---|
| `-mcpu=rpi5` or `-mcpu=cortex-a76` | Cortex-A76 tuning, NEON dot products, IEEE CRC32 and direct LSE atomics |
| `-mcpu=native` on ARM64 Linux | Read [Linux hardware capabilities](https://docs.kernel.org/arch/arm64/elf_hwcaps.html) for each extension. Select the A76 schedule when Linux permits a CPU ID read and MIDR identifies Cortex-A76. |
| `-march=armv8-a` | Portable default of the regular Linux driver. Atomics select LSE or load-exclusive/store-exclusive at runtime. |
| `-mcpu=rpi5+nodotprod+nocrc+nolse` | Keep A76 tuning, disable dot products and CRC, and restore runtime atomic dispatch |

The last CPU or architecture option sets the base. Append `+dotprod`, `+crc`, `+lse` or their negative forms in order. The Linux driver defines `__ARM_FEATURE_DOTPROD`, `__ARM_FEATURE_CRC32` and `__ARM_FEATURE_ATOMICS` when those instructions are guaranteed. An explicit Pi target assumes all three features unless overridden. Use the portable profile for older boards.

## Code generation

The [Arm Cortex-A76 Software Optimization Guide](https://documentation-service.arm.com/static/61c1f57d2183326f217720de) describes two 128-bit load paths, two vector pipelines, two-cycle dot products and 64-byte cache lines. The schedules below use those properties without assuming aligned user buffers.

* For independent 32-byte products, the [byte-window pass](../../src/arch/a64/byte_windows.h) reads two blocks per plane in ascending pairs and alternates the two `SDOT` or `UDOT` destinations. Pairwise adds form four outputs per vector store.
* For 256-byte block sums of absolute differences, the loop interleaves four independent results. Eight `UABD` operations precede eight `UDOT` operations. The overlap and length guards preserve scalar behavior for unsafe ranges and tails.
* The [runtime copy loops](../../src/arch/a64/codegen.cpp) interleave six load/store pairs per 192 bytes using fixed offsets, with separate forward and backward paths for `memmove`. The existing short loop handles the remainder. Size optimization omits this extra unrolling.
* In [binary heap descent](../../src/arch/selected_load.h), the A76 loop checks that both children exist before loading the pair. While the loads are outstanding, it forms both possible next left indices, `2 * left + 1` and `2 * left + 3`. One comparison selects the value, index and next left index. When the pair check fails, equality with the reduced bound identifies a final single child.
* At `-O3` the profile also enables guarded FIR and histogram transformations, shared image differences, packed fields, byte tables, quoted scans and radix loops. The histogram can require 3 KiB of extra stack. Recognized reflected IEEE updates can use `CRC32X` on 64-bit chunks.

### Heapsort on Cortex-A76

The [initial run](results/heap-before.json) put the fork behind upstream FTLC on heapsort. In the previous inner loop, the next pair of loads depended on selecting the child index and then shifting and incrementing it. On the board, branching on the larger child made the loop slower in exploratory tests. The selected implementation keeps the comparison branchless and moves the index arithmetic earlier.

This was the two-child loop in the first experiment with the [standard worker](../../benchmarks/native10/worker.c), with local labels for branch destinations. `x2` and `x14` point to the heap and one word past its base. On entry `w13` holds the left index and `w8` holds the bound minus one.

```asm
pair:
    ldr    w7, [x2, w13, uxtw #2]
    lsl    w6, w13, #1
    add    w5, w6, #3
    ldr    w4, [x14, w13, uxtw #2]
    cmp    w7, w4
    csinc  w6, w5, w6, lo    // next left index
    cinc   w5, w13, lo       // winning child index
    csel   w13, w4, w7, lo   // winning value
    cmp    w13, w12
    b.ls   done
    str    w13, [x2, w11, uxtw #2]
    cmp    w6, w8
    mov    x11, x5
    mov    x13, x6
    b.lo   pair
```

The entry test already proves `left < bound`, so subtracting one from the unsigned bound is safe. The loop continues only if the next left index is below that reduced bound. Otherwise the original bound decides between a single child and completion. The native worker executable grew by 64 bytes.

### Four-workload follow-up

The [Pi 5 rerun](results/four/summary.md) compares all 15 workloads. A [separate comparison](results/four/control.json) measures these changes against the starting checkout. Both runs used the original benchmark sources. Each optimization is enabled by the Cortex-A76 profile.

During tuning, [short probes](results/four/probes.csv) recorded seven batches of roughly 40 ms per worker, running the previous build and then the optimized build in each round. Each row gives per-call process CPU nanoseconds and user-mode Linux perf counts for cycles, instructions, branch misses and cache misses. The binaries matched the sustained two-worker comparison by SHA-256. Fluid went from 144 to 10 median branch misses per call. Varints stayed at about 33, which favored reducing work on each decoded value. The sustained tables exclude these short probes.

* **[FIR](../../src/arch/a64/word_loops.h)** checks mirrored weights after proving the destination is disjoint from both input ranges. Equal pairs let the compiler add their samples before multiplying. The distributive law holds modulo 2³² even for full-width data. The 8- and 16-tap paths group taps by lane to reuse overlapping windows. On the symmetric 16-tap fixture, cycles fell 48% with nearly unchanged instruction count. Asymmetric coefficients keep the general vector loop.
* **[Varints](../../src/arch/base128.h)** places a store and loop test at each terminating byte. Continuations skip the index update for shorter values. The loop issues each byte load only after checking the previous continuation flag. The scalar recurrence handles the last few bytes and long continuations. Instructions fell 18.3%.
* **[Fluid](../../src/arch/scatter_slp.h)** converts the branches selecting destination addresses to conditional selects and shares the wrapped indices. Reducing branch misses alone saved about 3% in short trials. The loop now starts the next cell's reduction and divisions before the current stores. The compiler requires disjoint input and output planes, a fixed power-of-two row width and ordinary floating-point mode. The last lookahead wraps to column zero. The arithmetic order within a cell stays unchanged. Cycles fell 19.9% despite 5.3% more instructions.
* **[Block SAD](../../src/arch/a64/byte_windows.h)** keeps four adjacent differences together. On the 256-byte path a single dot-product accumulator saved a zero initialization and a merge per block. The board measured 64 fewer instructions per 32 blocks and 3.1% fewer cycles.

### Lookup, histogram and SAD

The [paired measurements](results/lookup/control.json) compare the starting checkout with the tuned compiler. Rebuilding the measured tree with just these three changes removed reproduced both baseline worker binaries byte for byte. The benchmark sources and fixtures stayed unchanged.

The [short trials](results/lookup/probes.csv) ran the two builds in alternating order for eight rounds of about 40 ms per worker. Each row gives process CPU nanoseconds and grouped user-mode hardware counts per call. The trials used the same worker binaries as the paired measurements. The [sustained report](results/lookup/summary.md) uses separate, longer samples.

* **[Lookup](../../src/arch/a64/record.h)** computes the next five byte offsets from one origin, so each addition can proceed without waiting for the preceding mask. For a table with ten index bits, retry `j` uses `((hash >> 19) + 8*j) & 0x1ff8`. The low three bits cannot carry into the index when adding a multiple of eight. Each access still follows the preceding key and empty-slot checks. Narrower or noncontiguous masks retain the original recurrence. Branch misses varied widely in short trials. The sustained comparison showed 13.7% fewer cycles with the same instruction count. CPU time fell 13.8%, compared with 9.0% in the [earlier two-array build](results/lookup/two-bank-control.json). The lookup instructions were identical but moved within the executable when the histogram changed. The measurements do not isolate the effect of code placement.
* **[Histogram](../../src/arch/a64/word_loops.h)** compares the first eight bytes with the next eight after checking length and overlap. A match at any corresponding position suggests that a few bins may receive many updates. In that case four arrays reduce dependencies between successive increments. Otherwise two arrays and a 16-word loop reduce clearing, merging and loop overhead. Both paths use the same 3 KiB stack allocation and scalar tail. On the standard input the adaptive version saved 1,335 instructions and 5.2% of cycles per call. Inputs shorter than 512 words and overlapping ranges keep the scalar loop.
* **[Block SAD](../../src/arch/a64/byte_windows.h)** takes 32 bytes from each plane of four independent 256-byte blocks. Eight vector differences feed four dot-product accumulators in the same order twice, separating consecutive updates to each result. The instruction count stayed at 1,655 per call and cycles fell from 604 to 583. Existing range checks and scalar tails still apply.

A fixed two-array loop looked good on the standard histogram, but cost 46,128 cycles per call on a one-bin input compared with 28,795 previously. The adaptive loop took 28,198 cycles there. The [six input distributions](results/lookup/summary.md#histogram-sensitivity-to-repeated-values) use the same 4,096 words with progressively fewer low bits retained in each byte. The sample is a heuristic and may mispredict if the data changes within a buffer.

### Heapsort, composite, varints and fluid

The [paired run](results/blend/control.json) used a fresh build of the starting checkout. Its worker matched the [previous suite](results/lookup/final.json) byte for byte. The benchmark sources, inputs and reference outputs stayed unchanged. The [counter trials](results/blend/summary.md#hardware-counters-during-tuning) also measured branch and cache misses in short alternating runs. After the suite began, additional prefetch and span-tracking edits landed in the local working tree. Rebuilding the updated sources produced identical binaries for all 15 workloads.

* **[Heapsort](../../src/arch/selected_load.h)** issues both child loads together, then forms the two candidate indices. Selecting the winning child with `CINC` before `CSINC` lets the latter reuse the left-index register. This removes one register move per successful descent. Unrolling the descent increased branch misses in short trials. The selected schedule keeps a single loop with the original bounds checks. Retired instructions fell 5.2% and cycles fell 2.4%.
* **[Composite](../../src/arch/rgba.h)** processes 16 disjoint pixels per iteration. `TBL` copies each pixel's alpha into all four byte lanes. `UMULL` and `UMLAL` form the two weighted products and sum them in 16 bits. For a sum `t` from 0 to 65,025, `URSHR` computes `(t + 128) >> 8`. Adding that correction to `t` with `RADDHN` and `RADDHN2` reproduces the original rounding and packs the channels. Short inputs, overlaps and tails keep the scalar path. The sustained run used 53.9% fewer cycles.
* **[Varints](../../src/arch/base128.h)** places successive byte loads on the fall-through path. The decoder branches to an output store when the continuation bit is clear. The terminating byte needs no mask and can be shifted directly into the result with `ORR`. No byte is read across an unchecked continuation. The existing recurrence handles tails and long continuations. Cycles fell 20.2%.
* **[Fluid](../../src/arch/scatter_slp.h)** tests the row's boundary conditions once. When all are false the inner loop omits the address selections, factors out row offsets and shares column indices across stores. Boundary rows keep the checked address expressions. Scheduling the next cell's reduction before the last vector operations overlaps independent arithmetic while preserving each cell's floating-point order. The extra loop increases code size. Instructions fell 25.3% and cycles fell 4.7%.

### Lookup recovery and loop scheduling

[Paired timings](results/recovery/control.json) compare the four changes below against the checkout that showed the [lookup regression](results/blend/summary.md#lookup-regression). The [second lookup comparison](results/recovery/recovery.json) uses the pre-regression worker, verified by SHA-256. The benchmark programs, inputs and reference outputs stayed unchanged. Different placements of the same instructions produced different timings during tuning, so each comparison uses the final, linked workers.

* **[Lookup](../../src/arch/a64/record.h)** carries the 32-bit query index starting at the array offset and uses a post-indexed store for each output. The entry guard proves a positive count. Comparing the incremented index with the offset plus the count works even when either addition wraps. The compiler checks the uses of the old index before changing it. It keeps every probe behind the preceding mismatch test. For a full mask and a matched query loop, the [backend](../../src/arch/a64/codegen.cpp) aligns the loop to 32 bytes and emits ten retries per group. In the native worker the instructions from the query load through the first mismatch branch fit in that span. Shorter groups and unaligned loops varied with branch misses. The sustained comparison saved 2,092 instructions per call. Median CPU time fell from 8.9954 to 8.3293 µs. The separate comparison against the older worker measured 8.4388 and 8.3243 µs, a small difference.
* **[Histogram](../../src/arch/a64/word_loops.h)** samples the first two eight-byte words after the length and alias checks. Matching bytes at corresponding positions select four counter arrays. If all corresponding pairs agree in their high two bits, two arrays handle the narrower distribution. Otherwise the loop updates the destination directly in 32-word batches. It visits two bytes at a time from successive registers and skips scratch clearing and merging. Each path handles the same input and shares the scalar tail. The [nine distributions](results/recovery/summary.md#histogram-sensitivity-to-repeated-values) show the sensitivity to repeated values. This sample can misclassify data.
* **[Heapsort](../../src/arch/selected_load.h)** puts the single-child block out of line. When the loop exits, the next index is already at least the bound minus one. Equality is the only case where a child remains. The A76 code reuses the flags from the pair check and avoids a second comparison. It still checks for a right child before loading it.
* **[Block SAD](../../src/arch/a64/byte_windows.h)** groups eight results for 256-byte blocks when distinct global arrays have space. Each set of four reductions starts the first two differences after the third block's loads. Eight differences feed the four accumulators twice. This shortens the live ranges of the input vectors. Larger displacements require more single loads, so instructions increased from 1,655 to 1,895 per call even as cycles fell. Up to seven blocks can remain for the original tail. Other buffers retain the four-block threshold.

The native worker grew from 29,824 to 32,000 bytes and the C compute worker from 22,208 to 23,296 bytes. The C++ worker was unchanged. These are sizes of the complete executables.

### Lookup, histogram, SAD and Q8 dot

The [paired measurements](results/blocks/control.json) compare the integrated Pi port on main (`7744d4a`) with the tuned compiler (`6af77b5`). Both builds used the same benchmark programs and inputs. The [four-compiler run](results/blocks/summary.md) used the same tuned binaries. We checked all three against an independent cross-build by SHA-256.

* **[Lookup](../../src/arch/a64/record.h)** aligns the collision loop to 32 bytes separately from the query loop. The first 20 retries in each group have distinct branch sites. A longer run starts the next group with the carried offset. Every key load still requires a mismatch on the preceding nonempty key. In short trials, aligning the retry loop reduced branch misses more consistently than increasing the unroll count alone. Groups of 40 or more retries gave little additional benefit for the extra code.
* **[Histogram](../../src/arch/a64/word_loops.h)** advances a pointer by 128 bytes per direct update batch and compares it with the end of the last complete batch. It takes one byte from each of 16 registers before moving to the next byte position. This spreads the extracts across independent words. The two-bank and four-bank schedules, alias check and scalar remainder are unchanged. The [distribution sweep](results/blocks/summary.md#histogram-sensitivity-to-repeated-values) measures the effect of repeated values.
* **[Block SAD](../../src/arch/a64/byte_windows.h)** handles 16 blocks per trip when the length is bounded and the arrays are provably separate. Loads and the first four differences start before clearing the four accumulators. A four-block loop handles complete quartets left over, including when fewer than 16 blocks fit. At most three blocks reach the original loop. Forcing more paired loads by rebasing the pointers reduced the instruction count but cost cycles on this board.
* **[Q8 dot](../../src/arch/a64/byte_windows.h)** uses 32 blocks per trip for bounded, distinct planes. The loop issues a load pair from each plane for one block, then repeats for a second block. Each accumulator is cleared immediately before its first dot. Pairwise adds form four results per vector. Deferring the stores lets the backend store two vectors per instruction. The existing quartet, pair and single-result paths handle shorter runs and remainders. A rejected alias check still takes the original loop.

In ten sustained paired samples per worker, median process CPU time fell by 10.3% for lookup, 2.2% for histogram, 1.7% for SAD and 2.0% for Q8 dot. All four median user cycle counts fell. SAD used 6.4% more instructions because large offsets require separate loads, while Q8 retired 4.5% fewer instructions. In the [block count sweep](results/blocks/summary.md#effect-of-block-count), one-block calls cost about three extra user cycles for SAD and one extra cycle for Q8. At 16 blocks Q8 cost 9.9% more cycles. At 15 blocks it used 28.0% fewer. The two-bin histogram also used 0.8% more cycles in its short trial. These measurements include dispatch and setup.

The complete native worker grew from 32,000 to 32,256 bytes, the C worker from 23,232 to 26,176 bytes and the C++ worker from 16,768 to 17,344 bytes. The [short counter trials](results/blocks/probes.csv) repeat the final schedules after the sustained run. The same fixture is used repeatedly, so branch prediction on other input streams can differ.

### Short inputs and Cortex-A76 scheduling

The [paired comparison](results/short/summary.md#effect-of-the-cortex-a76-optimizations) used main at `3d0c618` and the optimized build at `c29a8c4`. Every optimized sample took less CPU time per call than every starting sample for each of the four workloads. The [four-compiler run](results/short/summary.md) used the same optimized executables. All benchmark sources, fixtures and reference outputs stayed unchanged.

* **[Lookup](../../src/arch/a64/record.h)** advances the query and result pointers with post-indexed loads and stores. For a nonzero bias and positive query count, the last subscript fits in 32 bits when `count <= 0u - bias`. Larger counts use a compact copy of the indexed loop. Both paths preserve the order of query loads and result stores, including when a result overwrites the next query. The fast path gives 32 consecutive retries separate branch sites and keeps each load behind the preceding mismatch check. Median instructions fell from 56,834 to 54,780 per call and CPU time fell 5.6%.
* **[Histogram](../../src/arch/a64/word_loops.h)** prepares three counter addresses at a time for direct updates. It completes each increment before loading the next counter because two or more bytes can select the same bin. The last two bytes of a 128-byte batch use the same ordering. The two-array and four-array paths are unchanged. Median CPU time fell 0.4% on the standard input. The [nine distributions](results/short/summary.md#histogram-sensitivity-to-repeated-values) show how the results vary with repeated bytes.
* **[Block SAD](../../src/arch/a64/byte_windows.h)** sends one to three blocks straight to the original vector loop. For disjoint global arrays with a proven upper bound of 16 or 32 blocks, the compiler emits groups of eight with an exit after each group. At the maximum it can exit without updating pointers or checking the remainder. The first eight reductions clear their accumulators before the loads. Later groups begin loading before the clears. A quartet and up to three single blocks handle the remainder. Median CPU time fell 0.9% at 32 blocks despite 2.7% more instructions.
* **[Q8 dot](../../src/arch/a64/byte_windows.h)** can leave the 32-block loop after the first 16 results. Each half stores the first two vectors after computing the third, allowing the stores to overlap the last four dot products. A single residual block, including a one-block call, skips the quartet and pair setup. Median CPU time fell 1.8% at 256 blocks despite 1.5% more instructions.

The complete native executable grew from 32,320 to 32,704 bytes and the C executable from 26,176 to 30,528 bytes. The C++ executable stayed at 17,344 bytes. The [block count sweep](results/short/summary.md#effect-of-block-count) compares with the starting checkout. The [separate comparison with the pre-regression build](results/short/summary.md#short-inputs-against-the-pre-regression-build) covers all seven lengths that cost more cycles in the previous study.

All seven previously slower lengths used fewer cycles than the pre-regression build. Compared with the starting checkout, the largest improvements were 11.0% at one SAD block and 20.0% at one Q8 block. Seven other lengths cost more cycles. SAD at four blocks took 1.3 extra cycles and Q8 at two blocks took 0.6 extra cycles. The latter is a 5.9% increase. Both lengths still beat the medians in the pre-regression column of the [earlier sweep](results/blocks/summary.md#effect-of-block-count), measured in a separate run.

The [short trials](results/short/summary.md#hardware-counters-during-tuning) also show variation by duration and distribution. Lookup took 0.5% more cycles in the alternating 40 ms trials, with 122 branch misses per call compared with 86. In the sustained paired run it used 5.7% fewer cycles. With eight active histogram bins, median cycles rose 2.8%. With two bins they fell 0.7%.

### Varint alignment and short blocks

The [paired comparison](results/alignment/summary.md#effect-of-the-cortex-a76-optimizations) used the pushed checkout at `40f2eb8` and the optimized build at `94ffd87`. The two builds used identical benchmark sources and fixtures. All three starting worker binaries matched the [previous suite](results/short/final.json) by SHA-256. The optimized Pi build and independent cross-build also agreed on all three executables.

* **[Varints](../../src/arch/base128.h)** aligns the decoder and the head of the five-byte fast path to 32 bytes on the A76. The loop had shifted by 16 bytes while the instruction count stayed the same. In the first alternating trials both builds had about 32 branch misses per call. Aligning the loop restored the earlier throughput without changing the decoding instructions. Advancing input and output pointers instead of indices cost more cycles in those trials. The [additional paired run](results/alignment/summary.md#varints-against-the-pre-regression-build) compares directly with a native rebuild of `6af77b5`.
* **[Lookup](../../src/arch/a64/record.h)** retains the aligned query loop and gives 52 retries distinct branch sites before returning to the first retry. It drops the separate alignment request for the retry loop. Computing future offsets ahead of each test increased branch misses in short trials. Each load remains behind the appropriate key and empty-slot checks, including on the wraparound path.
* **[Histogram](../../src/arch/a64/word_loops.h)** alternates between the two 64-byte halves of the direct update batch. A stride of nine modulo sixteen visits every loaded word exactly once at each byte position. The three-address groups and load, increment and store order within each counter update stay intact. The two-array and four-array paths are unchanged. The [distribution trials](results/alignment/summary.md#histogram-sensitivity-to-repeated-values) use the same nine active-bin counts as before.
* **[Block SAD](../../src/arch/a64/byte_windows.h)** keeps the eight-block groups on bounded runs. With at most seven blocks remaining, a single quartet replaces a loop and its cursor updates. This last quartet clears the accumulators before loading. One to three blocks still use the original vector loop. Longer runs that process sixteen blocks per trip retain the quartet loop.
* **[Q8 dot](../../src/arch/a64/byte_windows.h)** handles up to fifteen remaining blocks with three straight-line quartets. The code can exit after any complete quartet. Constant offsets from the start of the remainder point to the final pair, and an odd block count selects the last single result at index `n - 1`. A one-block remainder still bypasses all pair and quartet setup.

In the measured native executables, the fast varint loop began at `0x404800` in `6af77b5`, `0x404810` in `40f2eb8` and `0x404820` in `94ffd87`. From the initial address calculation through the last conditional branch back to the loop, all 53 machine instructions were byte-identical across these three workers. The SHA-256 of those 212 bytes was `26308e26b4ddee5a81f6d268b4698e4a80106c3d9afccb7358d252d2995a4d8d`. These addresses describe the linked benchmarks without debug symbols. Other programs can place the loop elsewhere.

In the paired run, varints used 20.3% less CPU time, lookup 3.0% less and histogram 0.45% less. All ten optimized samples beat all ten starting samples for each of those workloads. At 32 SAD and 256 Q8 blocks, sample ranges overlapped. SAD used 0.03% less CPU time and Q8 used 0.20% more. The Q8 loop retired one additional instruction per call. The main changes for these two workloads affect shorter runs.

The complete native worker grew from 32,704 to 33,216 bytes and the C++ worker from 17,344 to 17,600 bytes. The C worker stayed at 30,528 bytes. The [length sweep](results/alignment/summary.md#effect-of-block-count) covers 27 block counts against the starting checkout. The [historical comparisons](results/alignment/summary.md#short-inputs-against-the-earlier-workers) use the pre-regression worker for each of the 14 lengths that regressed in either of the preceding studies.

Against the pushed checkout, four-block SAD used 3.2% fewer cycles and Q8 used 12.7%, 6.0% and 10.4% fewer at two, three and four blocks. Against the historical workers, 13 of 14 lengths used fewer cycles in the short trials. The exception was 16-block SAD, up 0.2%. A [longer follow-up](results/alignment/summary.md#longer-checks-near-16-blocks) put that case within 0.1% of both baselines. In the same follow-up, Q8 at 16, 17 and 33 blocks beat the historical worker but used 2.54%, 0.95% and 0.33% more cycles than the pushed checkout.

### Q8 boundaries and SAD tails

The [paired run](results/tails/summary.md#effect-of-the-cortex-a76-optimizations) compares `cab48ef`, the pushed checkout, with `2039588`, built on `00c2a23`. The Pi rebuilt the starting compiler and reproduced the three executables from the [alignment study](results/alignment/final.json) by SHA-256. The native build, the macOS cross-compiler and the packaged Linux ARM64 compiler produced identical optimized workers. The benchmark code and inputs did not change.

* **[Q8 dot](../../src/arch/a64/byte_windows.h)** now skips the scaled offset for fewer than 16 blocks. Deriving the second plane from the first in the remainder path frees one register in the wide loop. The one-block case still bypasses both addresses. When 15 blocks remain, three quartets leave three results. The compiler issues all six final SDOTs before reducing those results and stores exactly eight bytes followed by four. This avoids returning to the single-block path. The [longer checks](results/tails/summary.md#longer-checks-near-16-blocks) include 31 and 255 blocks, which both hit this path after the wide loop.
* **[Block SAD](../../src/arch/a64/byte_windows.h)** loads 64 bytes from each plane, computes four absolute differences and accumulates with UDOT. This applies to the last one to three blocks of a bounded 256-byte SAD, including inputs shorter than four blocks. The store uses the low word of the SIMD result directly. Keeping one accumulator was faster than reducing additional partial sums on the Pi.
* **[Histogram](../../src/arch/a64/word_loops.h)** visits an even word and the odd word seven positions ahead, modulo 16. Advancing each by ten covers all eight positions of each parity. This reorders independent byte extracts without moving a counter load ahead of a potentially aliasing store. The two- and four-array paths are unchanged. The [nine distributions](results/tails/summary.md#histogram-sensitivity-to-repeated-values) show the sensitivity to repeated values.
* **[Lookup](../../src/arch/a64/record.h)** keeps the aligned query loop and reduces the number of unrolled retries from 52 to 46. The longer chains still wrap through the same masked recurrence. Duplicating the outer query loop increased branch misses in the screening runs. The shorter retry sequence saves space. The [alternating trials](results/tails/summary.md#longer-alternating-counter-trials) and the concurrent run measure different contention and branch behavior.

The native executable shrank from 33,216 to 33,088 bytes and the C executable from 30,528 to 30,400 bytes. The C++ executable grew from 17,600 to 17,728 bytes. In the concurrent run, all ten histogram timings beat all ten starting samples. Median CPU time fell by 1.01% for histogram and 0.23% for full-size SAD. It rose by 0.17% for lookup and 0.64% for full-size Q8. At 256 blocks Q8 retired one fewer instruction but used 0.73% more cycles. Varint CPU time changed by less than 0.01%.

The [71 length comparisons](results/tails/summary.md#effect-of-block-count) include all SAD lengths from 1 to 32, all Q8 lengths from 1 to 33 and six longer Q8 inputs. Every SAD length with one to three trailing blocks took fewer cycles than the starting build. The largest SAD improvement was 7.4% at two blocks. Q8 improved 8.5% at four blocks and 18.5% at eight. All 14 lengths in the [historical comparison](results/tails/summary.md#short-inputs-against-the-earlier-workers) used fewer cycles than their respective older workers.

In the longer three-way comparison, Q8 used 2.40%, 0.70% and 0.38% fewer cycles than `cab48ef` at 16, 17 and 33 blocks. At those lengths it retired one fewer instruction per call, matching the count in `40f2eb8`. Median cycles were within 0.04% of `40f2eb8` at 16 and 17 blocks and 0.31% higher at 33. The [per-core checks](results/tails/summary.md#q8-on-individual-cores) confirmed the improvement over `cab48ef` on all four cores. The small difference at 33 against `40f2eb8` changed sign across cores.

There is a cost for remainders after the first 16 blocks. Against `cab48ef` the sweep recorded 1.5% more cycles at 18 and 1.7% to 4.6% more at 20 through 30. The largest increase was at 29. Keeping both initial plane pointers live reduced some of these costs but lost the gain at 16. The retained version favors the three previously regressed lengths. At 31 the longer comparison showed a 0.90% cycle reduction. At 255 it showed a 0.26% increase.

### Q8 at 20 to 30 blocks

The [paired comparison](results/halves/summary.md#effect-of-the-cortex-a76-optimizations) starts at `2d20763`. The Pi rebuilt the compiler from that push and reproduced all three workers from the [preceding study](results/tails/final.json). The optimized compiler at `5945a47` includes the subsequent changes on main through `a2e6789`. The [native smoke test](results/halves/merged.json) checked the merged compiler at `08e52f4` with the Windows x64 and Apple ARM64 changes through `6aa5f7f` after the timed run. The native Pi compiler, the macOS cross-compiler and the packaged Linux ARM64 compiler produced identical optimized workers.

* **[Q8 dot](../../src/arch/a64/byte_windows.h)** keeps the current trip's input and output addresses when the loop stops after the first 16 results. The remaining SDOT groups use constant offsets from those addresses. For example, 26 blocks take the first half, two quartets and one pair. The pair starts at byte 768 in each input plane and writes eight bytes at output byte 96. Each group checks its length before loading. A full 32-block trip and inputs below 16 use the separate cleanup path, which now issues paired loads for quartets and handles an initial pair directly.
* **[Histogram](../../src/arch/a64/word_loops.h)** starts each byte position one word pair farther around the 16-word batch. The two-bank path prepares both counter addresses before the updates. The two- and four-bank loops advance a pointer to a common aligned end. This removes a scaled index calculation on each trip. The sampler, overlap checks and scalar remainder are unchanged.
* **[SAD](../../src/arch/a64/byte_windows.h)** compares the input count directly with eight and forms the address of the remaining quartet only on the path that stores it. The one- to three-block loop issues its first loads from both planes before clearing the UDOT accumulator. Extra accumulators cost more cycles in the short trials.
* **[Lookup](../../src/arch/a64/record.h)** increases the Cortex-A76 retry group from 46 to 48. Each probe retains the same match, empty-slot and wrap checks. In the trial runs branch misses varied substantially even for the same binary. The [longer alternating trials](results/halves/summary.md#longer-alternating-counter-trials) and the concurrent run provide two views of the effect.

The [three-way comparison](results/halves/summary.md#q8-at-20-to-30-blocks-and-nearby-lengths) repeated each length 15 times per worker. At 20 through 30 blocks, the new worker retired five to nine fewer instructions per call than `2d20763` and used 2.86% to 6.45% fewer cycles. It also used 0.55% to 3.54% fewer cycles than `cab48ef`, the worker from before the regression. The geometric mean cycle reduction across the eleven lengths was 4.70% against the push and 2.19% against the earlier worker. The [per-core trial](results/halves/summary.md#q8-on-individual-cores) checked 20, 23, 26, 29 and 30 blocks. All 20 combinations of length and core beat both previous workers. At 29 blocks, the largest previous slowdown, median cycles fell from 71.22 to 66.74, below the earlier 68.99. At 16 blocks the new result was 0.73% slower than the pushed build and 1.72% faster than the earlier worker.

The native worker stayed at 33,088 bytes and the C worker at 30,400 bytes. The separate Q8 code increased the C++ worker from 17,728 to 18,560 bytes. In the [full-size paired run](results/halves/summary.md#effect-of-the-cortex-a76-optimizations), median CPU time fell by 0.68% for Q8 and 0.52% for histogram. For both, all ten new samples were faster than all ten baseline samples. SAD and varints changed by less than 0.02%. Lookup took 0.48% longer and the samples overlapped.

In the [longer alternating trials](results/halves/summary.md#longer-alternating-counter-trials), median cycles fell by 0.51% for lookup, 0.18% for histogram, 0.05% for SAD and 0.77% for Q8. Lookup branch misses fell from 76.06 to 69.78 per call.

The [nine histogram distributions](results/halves/summary.md#histogram-sensitivity-to-repeated-values) all used fewer median cycles. The largest reduction was 4.6% with 64 active bins. [Lookup on individual cores](results/halves/summary.md#lookup-on-individual-cores) moved with branch misses. Core 2 dropped from 46 to 34 misses per call and used 1.9% fewer cycles. Core 3 barely changed. On cores 0 and 1, misses increased and cycles rose by 0.6% and 0.4%, respectively. This does not establish a consistent lookup gain.

The [71-length sweep](results/halves/summary.md#effect-of-block-count) found lower median cycles at 30 of 39 Q8 lengths and 11 of 32 SAD lengths. The geometric mean cycle count fell by 2.06% for Q8 and rose by 0.22% for SAD. The two-block Q8 case went from about 10 to 11 cycles (+9.9%). Six blocks cost 4.4% more and 14 blocks cost 1.1% more. The largest SAD increase was 1.3% at five blocks. Two- and three-block SAD took 0.4% and 0.6% fewer cycles. The longer Q8 trial provides more samples for the affected lengths than this sweep.

### Q8 pairs and short histograms

The Pi rebuilt the [pushed compiler](results/halves/summary.md) at `d2f060d` and reproduced its three timed executables. The [paired run](results/pairs/summary.md#effect-of-the-cortex-a76-optimizations) compares that build with `7b83fe5`. The Pi's regular driver, the standalone Linux ARM64 compiler and the macOS cross-compiler all produced identical optimized workers.

* **[Q8 dot](../../src/arch/a64/byte_windows.h)** now finishes one or two blocks directly from the original addresses. The outer loop guard excludes zero. Six blocks use a quartet followed by a pair at byte 128 in each input plane. Keeping each final pair or triple at a fixed offset removes three pointer updates and a second branch. A lone block after the first half of a 32-block trip also uses a direct SIMD store.
* **[Histogram](../../src/arch/a64/word_loops.h)** can enter the direct loop with one 32-word batch, down from 512 words. After checking that input and counters are disjoint, it compares corresponding bytes in the first two 64-bit loads. For 32–511 words, a varied sample selects the direct loop. If the upper two bits of each byte match, the scalar loop handles most inputs. Equal loads select four counter arrays, as do loads differing only in the low bit of each byte from 128 words up. The direct loop advances odd byte positions another four words in its permutation. The sampler only affects scheduling.
* **[Block SAD](../../src/arch/a64/byte_windows.h)** starts the first four blocks as soon as the length guard permits. Four through seven blocks store that vector immediately, then finish up to three remaining blocks. Longer runs pair the first two vector stores as before.
* **[Lookup](../../src/arch/a64/record.h)** increases the number of separate retry sites from 48 to 58 on Cortex-A76. Each probe retains the mask and key checks. Only three of the 2,048 standard queries reach retry 48. The [density test](results/pairs/summary.md#lookup-with-denser-tables) keeps the queries and answers fixed while increasing the longest chain from 54 to 420 retries.

Code size increased from 33,088 to 33,408 bytes for the native worker, 30,400 to 30,528 for C and 18,560 to 19,008 for C++.

In the full-size paired run, lookup took 1.71% more CPU time and 1.67% more cycles. Its instruction count was unchanged. Block SAD took 0.12% less CPU time, histogram took 0.08% more, Q8 took 0.04% more and varints took 0.05% less. The samples overlapped in all five cases.

The [three-way Q8 comparison](results/pairs/summary.md#short-q8-inputs-and-selected-longer-lengths) repeated each length 15 times per worker. Two blocks fell from 40 to 34 instructions and from 11.00 to 9.50 cycles per call (−13.65%). Six blocks fell from 73 to 70 instructions and from 20.01 to 18.38 cycles (−8.12%). Both beat `2d20763`, the worker from before the regressions, by 5.09% and 3.94% respectively. The same two cases beat each earlier worker [on all four cores](results/pairs/summary.md#q8-on-individual-cores). Compared with the pushed build, one block rose from 8.00 to 8.02 cycles, seven blocks took 9.08% fewer cycles and 14 took 3.83% fewer. At 20, 29 and 30 blocks the new schedule gave back 1.91%, 2.73% and 0.90% respectively, while remaining faster than `2d20763`. At 33 it was slower than both builds.

[Lookup on individual cores](results/pairs/summary.md#lookup-on-individual-cores) used fewer cycles on cores 1 and 3 and more on cores 0 and 2. The direction matched the change in branch misses on every core. Five of eight table occupancies improved. At 992 occupied slots branch misses fell from 182 to 79 and cycles fell 2.38%. At 832 slots misses rose from 72 to 128 and cycles rose 6.05%. The longer unroll did not deliver a consistent speedup.

In the [longer alternating trials](results/pairs/summary.md#longer-alternating-counter-trials), lookup took 1.79% more cycles and branch misses rose from 74.57 to 86.75 per call. Histogram used 0.11% more cycles, SAD 0.14% fewer and Q8 0.30% more.

The histogram and lookup loops share a binary, so code placement can change even with the original retry count. A [three-way check](results/pairs/summary.md#isolating-the-lookup-retry-count) isolated that choice with the new histogram held fixed. The median across 72 samples on four cores was 16,958 cycles for the pushed worker, 16,938 with the new histogram and 48 retries, and 16,971 with 58 retries. The compiler retains 58 for the gains on several denser tables. The standard fixture shows no reliable gain.

For the [short histogram inputs](results/pairs/summary.md#histogram-length-and-distribution), the 256-bin distribution used 19.3–26.7% fewer cycles across the tested lengths from 32 to 511 words. Single-bin inputs used 13.0–62.2% fewer. At 128 words, the two-bin case improved by 21.8%. The eight-bin case cost up to 4.2% more, at 511 words. On the [full-length distributions](results/pairs/summary.md#histogram-sensitivity-to-repeated-values), changes ranged from a 0.2% saving with 32 bins to a 3.0% increase with one.

The [71-length sweep](results/pairs/summary.md#effect-of-block-count) showed lower median cycles at 23 of 32 SAD lengths and 21 of 39 Q8 lengths. The geometric mean cycle count fell by 0.21% for SAD and 1.02% for Q8. At four blocks SAD took 2.30% fewer cycles. Its largest increases were 0.33% at 15 and 29 blocks. Most Q8 lengths from 18 to 30 blocks took more cycles than the push. The longer Q8 trials above have more samples per length.

### Grouped lookup and Q8 remainders

The Pi rebuilt `088fad4` after the Apple Q8 merge and reproduced the three executables from the [previous run](results/pairs/summary.md). The tuned compiler at `2370c13` includes the changes on main through `4c81ec8`. The Pi driver, standalone Linux ARM64 compiler and macOS cross-compiler all produced identical optimized workers.

* **[Lookup](../../src/arch/a64/record.h)** shares one loop test across eight queries when the original loop has no other carried state or merged exit value. Each query loads its key after the preceding result store, even with overlapping buffers. Six retry sites per query give the predictor separate collision branches while keeping the total below the previous 58. The original loop handles tails, short runs and wrapping subscripts. In trials, duplicating queries without sharing the loop test saved fewer cycles.
* **[Q8 dot](../../src/arch/a64/byte_windows.h)** tests for a complete quartet before dispatching individual remainders after the first 16 results. At 22 blocks it computes one quartet and one pair after the first half, then exits directly. At 29 it computes three quartets and one final block. Each group checks its length before reading. The 25-block case reuses the original single-result body. The second full half starts on a 32-byte boundary. Inputs below 16 use the earlier short path.
* **[Histogram](../../src/arch/a64/word_loops.h)** checks for an eight-byte repeating pattern after the existing length and overlap guards. If the first two loads agree, it verifies the complete 32-word batches in 32-byte steps before modifying any counter. On success, each of the eight bytes contributes one increment scaled by the number of copies. Equal byte values contribute multiple times. On mismatch, counting restarts at the beginning with four banks. Both paths use the usual scalar tail. The direct loop also starts odd byte positions two words earlier in its permutation.
* **[SAD](../../src/arch/a64/byte_windows.h)** emits up to three consecutive block reductions for short inputs to the bounded loop. A length check guards each extra block. The cleanup loop uses the same reduction code. Rebasing both input planes to enable more paired loads cut the instruction count from 2,070 to 1,639 at 32 blocks but cost about 3% more cycles in screening, so the longer path retains its existing loads.

The native worker grew from 33,408 to 33,664 bytes, the C worker from 30,528 to 31,104 and the C++ worker from 19,008 to 19,328.

In the [paired comparison](results/groups/summary.md#effect-of-the-cortex-a76-optimizations), lookup took 7.43% less CPU time, 7.41% fewer cycles and 6.44% fewer instructions. Even the slowest new CPU sample beat the fastest baseline sample. On the full-size inputs, histogram took 0.35% less CPU time, SAD took 0.35% more, Q8 took 0.10% more and varints took 0.09% less. These four comparisons had overlapping CPU times. Histogram cycles fell 0.30%, with all ten samples below the previous minimum.

In the [three-way Q8 comparison](results/groups/summary.md#q8-recovery-at-20-to-30-blocks), all eleven lengths from 20 through 30 blocks took fewer cycles than both earlier builds. The reduction ranged from 1.22% to 6.09% against the push and 1.12% to 4.27% against `d2f060d`, the worker from before the regression. Geometric mean cycles fell 3.18% and 2.23% respectively. At 29 blocks, retired instructions fell from 222 to 212 and cycles from 68.60 to 64.93. All 24 [core and length combinations](results/groups/summary.md#q8-on-individual-cores) tested at 20, 22, 24, 25, 29 and 30 blocks beat both baselines.

At two blocks Q8 stayed at 9.50 cycles per call. At six blocks it fell from 18.39 to 18.10. Compared with the pushed build, cycles rose by 0.37% at 16, 0.92% at 17 and 0.42% at 32 blocks. At 33 blocks the new result was 0.59% faster than the push and 0.23% slower than the earlier worker.

In the [three-way lookup check](results/groups/summary.md#lookup-against-the-pre-regression-worker), each core used 8.15–8.82% fewer cycles than `d2f060d` and 8.19–9.48% fewer than the push. Median branch misses dropped from 59–75 to 18–26 per call against the push. Seven of eight [table occupancies](results/groups/summary.md#lookup-with-denser-tables) improved. With 992 slots occupied out of 1,024, branch misses fell from 133 to 55 but cycles rose 0.04%.

For the [full-length histogram distributions](results/groups/summary.md#histogram-sensitivity-to-repeated-values), a single repeated value fell from 28,137 to 2,032 cycles per call (−92.8%). Across the other eight distributions, changes ranged from 0.5% fewer cycles with two bins to 2.4% more with four bins. The [short histogram tests](results/groups/summary.md#histogram-length-and-distribution) showed 52.4–90.9% fewer cycles on single-bin inputs of 32 to 512 words. Incomplete batches still use scalar updates, which explains part of the difference between 127 and 128 words.

The [71-length sweep](results/groups/summary.md#effect-of-block-count) showed fewer cycles at 18 of 32 SAD lengths and 24 of 39 Q8 lengths. Geometric mean cycles fell 0.84% for SAD and 0.72% for Q8. At one, two and three blocks, SAD improved by 8.98%, 7.94% and 8.25%. Its largest increase was 1.24% at 12 blocks. Q8 took 7.71% more cycles at three blocks (13.01 to 14.01), with 48 retired instructions per call in both workers. At four and seven blocks it took 1.20% and 1.18% more. The longer Q8 comparison covers the original regression range.

In the [longer alternating trials](results/groups/summary.md#longer-alternating-counter-trials), lookup branch misses fell from 84.59 to 25.35 per call (−70.0%) and cycles fell 10.64%. Median cycles fell 0.23% for histogram and 0.01% for Q8, and rose 0.54% for SAD.

After the timed run, main incorporated the Pi changes along with Apple and Windows updates. The [native smoke test](results/groups/merged.json) at `8d5436d` passed all 15 workloads. The three FTFTLC executables matched the timed build byte for byte, as did the GCC, Clang and upstream FTLC executables.

### Four-bin histograms and short Q8

The Pi rebuilt the pushed revision `b4b19df` and reproduced all three [earlier executables](results/groups/final.json) byte for byte. The tuned revision is `4e449ba`.

* **[Histogram](../../src/arch/a64/word_loops.h)** checks whether the first 16 bytes lie in one aligned range of four values after the repeated-pattern test. For each 16-byte vector, four NEON comparisons produce signed masks. SDOT multiplies each mask by −1, adding one for a match. The loop checks that the counts sum to the complete prefix length before updating any bin. A mismatch restarts the normal classifier with the original input. The prefix must contain fewer than 2³² bytes, so an overflow cannot hide a missed byte. The scalar loop handles the remaining words.
* **[Lookup](../../src/arch/a64/record.h)** groups 16 queries per loop test and gives each position five collision probes. This gives the branch predictor more distinct sites. A query still reads its key after the preceding store. Smaller counts and remainders use the compact loop.
* **[Q8 dot](../../src/arch/a64/byte_windows.h)** preserves the scheduled order of loads and dot products for the first triple and aligns its entry to 32 bytes. A separate three-block dispatch reduced cycles further in screening but slowed other short inputs.
* **[SAD](../../src/arch/a64/byte_windows.h)** aligns the path after the first four blocks to 32 bytes and preserves the order of loads and differences as their offsets grow past the paired-load range. More aggressive load pipelining and rebasing pointers to use more paired loads both cost cycles in screening.

In the [paired comparison](results/quartets/summary.md#effect-of-the-cortex-a76-optimizations), full-size SAD fell from 556.31 to 554.00 cycles per call (−0.41%). All ten tuned samples beat the best baseline sample for both CPU time and cycles, even with one extra instruction for alignment. Lookup retired 226 fewer instructions per call and used 0.85% fewer cycles. Median CPU time fell by 0.84% for lookup, 0.44% for SAD and 0.02% for the standard histogram. It rose by 0.16% for Q8 and 0.01% for varints. Only SAD had disjoint CPU-time ranges.

In the [three-build comparison](results/quartets/summary.md#q8-triples-and-other-block-counts), three-block Q8 fell from 14.00 to 13.00 cycles per call (−7.13%), matching `088fad4`. All [four cores](results/quartets/summary.md#q8-on-individual-cores) showed the same one-cycle reduction. Two and six blocks stayed at 9.50 and 18.10 cycles. Four blocks improved by 1.74% and seven by 1.06%. All eleven lengths from 20 to 30 blocks still beat `088fad4`. Relative to the push, 25 blocks improved by 0.80%, while 26 and 27 cost 1.51% and 0.83% more.

The [four-bin histogram](results/quartets/summary.md#four-bin-histogram-and-full-size-sad) fell from 25,353 to 4,269 cycles per call (−83.16%) and from 69,000 to 11,551 instructions. The two control workers were within 0.2% of one another in this run.

In [three-way lookup trials](results/quartets/summary.md#lookup-across-three-builds) the tuned worker took 0.46–0.83% fewer cycles than the push and 8.96–10.74% fewer cycles than `088fad4`. Branch misses fell on every core, from 17.7–28.9 to 15.2–24.3 per call against the push.

With [four active bins](results/quartets/summary.md#histogram-length-and-distribution), the 31-word scalar case cost 0.18% more cycles. The ten lengths from 32 to 512 words used 60.85–85.79% fewer cycles. At [full length](results/quartets/summary.md#histogram-sensitivity-to-repeated-values), two bins used 84.64% fewer cycles. Changes outside the two- and four-bin distributions ranged from −0.74% to +0.60%.

In the [occupancy test](results/quartets/summary.md#lookup-with-denser-tables), four of the eight lookup tables improved. Cycles fell by 1.83% with 768 occupied slots and rose by 2.59% with 896 occupied slots. In the [longer alternating trials](results/quartets/summary.md#longer-alternating-counter-trials) lookup branch misses fell from 33.01 to 28.43 per call. Lookup cycles fell by 0.64% and SAD cycles fell by 0.43%. Standard histogram and Q8 cycles rose by 0.16% and 0.01%.

In the [three-way SAD check](results/quartets/summary.md#four-bin-histogram-and-full-size-sad), the tuned worker used 554.75 cycles for 32 blocks, down from 556.45 on the push and 0.04% above the earlier worker at 554.54. The [core-by-core check](results/quartets/summary.md#sad-on-individual-cores) favored the tuned worker over the push on every core. Against `088fad4`, two cores were faster and two slower. These measurements show a small recovery against the push and no clear advantage over the earlier worker.

The [71-length sweep](results/quartets/summary.md#effect-of-block-count) showed lower cycles at 25 of 32 SAD lengths and 22 of 39 Q8 lengths. Geometric mean cycles fell by 0.38% and 0.18% respectively. The largest slowdowns were 0.36% at three SAD blocks and 2.72% at 15 Q8 blocks.

### Dense lookup and short vector tails

The Pi rebuilt the push at `19a13c8` and reproduced all three [previous workers](results/quartets/final.json) byte for byte. The optimized compiler at `fd882e2` includes the Apple Q8 changes through `cb065b1`. The native driver, standalone Pi compiler and macOS cross-compiler all produced identical optimized workers.

* [Lookup](../../src/arch/a64/record.h) reads the key and payload together when the table is eight-byte aligned, the query array follows the table in the same allocation and the query index cannot wrap. After a collision, one bounds check admits 18 retries at constant offsets. Each retry still stops at the first match or empty slot. The masked path handles wraparound. Query reads and output stores stay in order even when their buffers overlap.
* [Histogram](../../src/arch/a64/word_loops.h) can now count an aligned range of eight byte values as well as four. The sample selects the range. Vector equality masks and signed dot products accumulate the counts. Only a matching total for the whole vector prefix permits updates to the bins. Any mismatch falls back to the general loop with the original counters intact.
* [SAD](../../src/arch/a64/byte_windows.h) shares the first 64 bytes of each input plane across the one-, two- and three-block paths. Independent accumulators keep two or three reductions in flight. Two results share a single store. The optional third stays in a SIMD register until its store.
* Q8 aligns the three-result paths at both ends of the short loop. After a 16-block half, even the single remaining result after eight more blocks uses fixed offsets from the current pointers. Testing for a pair first at that point shortens the path for 26 blocks. After the first quartet, the loop checks for another full quartet before testing for exactly four completed results.

In the [paired comparison](results/linear/summary.md#effect-of-the-cortex-a76-optimizations), lookup fell from 6.5297 to 5.9743 µs per call. It used 8.42% fewer cycles and retired 15.23% fewer instructions. Its slowest sample beat the best baseline sample. On the other four inputs, the sample ranges overlapped. Median cycles changed by −0.12% for the standard histogram, −0.03% for full-size SAD, +0.23% for full-size Q8 and +0.03% for varints. All four retired the same number of instructions per call as the push.

In the [three-build checks](results/linear/summary.md#dense-lookup-histogram-and-sad), the lookup loop used 8.67–22.18% fewer cycles than the push across all eight occupancies. At 896 occupied slots, where the previous change cost 2.59%, cycles fell from 30,316 to 25,822. The [three-way check on individual cores](results/linear/summary.md#lookup-across-three-builds) found 8.27–8.90% fewer cycles than the push at standard occupancy. At 992 slots the instruction count fell from 375,229 to 271,534. Branch misses increased at some intermediate densities, so fewer misses alone cannot explain the gains.

The eight-bin histogram used 8,373 cycles per call, down from 27,324 (−69.36%). The instruction count fell from 69,007 to 19,786. With [eight active bins](results/linear/summary.md#histogram-length-and-distribution), the ten tested prefixes from 32 to 512 words used 44.58–69.92% fewer cycles. The 31-word scalar case changed by −0.08%. The four-bin case stayed within 0.01% of the push and used 83.16% fewer cycles than `b4b19df`.

For SAD, two, three and four blocks took 2.56%, 5.30% and 1.12% fewer cycles respectively. The [core-by-core checks](results/linear/summary.md#sad-on-individual-cores) favored the new code on all four cores at these lengths. Three blocks retired 179 instructions instead of 174. Overlapping the reductions saved more than three cycles. Full-size SAD was mixed. The 32-block case used 0.22% fewer cycles in the rotating comparison and 0.03–0.28% more in the pinned tests.

The [original Q8 schedule](results/linear/initial-q8.csv) cost 1.42%, 3.39% and 2.85% more cycles at 21, 22 and 23 blocks respectively than the push. Those paths retired one or two extra instructions. The [revised schedule](results/linear/summary.md#q8-short-inputs-and-wide-loop-remainders) restored the original instruction counts there. The corresponding cycle changes were +0.05%, +0.11% and −0.52%. Exactly 20 blocks now takes two extra instructions and 1.42% more cycles.

At 15 blocks Q8 fell from 37.80 to 37.48 cycles. The new schedule used fewer cycles at every length from 23 through 31, including 59.28 cycles at 26 blocks, down from 60.15. Two, three and six blocks stayed within 0.03% of the push. Four and seven blocks cost 1.66% and 0.91% more respectively, and 33 blocks cost 0.61% more. At 256 blocks the rotating trial measured +0.49%.

In the [per-core Q8 trials](results/linear/summary.md#q8-on-individual-cores), all four cores improved at 15, 23–27, 29 and 30 blocks. All four slowed down at 4, 7 and 20 blocks. At 21 blocks, core 0 cost 6.66% more in the first test, while the other three improved slightly. In a [separate repeat](results/linear/summary.md#q8-repeat-at-21-and-27-blocks), all four cores were within 0.20% of the push at 21 blocks. At 27 blocks, the unpinned comparison showed a 4.72% gain, but the per-core reductions were 0.72–0.79% across both tests.

In the [71-length sweep](results/linear/summary.md#effect-of-block-count), 14 of 32 SAD and 22 of 39 Q8 lengths used fewer cycles. Geometric mean cycles fell by 0.16% for SAD and 0.03% for Q8. The largest slowdowns in the sweep were 1.44% at 24 SAD blocks and 1.78% at four Q8 blocks. Rechecking SAD at 18, 24 and 29 blocks for 15 rounds gave +0.21%, +1.00% and −0.05% relative to the push. In the [longer alternating trials](results/linear/summary.md#longer-alternating-counter-trials) at standard sizes, lookup used 9.22% fewer cycles and branch misses fell from 29.62 to 25.99 per call. Histogram, SAD and Q8 cycles changed by −0.11%, +0.22% and +0.04%.

### Q8 early loads and SAD layout

The Pi rebuilt the push at `513a923` and reproduced all three [earlier executables](results/linear/final.json). The optimized compiler at `d815bc9` includes the changes on main through `4fa42b2`. The timing fixtures, references and compiler flags stayed the same. After the run, the macOS and Linux Pi builds at `7517f08` reproduced the same three benchmark executables byte for byte with the Windows changes through `a61ad4c`.

* [Q8 dot](../../src/arch/a64/byte_windows.h) keeps both input planes and the output at their original addresses for one to seven blocks. A short run of at least four blocks writes its first quartet before making any more length checks. The code only merges pointers with the wide loop’s remainder path if eight or more blocks are present. A single dot after a quartet uses its known byte offset. On the remainder path after a full 32-block trip, the first two 16-byte loads from each plane start before the code selects two, three or four results. After the first 16 blocks an exact quartet exits at its store, saving the second range check at 20 blocks.
* The bounded [SAD](../../src/arch/a64/byte_windows.h) path places the one- and three-block reductions out of line when profile data is absent. It aligns the single and preserves load order for the pair. This changes where the full groups branch on exit, including at 24 blocks. The vector arithmetic in each full group stays the same.
* [Lookup](../../src/arch/a64/record.h) groups 32 queries and checks room for 36 consecutive retries on the A76 packed path when the table has at least four times that many slots. The smaller path retains 16 queries and up to 18 consecutive retries. Each probe checks the current key before loading the next record. The original masked increment still handles wraparound. The wider schedule trades executable size for fewer loop and range checks.
* [Histogram](../../src/arch/a64/word_loops.h) tests whether the sampled bytes fit an aligned pair of values before using four or eight bins. Two equality masks and two signed dot products per 16 bytes suffice for that pair. The total must account for every byte in the prefix before either counter changes. An outlier falls back to the general loop.

In the [paired comparison](results/early/summary.md#effect-of-the-cortex-a76-optimizations) on standard inputs, lookup fell from 5.9354 to 5.9053 µs per call. It used 0.60% fewer cycles and retired 370 fewer instructions. The other four inputs retired the same number of instructions. Median cycles changed by −0.01% for histogram, −0.08% for full-size SAD, +0.20% for full-size Q8 and −0.01% for varints. Sample ranges for CPU time overlapped on all five inputs.

With the [first Q8 schedule](results/early/initial-q8.csv), median cycles changed by +0.07%, −0.04% and −1.12% at 4, 7 and 20 blocks relative to the push. The [final comparison](results/early/summary.md#q8-short-inputs-and-wide-loop-remainders) tested the pre-regression worker, the push and the revised code at 28 lengths, with 15 rounds per worker and length.

| Q8 blocks | Cycles at `19a13c8` | Cycles at `513a923` | Cycles at `d815bc9` | Change vs push | Instructions vs push |
|---:|---:|---:|---:|---:|---:|
| 4 | 13.00 | 13.23 | 12.00 | −9.27% | 50 → 46 |
| 7 | 20.09 | 20.34 | 19.01 | −6.52% | 77 → 73 |
| 20 | 45.92 | 46.56 | 46.03 | −1.15% | 148 → 146 |

The four- and seven-block paths beat the pre-regression worker by 7.70% and 5.37%. At 20 blocks, the revised code remained 0.24% slower than that worker. One and two blocks were within 0.01% of the push. Three, five and six blocks improved by 15.39%, 11.11% and 3.28% respectively. At 23 blocks, the revised code took 0.92% more cycles than the push. At 24 through 31 blocks, it retired two extra instructions and cycles changed by −0.06% to +0.51%.

In the [per-core Q8 trials](results/early/summary.md#q8-on-individual-cores) and [independent repeat](results/early/summary.md#q8-repeat-at-4-7-and-20-blocks), all four cores used fewer cycles than the push at each requested length. Across the two runs, reductions ranged from 8.70% to 10.35% at four blocks, 5.90% to 7.07% at seven blocks and 1.12% to 1.25% at 20 blocks.

In the [three-build comparison](results/early/summary.md#dense-lookup-histogram-and-sad), SAD at 24 blocks fell from 418.36 to 415.28 cycles per call, matching the earlier 415.31. All three builds retired 1,545 instructions. In [per-core checks](results/early/summary.md#sad-on-individual-cores), all four cores gained at 24 blocks (0.49–1.26% fewer cycles). Full-size SAD used 0.20% fewer cycles than the push. Two, three and four blocks cost 0.43%, 0.57% and 1.25% more respectively.

With two active bins the histogram fell from 4,270 to 2,233 cycles per call (−47.71%) and from 11,553 to 7,441 instructions. The four-bin and eight-bin results changed by +0.10% and −0.14% respectively.

Lookup retired fewer instructions at each of the eight table occupancies. Median cycles fell at six, including by 1.35–2.11% at 928, 960 and 992 occupied slots. At 768 and 832 slots, branch misses increased by about five per call and cycles rose by 0.26% and 0.23%. The native benchmark executable grew from 38,912 to 54,336 bytes. The C executable shrank from 31,744 to 31,680 bytes. The C++ executable grew from 19,392 to 19,904 bytes.

In the [71-length sweep](results/early/summary.md#effect-of-block-count), 18 of 39 Q8 lengths and 15 of 32 SAD lengths used fewer cycles. Geometric mean cycles changed by −1.43% for Q8 and +0.01% for SAD. The largest slowdowns were 1.07% at 19 Q8 blocks and 1.30% at one SAD block. In the [longer alternating trials](results/early/summary.md#longer-alternating-counter-trials) at standard sizes, lookup used 1.38% fewer cycles and branch misses fell from 34.17 to 30.01 per call. Histogram, SAD and Q8 used 0.01%, 0.14% and 0.24% fewer cycles respectively.

### Batched lookup and vector histograms

The Pi rebuilt the push at `c484305` and reproduced all three [previous benchmark executables](results/early/final.json). The optimized compiler at `227fc00` produced identical executables on the Pi and the macOS cross-build. The [three-way trials](results/batched/summary.md#dense-lookup-histogram-and-sad) also include the workers from `513a923`, the revision before the last round of tuning.

* [Lookup](../../src/arch/a64/record.h) loads 16 consecutive 32-bit keys at a time and advances the query pointer once per group of 32. The compiler checks that the full query and result ranges are disjoint, ignoring top-byte tags for the comparison. Overlapping ranges take the original loop so each output can still change a later query. Record reads stay in order with preceding stores. The packed path checks room for 44 consecutive retries on tables with at least 176 slots. A masked increment handles wraparound.
* [Histogram](../../src/arch/a64/word_loops.h) verifies a repeating eight-byte pattern across 128 bytes at a time. Eight NEON comparisons feed a tree of bitwise ANDs. The four final lanes sum to −4 only if all 32 words match. For two or four bins, the loop loads 64 bytes per iteration and issues independent comparisons before the signed dot products. Eight bins use 32 bytes per iteration. Sixteen bins use two passes of eight to limit register pressure. The counts must account for the entire prefix before any counter changes. A mismatch restarts the general loop.
* [SAD](../../src/arch/a64/byte_windows.h) processes a pair of blocks in 64-byte chunks from each plane. It starts the first block’s absolute differences after loading the second block. Triples and quartets retain 32-byte chunks to fit the live vectors in registers. Without profile data, only the one-block reduction moves out of line. The penultimate group of eight can exit directly at an exact group boundary. Only a run at the proven maximum enters the final group.
* [Q8 dot](../../src/arch/a64/byte_windows.h) starts loading the first 32 bytes of each input plane while selecting a one-, two- or three-block remainder after 16, 20 or 24 blocks. All three exits reuse those loads. Exact groups skip them. When the loop exits through a single branch, the generator aligns its target to 32 bytes so the common continuation can start on a fetch boundary.

The native worker grew from 54,336 to 59,968 bytes and the C worker from 31,680 to 31,744 bytes. The C++ worker stayed at 19,904 bytes.

The code in the [first run](results/batched/initial.json) at `7b76796` moved the shared Q8 exit from a 32-byte boundary to four bytes before one. In [15 alternating trials](results/batched/initial-q8.csv) the two-block path rose from 9.50 to 10.00 cycles with no change in retired instructions. Three blocks rose from 11.00 to 11.21 cycles. [SAD at 24 blocks](results/batched/initial-regressions.csv) rose from 415.12 to 418.67 cycles. The Pi reran all tests after the alignment and branch changes and the integration of Apple changes through `53be383`. After the Windows merge through `79b7e52`, the [smoke test](results/batched/merged.json) at `f0eaa03` reproduced the three timed executables and checked all 15 workloads again.

In the [paired comparison](results/batched/summary.md#effect-of-the-cortex-a76-optimizations) on standard inputs, lookup fell from 5.8882 to 5.3667 µs per call. Median cycles fell from 14,056 to 12,817 (−8.81%) and instructions from 42,886 to 41,934. Every tuned sample took less CPU time per call than any sample of the push. The other four workloads had overlapping CPU time ranges. Median cycles changed by −0.15% for histogram, +0.43% for SAD, +0.17% for Q8 dot and −0.06% for varints. At 32 blocks the extra test and alignment in SAD cost four retired instructions per call.

In the [three-way trials](results/batched/summary.md#dense-lookup-histogram-and-sad), lookup used fewer cycles than both earlier builds at every occupancy. At 768 and 832 occupied slots, the two regressions in the previous report, it used 7.92% and 8.07% fewer cycles than the push. The largest saving was 9.14% at 864 slots. At 992 slots the saving was 2.35%. Instructions fell at every density, even where branch misses rose. For example, at 768 slots branch misses rose from 20.72 to 28.73 per call.

| Active histogram bins | Cycles before | Cycles after | Change | Instructions before → after |
|---:|---:|---:|---:|---:|
| 1 | 2,036.96 | 1,256.65 | −38.31% | 6,930 → 4,117 |
| 2 | 2,228.46 | 2,160.42 | −3.05% | 7,441 → 5,651 |
| 4 | 4,276.80 | 4,219.62 | −1.34% | 11,557 → 9,774 |
| 8 | 8,377.13 | 8,356.27 | −0.25% | 19,786 → 24,914 |
| 16 | 23,086.60 | 16,651.04 | −27.88% | 69,007 → 49,579 |

The [short histogram sweep](results/batched/summary.md#histogram-length-and-distribution) also showed a cost for small inputs. At 32 words, four and eight bins used 3.4% and 4.3% more cycles. With sixteen bins, every tested length from 32 to 512 words improved, by 17.3–44.5%.

In the [Q8 comparison](results/batched/summary.md#q8-short-inputs-and-wide-loop-remainders), the two- and three-block medians returned to 9.50 and 11.00 cycles. Every size up to 16 blocks was within 0.06% of the push. Ten blocks remained 0.65% above `513a923`. At 18, 19, 23 and 26 blocks the revised code saved 1.66%, 1.64%, 0.62% and 1.27% relative to the push. At 19 and 26 blocks the new schedule also beat `513a923`. At 23 blocks it remained 0.38% slower than that earlier build. At 22 and 25 blocks cycles rose by 0.31% and 0.22% relative to the push.

SAD used 1.98%, 0.44% and 1.09% fewer cycles than the push at one, two and four blocks respectively. At three blocks it retired six more instructions and cycles rose by 0.56%. At 17 blocks cycles fell by 0.10%. The direct exit at 24 blocks removed two instructions, yet took 417.10 cycles against 414.97 for the push (+0.51%) and 418.75 for `513a923` (−0.39%). At 32 blocks cycles rose by 0.46% relative to the push.

With [SAD pinned to one core at a time](results/batched/summary.md#sad-on-individual-cores), all four cores used fewer cycles at each length from one to four. At three blocks the per-core reductions were 0.49–0.64%, reversing the unpinned result. At 17 blocks the changes ranged from −0.09% to +0.29%. All four cores used more cycles at 24 and 32 blocks, by 0.40–0.78% and 0.42–0.56% respectively.

The [pinned Q8 comparisons](results/batched/summary.md#q8-on-individual-cores) put two and three blocks within 0.05% of the push on every core. At 18 and 26 blocks all four cores improved, by 1.49–1.68% and 1.25–1.28% respectively. At 22 and 25 blocks all four cores took 0.21–0.29% more cycles.

Across the first per-core comparison and the [independent repeat](results/batched/summary.md#q8-repeat-at-19-20-23-and-24-blocks), all four cores used fewer cycles at 19 and 23 Q8 blocks. Reductions ranged from 1.63% to 1.91% at 19 blocks and 0.50% to 0.68% at 23. At 20 and 24 blocks all changes were within 0.13% of the push.

In the [71-length sweep](results/batched/summary.md#effect-of-block-count), 21 of 39 Q8 lengths and 12 of 32 SAD lengths used fewer cycles. Geometric mean cycles fell by 0.20% for Q8 and changed by less than 0.01% for SAD. The largest slowdowns were 0.36% at 22 Q8 blocks and 0.83% at 27 SAD blocks. In the [longer alternating trials](results/batched/summary.md#longer-alternating-counter-trials) at standard sizes, lookup used 9.65% fewer cycles and branch misses fell from 31.70 to 27.38 per call. Histogram, SAD and Q8 cycles changed by −0.07%, +0.23% and −0.03%.

### Lookup hashes, short histograms and vector tails

The Pi rebuilt `4f48d06` and reproduced all three [previous benchmark executables](results/batched/final.json). The optimized compiler at `37459f6` generated identical workers on the Pi and the macOS cross-build. The [three-way comparisons](results/hashes/summary.md#dense-lookup-histogram-and-sad) include the workers from `c484305`, which predate the regressions.

* **[Lookup](../../src/arch/a64/record.h)** prepares eight keys and their multiply-and-shift hashes together when the multiplier is constant and the output cannot overwrite the keys. Each table read still follows the preceding output store. Shortening the retry sequence from 44 to 32 slots reduces the amount of code in each copy of the probe loop.
* **[Histogram](../../src/arch/a64/word_loops.h)** keeps four adjacent counts in a vector. Three pairwise additions reduce four accumulators, and only the validation total moves to a general-purpose register. The loop for eight keys issues two comparisons at a time to reduce register pressure. For sixteen bins, both passes must validate before the first store.
* **[SAD](../../src/arch/a64/byte_windows.h)** tests for complete groups of eight with the same branch throughout the bounded loop. The short path aligns the first quartet store and keeps the two-block case on the fall-through path when profiles are unavailable.
* **[Q8 dot](../../src/arch/a64/byte_windows.h)** uses the low two bits of the remaining length to select one, two or three results after 20 or 24 blocks of a 32-block group. A preceding check excludes zero and full quartets. The one-result path comes first in both cases.

The native worker shrank from 59,968 to 53,504 bytes. The C and C++ workers stayed at 31,744 and 19,904 bytes. In the [four-compiler run](results/hashes/summary.md), FTFTLC had the lowest median CPU time on all 15 workloads. Across 600 timed samples the board recorded no throttle flags in 94 readings.

In the [paired comparison](results/hashes/summary.md#effect-of-the-cortex-a76-optimizations), standard lookup fell from 5.3415 to 5.2282 µs per call. Median cycles fell from 12,753 to 12,499 (−1.99%) despite retiring 41 more instructions. Full-size SAD fell from 556.56 to 553.78 cycles (−0.50%) and retired four fewer instructions. For both workloads the slowest tuned sample took less CPU time per call than the fastest starting sample. The other three workloads had overlapping ranges. Cycles changed by −0.01% for histogram, −0.17% for Q8 dot and +0.005% for varints.

In the [three-way trials](results/hashes/summary.md#dense-lookup-histogram-and-sad), lookup used fewer cycles than both earlier builds at every occupancy. The reduction relative to the push ranged from 1.03% at 992 occupied slots to 3.16% at 800. Instructions rose at all eight occupancies. Branch misses varied with the table, rising from 26.07 to 37.89 per call at 768 slots and falling from 91.38 to 84.22 at 992 slots.

| Short histogram | Earlier cycles | Push cycles | Tuned cycles | Change vs push |
|---|---:|---:|---:|---:|
| 32 words, 4 bins | 138.16 | 142.51 | 132.81 | −6.81% |
| 32 words, 8 bins | 187.19 | 187.97 | 172.59 | −8.18% |
| 96 words, 4 bins | 203.09 | 204.38 | 196.93 | −3.64% |
| 96 words, 8 bins | 312.95 | 319.39 | 300.81 | −5.82% |

At 128 words with two bins, cycles fell 1.16% relative to the push but stayed 0.93% above the earlier build. At 191 words with four bins, cycles were within 0.01% of the push and 1.05% above the earlier build. For the full-length eight- and sixteen-bin cases, instructions fell from 24,914 to 19,764 and from 49,579 to 39,289. The corresponding cycle reductions were only 0.18% and 0.14%. The single-bin path cost 0.31% more cycles than the push.

In the [Q8 comparison](results/hashes/summary.md#q8-short-inputs-and-wide-loop-remainders), 22 and 25 blocks beat both baselines, saving 0.63% and 1.10% relative to the push. They retired two and three fewer instructions respectively. At 21 and 26 blocks, the revised dispatch took 0.31% and 0.82% more cycles than the push, while still saving 0.10% and 0.44% relative to the earlier build. Two and three blocks took 9.50 and 11.00 cycles.

SAD recovered most of the loss at 24 and 32 blocks, saving 0.46% and 0.48% relative to the push. Both were within 0.06% of the earlier build. At 27, 28 and 29 blocks, cycles fell 1.02%, 0.75% and 0.44%. The two-block path saved 1.48%, but one, three, four and 26 blocks cost 0.39%, 0.50%, 1.15% and 0.29% more. At three blocks the extra time came despite retiring six fewer instructions.

With [SAD pinned to one core at a time](results/hashes/summary.md#sad-on-individual-cores), all four cores used fewer cycles at 2, 24, 27, 28, 29 and 32 blocks. The savings ranged from 0.36% to 0.78% at 24 blocks and 0.19% to 0.72% at 32. All four cores were slower at 3, 4 and 26 blocks. The one-block case varied by core, from −1.35% to +1.50%. The [three-worker lookup test](results/hashes/summary.md#lookup-across-three-builds) showed savings of 2.33% to 2.77% over the push on the four cores.

In the [first pinned Q8 comparison](results/hashes/summary.md#q8-on-individual-cores) and the [independent repeat](results/hashes/summary.md#q8-repeat-at-22-25-and-26-blocks), all four cores used fewer cycles at 22 and 25 blocks. Savings ranged from 0.52% to 0.77% at 22 blocks and from 1.00% to 1.12% at 25. At 26 blocks every core used 0.74% to 0.92% more cycles than the push.

In the [71-length sweep](results/hashes/summary.md#effect-of-block-count), 18 of 32 SAD and 22 of 39 Q8 lengths used fewer cycles. Geometric mean cycles fell 0.18% for SAD and rose 0.007% for Q8. In the [longer alternating trials](results/hashes/summary.md#longer-alternating-counter-trials) at standard sizes, cycles changed by −1.87% for lookup, +0.19% for histogram, −0.54% for SAD and −0.09% for Q8.

After the [histogram sweep](results/hashes/summary.md#histogram-length-and-distribution), the Pi repeated six cases and Q8 at 255 blocks with the same three workers and 15 rounds of about 180 ms each. These samples appear in the three-way tables. The 5.0% slowdown at 31 words with sixteen bins shrank to 0.10%. At 32 words with sixteen bins, cycles fell 12.25% relative to the push. At 31 words with 256 bins, 32 with two bins, 96 with one bin and 511 with four bins, cycles rose 0.89%, 1.91%, 3.64% and 1.50% respectively. At 255 Q8 blocks, cycles rose 0.44% relative to the push.

After integrating the Apple and Windows updates through `23298a1`, the Pi rebuilt `55660fa` and [checked all 15 workloads](results/hashes/merged.json). The native compiler, the macOS cross-build and the unpacked Linux ARM64 compiler reproduced all three timed executables byte for byte. The performance comparisons exclude the smoke test.

### Overlapping probes, two-bin counts and block remainders

The Pi rebuilt the push at `98a1deb`, including the Apple and Windows updates through `b3c11e3`. Its three workers matched the [previous run](results/hashes/final.json) byte for byte. The optimized compiler at `ed7110a` used the same benchmark sources, inputs, reference outputs and flags. The three-way checks include the workers from `4f48d06`, before the previous round of tuning.

* **[Lookup](../../src/arch/a64/record.h)** starts each subsequent batch of six hashes two queries early. Only the disjoint path with a constant multiplier can do this. The output may alias the table, so each table read still follows all earlier output stores. The retry loop now checks for wraparound every 34 slots.
* **[Histogram](../../src/arch/a64/word_loops.h)** combines the eight updates to a single bin after verifying the repeated pattern. For two bins, XOR with the lower key maps valid bytes to zero or one. Squaring these bytes with UDOT counts the upper bin. A tree of vector ORs retains every unexpected high bit for a separate unsigned range check. If it fails, the general loop starts again with the original counters.
* **[SAD](../../src/arch/a64/byte_windows.h)** tests the low two bits after the last complete quartet. Two or three remaining blocks use independent accumulators and a paired result store. One remaining block uses the original indexed loads with the loop back edge removed.
* **[Q8 dot](../../src/arch/a64/byte_windows.h)** counts down the remaining complete blocks. The last output pointer advances with the input pointers. After 24 results in a group, one or two remaining dots share the initial loads. A separate three-dot path leaves the full quartet free of individual result checks.

In the [paired comparison](results/overlap/summary.md#effect-of-the-cortex-a76-optimizations) on standard inputs, lookup fell from 5.2360 to 5.1285 µs per call. User cycles fell from 12,502 to 12,261 (−1.93%) and retired instructions from 41,975 to 41,966. The slowest tuned sample took less CPU time per call than the fastest starting sample. The four other workloads had overlapping ranges. Median cycles changed by −0.02% for histogram, +0.12% each for SAD and Q8, and −0.05% for varints. The native worker grew from 53,504 to 54,656 bytes and the C worker from 31,744 to 32,832 bytes. The C++ worker stayed at 19,904 bytes.

In the [three-way Q8 trials](results/overlap/summary.md#q8-short-inputs-and-wide-loop-remainders), the 21-block case fell from 49.20 to 48.94 cycles (−0.53%), below the 49.04 cycles of `4f48d06`. At 26 blocks the revised dispatch removed two instructions and recovered nearly all the previous loss. The median fell from 59.13 to 58.64 cycles (−0.82%), within 0.06% of the earlier 58.60. At 25 blocks cycles fell another 0.39%. Two, three and seven blocks each retired one fewer instruction with cycle changes within 0.01%. At 18 and 27 blocks cycles rose 0.27% and 0.28% despite lower instruction counts. At 255 and 256 blocks the changes were +0.10% and −0.36%.

The [three-way histogram trials](results/overlap/summary.md#dense-lookup-histogram-and-sad) show the biggest savings where counters repeat most often.

| Input | Earlier cycles | Push cycles | Tuned cycles | Change vs push | Instructions, push → tuned |
|---|---:|---:|---:|---:|---:|
| 96 words, 1 bin | 139.20 | 142.39 | 115.74 | −18.71% | 370 → 341 |
| 32 words, 2 bins | 110.10 | 112.15 | 106.55 | −4.99% | 317 → 308 |
| 128 words, 2 bins | 161.81 | 160.27 | 147.05 | −8.25% | 443 → 401 |
| Full length, 1 bin | 1,259.76 | 1,261.20 | 1,231.12 | −2.38% | 4,120 → 4,091 |
| Full length, 2 bins | 2,161.45 | 2,161.12 | 1,679.17 | −22.30% | 5,651 → 4,245 |

The four-, eight- and sixteen-bin full-length cases stayed within 0.04% of the push. At 96 words with four bins, cycles rose 0.61% relative to the push but stayed 3.63% below the earlier build. At 511 words with four bins the change was −0.01% versus the push and +1.58% versus the earlier build.

SAD beat both controls at 3, 4 and 26 blocks, using 0.91%, 1.31% and 1.74% fewer cycles than the push. The revised cleanup removed 10 instructions for a pair and 17 for a triple. At 6 and 7 blocks that saved 3.84% and 6.80% of cycles. At 24, 28 and 32 blocks the instruction counts stayed constant while median cycles rose 0.91%, 0.58% and 0.33% respectively. At one and two blocks cycles rose 0.34% and 0.30%.

Lookup used fewer cycles and retired fewer instructions than the push at all eight occupancies. Cycle reductions ranged from 0.36% at 768 occupied slots to 3.39% at 832. At 992 slots the new code saved 591 instructions and 1.05% of cycles per call. Branch misses varied with density, rising from 27.65 to 38.44 at 768 slots and falling from 42.01 to 29.64 at 832.

In the [per-core SAD trials](results/overlap/summary.md#sad-on-individual-cores), all four cores used fewer cycles at 3, 4, 6, 7, 17, 26 and 27 blocks. The savings at 7 blocks ranged from 6.81% to 6.84%. At 26 blocks they ranged from 1.93% to 2.04%. All four cores used more cycles at 24, 28 and 32 blocks, by 0.78–1.29%, 0.70–1.00% and 0.19–0.31% respectively. One block varied by core, from −1.55% to +1.26%. In the [three-worker lookup test](results/overlap/summary.md#lookup-across-three-builds) each core saved between 1.67% and 2.67% versus the push.

In the [first pinned Q8 comparison](results/overlap/summary.md#q8-on-individual-cores) and the [independent repeat](results/overlap/summary.md#q8-repeat-at-21-22-25-26-28-and-255-blocks), all four cores used fewer cycles at 21, 25 and 26 blocks. The savings at 26 ranged from 0.74% to 0.87%. All four used 0.09–0.19% more cycles at 28 blocks. At 22 blocks core 3 was 4.48% slower in the first test and 0.03% slower on repeat. The other cores stayed within 0.10% in both tests. At 255 blocks, the per-core changes ranged from −0.33% to +0.22%.

In the [71-length sweep](results/overlap/summary.md#effect-of-block-count), 21 of 32 SAD and 29 of 39 Q8 lengths used fewer cycles. Geometric mean cycles fell by 1.06% for SAD and 0.59% for Q8. In the [longer alternating trials](results/overlap/summary.md#longer-alternating-counter-trials) at standard sizes, lookup used 2.89% fewer cycles and branch misses fell from 28.32 to 22.90 per call. Histogram, SAD and Q8 cycles changed by −0.03%, +0.27% and −0.28%.

The Pi rebuilt the merged sources at `dfedf27` with the Apple changes through `484f168` and [checked all 15 workloads](results/overlap/merged.json). The native compiler, macOS cross-build and unpacked Linux ARM64 compiler reproduced the three timed executables byte for byte. The sustained measurements exclude smoke timings. The board reported no throttling in 97 readings during the four-compiler run.

After that rebuild the Pi repeated four cases on each core using the same workers. Q8 at 14 blocks rose 4.63% in the unpinned three-way trial but fell 0.41–0.47% on each core. The 5-block Q8 case saved 5.40–5.52% per core. At 8 Q8 blocks each core used 0.23–0.69% more cycles and at 9 SAD blocks each used 0.87–1.05% more. The per-core tables include those follow-up trials.

### Longer probes and short vector tails

The Pi rebuilt the push at `be1de4a` as the control for `f986393`. After main integrated FTLC 0.6.2, all three benchmark binaries changed. The Pi reran all 15 workloads at `871a70b` and compared that merge with both the push and main at `8437574`. The first short-input measurements exposed an extra move and branch on each trip through the caller. The Pi reran all 15 workloads at `172bb33` after correcting the loop code. This checkout includes the release updates through `b568102`. Cross-compiling the three baseline workers at `8437574` and `b568102` produced identical binaries.

The trials used the Cortex-A76 performance counters to compare user cycles, instructions and branch misses. Short runs with identical lookup binaries sometimes differed by several percent in cycles, so the comparisons below include separate runs on individual cores.

* [Loop code generation](../../src/arch/a64/codegen.cpp) gives the final value of a running sum its own live range on a single-predecessor exit. This lets the register allocator keep an addition in the same register as its input across the loop branch. For an unsigned unit-step loop from zero with a proven nonzero limit, a counter used only for the loop test can start at the negated limit and increment to zero. The test works modulo the counter width, even above the signed maximum.
* [Lookup](../../src/arch/a64/record.h) checks for wraparound every 40 retries on large tables, up from 34. This saves checks on long collision chains but leaves six more positions near the end of the table on the masked path. The six-key schedule remains in place. Every record load still follows the preceding output stores.
* [Histogram](../../src/arch/a64/word_loops.h) validates every complete 16-byte vector for 4, 8 or 16 bins. At 191 words the scalar loop handles three words instead of 31. A failed check restarts from word zero before any counter changes. The compiler defers the choice of counter banks until it needs the general path. The two-bin path retains its eight-vector loop because shorter groups cost cycles on full inputs.
* [SAD](../../src/arch/a64/byte_windows.h) tests the original block count against the next group boundary. A run of 24 blocks takes the remainder exit after three groups of eight. The rounded count is computed only on entry to the remainder path. Trials with eight simultaneous reductions cost more cycles than the two successive groups of four.
* [Q8 dot](../../src/arch/a64/byte_windows.h) writes the second quartet at fixed offsets before merging short and long input pointers. Exactly eight blocks can return directly. For the first two partial quartets after a wide half, the first loads overlap the low-bit tests for a single or paired result. The triple at 27 blocks starts on a 32-byte boundary.

In the [paired comparison against the push](results/exits/summary.md#effect-of-the-cortex-a76-optimizations), the standard workloads showed little change in CPU time. In the [comparison with main](results/exits/summary.md#isolating-the-pi-changes-on-ftlc-062) both compilers used the FTLC 0.6.2 codebase. Each table uses a separate run. All CPU-time sample ranges overlapped between the two workers.

| Workload | Cycles vs push | Cycles vs main | Instructions vs main |
|---|---:|---:|---:|
| Lookup | −0.25% | −0.10% | 41,965 → 41,949 |
| Histogram | +0.04% | −0.02% | 67,196 → 67,198 |
| SAD | −0.08% | −0.05% | 2,078 → 2,068 |
| Q8 dot | −0.06% | +0.06% | 1,600 → 1,597 |

The native worker grew from 54,656 bytes at the push to 56,704 bytes. The C worker shrank from 32,832 to 32,384 bytes and the C++ worker from 19,904 to 19,712 bytes. These changes include the upstream update.

In the [35 Q8 checks](results/exits/summary.md#q8-short-inputs-and-wide-loop-remainders) the tuned executable used fewer cycles than main at every length. Against the push, 26 lengths improved. The largest increase was 0.62% at 10 blocks. At one block, the first build after the upstream merge needed 29 instructions and 9.04 cycles. The final build needed 26 instructions and 8.02 cycles, compared with 27 and 8.02 at the push.

The [three-way trials](results/exits/summary.md#dense-lookup-histogram-and-sad) used 15 rounds for each input. The table shows median user cycles per call.

| Input | Main `8437574` | Push `be1de4a` | Tuned `172bb33` | vs push |
|---|---:|---:|---:|---:|
| Q8, 2 blocks | 10.00 | 9.50 | 9.24 | −2.80% |
| Q8, 3 blocks | 11.50 | 11.00 | 10.63 | −3.39% |
| Q8, 8 blocks | 21.20 | 21.27 | 20.80 | −2.23% |
| Histogram, 31 words, 16 bins | 325.02 | 325.14 | 337.07 | +3.67% |
| Histogram, 32 words, 4 bins | 133.10 | 132.71 | 129.30 | −2.57% |
| Histogram, 96 words, 4 bins | 196.91 | 197.37 | 193.05 | −2.19% |
| Histogram, 191 words, 4 bins | 541.56 | 539.96 | 322.80 | −40.22% |
| Histogram, 191 words, 8 bins | 667.77 | 672.27 | 514.99 | −23.39% |
| Histogram, 511 words, 4 bins | 866.79 | 867.32 | 639.62 | −26.25% |
| SAD, 1 block | 25.28 | 24.21 | 23.91 | −1.24% |
| SAD, 3 blocks | 60.51 | 59.70 | 60.35 | +1.09% |
| SAD, 24 blocks | 422.18 | 418.61 | 419.25 | +0.15% |
| SAD, 28 blocks | 494.08 | 494.23 | 493.26 | −0.20% |
| SAD, 32 blocks | 556.56 | 555.71 | 556.26 | +0.10% |

SAD used fewer cycles than main at 17 of 18 lengths. It cost 0.02% more at 29 blocks. Against the push, five lengths used fewer cycles, even though all 18 retired fewer instructions. The largest increase was at three blocks.

Lookup used fewer cycles than the push at five of eight occupancies. At 768 occupied slots the median fell by 1.09% and branch misses fell from 34.15 to 30.02 per call. At 832 slots, branch misses rose from 24.91 to 36.51 and cycles rose by 1.17%. The 960-slot case was the only one with more instructions, up 214 per call. At 992 slots the new code saved 532 instructions and 0.16% of cycles.

The [per-core SAD trials](results/exits/summary.md#sad-on-individual-cores) showed savings against the push on every core at 1, 17 and 28 blocks. At 3 blocks all four cores regressed by 1.05–1.15%, and at 6 blocks by 0.87–0.96%. At 24 blocks the changes ranged from −0.03% to +0.38%, and at 32 from −0.20% to +0.19%.

In the [per-core Q8 trials](results/exits/summary.md#q8-on-individual-cores), all four cores used fewer cycles than the push at every length from 2 through 8. At 8 blocks the savings ranged from 2.11% to 2.71%. The [repeat](results/exits/summary.md#q8-repeat-at-selected-lengths) confirmed savings of 2.21–2.49% at 8 and 0.96–1.05% at 27. At 28 blocks all four cores used 0.08–0.11% more cycles in the repeat. At 9, 10 and 29 blocks the follow-up found increases on all four cores, up to 0.73% at 10. The slowdown on core 1 at 23 blocks did not recur.

In the separate [71-length sweep](results/exits/summary.md#effect-of-block-count), Q8 used fewer cycles at 27 of 39 lengths, with a 0.67% reduction in geometric mean cycles. SAD improved at 11 of 32 lengths and its geometric mean rose 0.18%. In the [longer alternating trials](results/exits/summary.md#longer-alternating-counter-trials) at standard sizes, cycle changes against the push were +0.02% for lookup, +0.09% for histogram, −0.02% for SAD and +0.32% for Q8.

In the [per-core histogram repeat](results/exits/summary.md#histogram-on-individual-cores), the 31-word, 16-bin case used 3.02% more cycles on core 3 and 0.39–4.54% fewer on the other cores. This length falls below the 32-word vector threshold. Four-bin inputs at 96, 191 and 511 words improved on every core. The 191-word reduction ranged from 40.02% to 40.27%. The full-size four-bin case cost 0.21–0.56% more cycles on every core.

The [standard suite](results/exits/summary.md) recorded 600 samples at `-O3 -mcpu=cortex-a76`. The board reached 68.85 °C and reported no throttle flags across 96 readings. The packaged Linux compiler reproduced all three timed executables. The Pi also checked additional SAD and Q8 constant bounds, a lookup crossing the 32-bit subscript boundary and the original compiler tests with hardware features enabled and disabled.

### Four-bin counts and short reductions

The starting point is `b7dc178`. The Pi rebuilt the compiler and all three workers from that revision before tuning. Their hashes matched the previous run. The three-way checks also include `be1de4a`, the revision before the last round of tuning.

For four aligned histogram bins, XOR maps the sampled range to values from zero to three. Three unsigned byte dot products compute the sum of those values, the number of odd bytes and the sum of the odd values. Subtracting the odd count from the odd sum gives twice the number of threes. Subtracting the odd sum from the total value gives twice the number of twos. The other counts follow by subtraction. This removes the four separate equality masks from each vector.

Each lane also accumulates the bitwise OR of the normalized bytes. If any lane exceeds three, the histogram restarts from the first word before any count reaches memory. The fast path checks fewer than 2²⁹ words so that doubling any byte count fits in 32 bits. The vector loop leaves at most three words for scalar cleanup.

For lookup, the disjoint path fetches each group of six query keys three probes early and computes its hashes one probe early. The final two keys join the last full group. This schedule moves only query loads and arithmetic. Record reads still follow all earlier stores and termination tests. The overlap fallback and the 40-retry guard are unchanged.

For SAD, a short input loads one cache line from each plane and tests for three blocks first. A triple enters its three independent accumulations after a single length test.

The [first Q8 revision](results/fourbins/initial-q8.csv) kept short inputs separate from the wide loop through 15 blocks. It saved 2.80% at ten blocks but cost 12.43% at one block. The caller recomputed the output address, and aligning the second half of the 32-block loop added four NOPs per trip. The Pi reran all benchmarks after the following changes.

Q8 now uses fixed addresses through the third quartet. Inputs of 9 to 11 blocks finish directly. At 13 to 15 blocks the two input planes and the output share the last partial quartet with the wide loop. The first loads in that quartet overlap tests of the two low bits of the original count. The caller can reuse the output address and the wide loop has its original instruction count again.

The Pi ran [all 15 workloads](results/fourbins/summary.md) with GCC 12.2, Clang 19.1.7, FTLC 0.6.2 and FTFTLC at `8898153`. FTFTLC had the lowest median CPU time on all 15. The geometric mean speedup was 1.89× over the fastest rival per workload. The board reported no throttling in 105 readings during the run, with temperatures from 56.75 to 68.85 °C.

The [separate comparison with the push](results/fourbins/summary.md#effect-of-the-cortex-a76-optimizations) used the standard fixtures. Each change below compares medians per call.

| Workload | CPU time | User cycles | Instructions |
|---|---:|---:|---:|
| Lookup | −1.57% | −1.68% | −2.91% |
| Histogram | −0.09% | −0.05% | 0.00% |
| SAD | +0.03% | +0.06% | 0.00% |
| Q8 dot | −0.03% | 0.00% | 0.00% |
| Varints | +0.03% | −0.02% | 0.00% |

The three-way comparisons used 15 rounds per case, rotating the order of the workers. These are median user cycles per call from the [Q8 sweep](results/fourbins/summary.md#q8-short-inputs-and-wide-loop-remainders) and the [SAD, histogram and lookup trials](results/fourbins/summary.md#dense-lookup-histogram-and-sad). The final column compares the tuned build with the push.

| Input | Earlier `be1de4a` | Push `b7dc178` | Tuned `8898153` | vs push |
|---|---:|---:|---:|---:|
| Q8, 9 blocks | 24.23 | 24.23 | 23.36 | −3.60% |
| Q8, 10 blocks | 26.02 | 26.16 | 25.25 | −3.48% |
| Q8, 11 blocks | 28.19 | 27.97 | 27.61 | −1.28% |
| Q8, 14 blocks | 34.55 | 34.33 | 34.42 | +0.26% |
| SAD, 3 blocks | 59.71 | 60.33 | 59.71 | −1.03% |
| SAD, 6 blocks | 117.59 | 118.73 | 119.53 | +0.67% |
| Four bins, 32 words | 133.02 | 129.31 | 124.59 | −3.65% |
| Four bins, 96 words | 201.48 | 193.08 | 176.19 | −8.75% |
| Four bins, 191 words | 539.69 | 321.65 | 279.90 | −12.98% |
| Four bins, 511 words | 867.87 | 639.91 | 537.75 | −15.96% |
| Four bins, full input | 4,222.84 | 4,229.25 | 3,393.65 | −19.76% |
| Eight bins, 32 words | 172.51 | 168.94 | 171.48 | +1.50% |
| Two bins, 128 words | 146.99 | 140.74 | 144.52 | +2.68% |

At ten blocks Q8 retired 92 instructions per call, down from 97. The largest cycle increase across the 35 Q8 sizes was 0.26% at 14 blocks. Three-block SAD retired 170 instructions, down from 172. The full four-bin histogram retired 9,514 instructions, down from 11,550.

Lookup retired fewer instructions at all eight occupancies. It took fewer cycles at six of them, including reductions of 1.98% at 800 occupied slots and 1.91% at 832. At 960 and 992 occupied slots branch misses rose from 45.34 to 70.81 and from 78.58 to 93.48 per call. Cycles increased by 0.43% and 0.10% respectively. Both remained below the earlier build.

In the pinned trials, each core used fewer cycles than the push at all three target inputs. The savings were 3.50–3.61% for [ten-block Q8](results/fourbins/summary.md#q8-on-individual-cores), 1.02–1.05% for [three-block SAD](results/fourbins/summary.md#sad-on-individual-cores) and 19.53–19.86% for the [full four-bin histogram](results/fourbins/summary.md#histogram-on-individual-cores). Six-block SAD used 0.71–0.74% more cycles on every core. The separate [length sweep](results/fourbins/summary.md#effect-of-block-count) showed fewer cycles at 31 of 39 Q8 lengths and 16 of 32 SAD lengths.

### Masked retries and short histograms

The control is `e3d178b` on main. The Pi rebuilt all three workers and matched their SHA-256 hashes to the previous run. The three-way checks also include the workers from `b7dc178`, before the previous round of tuning.

**Lookup.** The range check now covers 46 retries on large tables. When a probe reaches the end of the table, up to four masked retries share the next range check. Every record load still follows the preceding hit or empty-slot test. The tests cover chains ending at each step on either side of slot zero.

**Histogram.** The two-bin path now runs two independent UDOT sums alongside its validation tree. Eight- and sixteen-bin inputs use four comparisons per vector in each eight-bin pass. Clearing bit 2 groups the bytes into four pairs. Squaring a signed equality mask with SDOT counts both members, and taking its dot product with a CMTST mask counts just the upper member. Subtraction gives the lower count. The sum of the pair totals must match the input length in bytes before any bin is updated.

**SAD.** For five to seven blocks the first four results have fixed addresses, so the remaining one to three can use fixed offsets too. Six blocks go directly to a pair of independent SAD accumulators. Larger runs keep the general tail.

**Q8 dot.** The short path uses the low count bit to select one or two results. When five to seven blocks are present, the first four have already been stored. The two low count bits distinguish the remaining one, two or three outputs. The 32-block loop is unchanged.

The [paired measurements](results/latest/summary.md#effect-of-the-cortex-a76-optimizations) compare the standard inputs with the push. Changes use median values per call. The time ranges overlapped for every workload. Lookup retired 110 fewer instructions per call.

| Workload | CPU time | User cycles | Instructions |
|---|---:|---:|---:|
| Lookup | +0.07% | −0.01% | −0.27% |
| Histogram | −0.14% | −0.15% | 0.00% |
| SAD | +0.18% | +0.01% | 0.00% |
| Q8 dot | +0.14% | +0.12% | 0.00% |
| Varints | +0.06% | +0.07% | 0.00% |

The [15-workload run](results/latest/summary.md) used the compiler from `ca42d24`. FTFTLC recorded the lowest median CPU time on all 15 workloads. The geometric mean speedup was **1.89×** over the fastest competitor for each workload, 2.34× over GCC, 2.14× over Clang and 2.48× over FTLC. All 600 samples ran for at least two CPU seconds each. The 100 temperature readings ranged from 56.2 to 69.4 °C. All throttle flags were zero.

The [SAD, histogram and lookup trials](results/latest/summary.md#dense-lookup-histogram-and-sad) and [Q8 trials](results/latest/summary.md#q8-short-inputs-and-wide-loop-remainders) rotated all three builds through 15 rounds. Values are median user cycles per call. The last column compares the new build with the push.

| Input | `b7dc178` | `e3d178b` | `ca42d24` | Change |
|---|---:|---:|---:|---:|
| SAD, 5 blocks | 101.15 | 101.51 | 100.68 | −0.81% |
| SAD, 6 blocks | 118.68 | 119.64 | 113.72 | −4.95% |
| SAD, 7 blocks | 135.51 | 135.48 | 133.78 | −1.26% |
| Eight bins, 32 words | 168.89 | 168.77 | 157.23 | −6.84% |
| Two bins, 128 words | 140.77 | 144.14 | 139.66 | −3.11% |
| Eight bins, full input | 8,356.68 | 8,360.72 | 7,629.22 | −8.75% |
| Sixteen bins, full input | 16,638.34 | 16,635.72 | 15,203.48 | −8.61% |
| Lookup, 960 slots occupied | 40,592.10 | 40,391.80 | 40,125.01 | −0.66% |
| Lookup, 992 slots occupied | 75,544.31 | 75,166.84 | 74,883.22 | −0.38% |
| Q8, 5 blocks | 14.62 | 14.51 | 14.08 | −2.92% |
| Q8, 7 blocks | 18.99 | 18.98 | 19.10 | +0.64% |
| Q8, 8 blocks | 20.80 | 20.79 | 20.55 | −1.19% |

Six-block SAD retired 356 instructions per call, up from 328, while completing in fewer cycles. The two short histogram cases retired 37 and 16 fewer instructions respectively. At 960 and 992 occupied slots, lookup retired 453 and 1,058 fewer instructions per call. Branch misses fell from 55.33 to 49.31 and from 75.80 to 68.86. At 768 and 896 occupied slots, lookup used 0.49% and 0.30% more cycles.

The [per-core SAD checks](results/latest/summary.md#sad-on-individual-cores) showed a 4.86–4.97% reduction at six blocks. The [histogram checks](results/latest/summary.md#histogram-on-individual-cores) showed reductions of 6.56–8.32% at 32 words with eight bins and 3.43–4.15% at 128 words with two bins. [Dense lookup](results/latest/summary.md#dense-lookup-on-individual-cores) took 0.01–0.41% fewer cycles at 960 occupied slots and 0.04–0.94% fewer at 992. Other compilation jobs were active during the dense lookup checks, so small differences merit caution.

[Q8 on individual cores](results/latest/summary.md#q8-on-individual-cores) used 3.12–3.29% fewer cycles at five blocks and 1.12–1.26% fewer at eight. At seven blocks it used 0.69–0.77% more despite retiring two fewer instructions. In the separate [length sweep](results/latest/summary.md#effect-of-block-count), Q8 used fewer cycles at 26 of 39 lengths and SAD at 14 of 32. The largest increases were 1.40% for Q8 at 256 blocks and 0.80% for SAD at 25.

The [histogram length sweep](results/latest/summary.md#histogram-length-and-distribution) found lower cycle counts at 10 of 11 eight-bin lengths and all 11 sixteen-bin lengths. Shorter runs with one or four bins were mixed. At 64 words the single-bin case took 8.3% more cycles and four bins took 4.1% more. At 128 words the single-bin case took 4.8% more. The additional pinned checks at those three inputs gave increases of 7.89%, 4.14% and 3.62% respectively, comparing medians of the 36 samples per build. Four bins at 32 words also cost 0.77–0.98% more on every core. The 3.09% increase at 31 words with sixteen bins in the three-way trial varied by core, from −0.11% to +3.93%.

## Verification and measurement

Use ARM64 Linux with the three extensions, GCC and G++, binutils, Git and Python 3.10 or later. The fixture preparation fetches the pinned IR960 checkout.

```sh
sh build-linux.sh
python3 study/prepare.py
sh study/rpi5/check.sh
python3 benchmarks/standard.py --rpi5 --smoke --labels ftftlc gcc
```

The [checks](check.sh) compare output against GCC at three optimization levels, inspect instructions and feature overrides, exercise overlapping copies and [1,025 heap lengths](heap.c) next to a protected page, and compare gzip streams with CRC enabled and disabled. The assembly checks verify that all five terminating-byte paths branch back to a 32-byte-aligned decoder entry and that the SAD and Q8 reductions store their low words directly from SIMD registers. The [kernel tests](kernels.c) cover full-width FIR inputs, broken coefficient symmetry, truncated varints, bitwise fluid results for 0 through 12 steps, three lookup masks, overlapping queries and results, six histogram distributions at every length from 0 to 576 words, eight-byte patterns with a mismatch at each input position, all 128 aligned two-bin ranges, 64 four-bin ranges, 32 eight-bin ranges and 16 sixteen-bin ranges with preloaded counters and a mismatch at every byte position, and all 16,777,216 combinations of source, destination and alpha for an eight-bit channel. The [loop tests](loop_exits.c) cover zero-trip and do-while loops, early exits, 32- and 64-bit counters, sums that wrap and limits above the signed maximum. The [SAD test](sad.c) covers 0 through 32 blocks. The [Q8 test](q8.cpp) covers 0 through 256 blocks with disjoint static arrays. Both check for writes past the result. The [grouped lookup tests](../apple_groups/check.c) cover 42,120 cases including misalignment, overlap and partial groups. The lookup tests move the single empty slot through a 32-slot table and force up to 1,023 retries in a larger table to exercise wraparound and the retry back edge. Histogram tests also shift both arrays by a word and check the guards around the result. For 4, 8 and 16 bins they move a mismatched byte across the last complete vector boundary at lengths 36 through 63. They exercise all 256 repeated bytes near counter wraparound and corrupt each high bit in every byte of a middle batch. For chains of 39 through 81 retries starting in slots 982 through 984, they check hits and empty slots at every query count from 31 through 65. The [standard suite](../../benchmarks/README.md#standard-native-suite) verifies all 15 workloads and records the requested flags and available board model in `build/standard/smoke.json`.

An additional [wraparound test](lookup_wrap.c) needs room for a 16 GiB virtual mapping. It touches just two pages and leaves the gap inaccessible. The query subscript crosses zero on the fifth iteration. The cases also include zero queries and a final comparison limit of zero.

```sh
gcc -O0 study/rpi5/lookup_wrap.c -o build/wrap-ref
build/ftftlc -mcpu=rpi5 -O3 study/rpi5/lookup_wrap.c -o build/wrap-test
build/wrap-ref > build/wrap.expected
build/wrap-test > build/wrap.actual
cmp build/wrap.expected build/wrap.actual
```

## Measurements on the board

The [latest four-compiler report](results/latest/summary.md) includes the [raw samples](results/latest/final.json), [per-call hardware counts](results/latest/medians.csv) and controlled comparisons for varints, lookup, histogram, SAD and Q8 dot. Earlier runs cover [four-bin counts and short reductions](results/fourbins/summary.md), [longer probes and short vector tails](results/exits/summary.md), [overlapping probes, two-bin counts and block remainders](results/overlap/summary.md), [lookup hashes, short histograms and vector tails](results/hashes/summary.md), [batched lookup and vector histograms](results/batched/summary.md), [Q8 early loads and SAD layout](results/early/summary.md), [dense lookup and short vector tails](results/linear/summary.md), [four-bin histograms and short Q8](results/quartets/summary.md), [grouped lookup and Q8 remainders](results/groups/summary.md), [Q8 pairs and short histograms](results/pairs/summary.md), [Q8 at 20 to 30 blocks](results/halves/summary.md), [Q8 boundaries and SAD tails](results/tails/summary.md), [varint alignment and Q8 boundaries](results/alignment/summary.md), [short inputs and the varint regression](results/short/summary.md), [block scheduling and short inputs](results/blocks/summary.md), [lookup recovery and loop scheduling](results/recovery/summary.md), [heapsort, composite, varints and fluid](results/blend/summary.md), [lookup, histogram and SAD](results/lookup/summary.md), [FIR, varints, fluid and SAD](results/four/summary.md) and [heapsort](results/summary.md). Run `python3 study/rpi5/report.py` to validate all twenty-one sets of saved measurements and check the tables. Use `--write` to regenerate the tables.

To repeat the experiment, put Clang and GCC on the path alongside their C++ frontends. The standard Linux build already supplies the pinned upstream FTLC driver. Save the original FTFTLC driver as `build/before` before rebuilding with the optimization if a comparison is desired.

```sh
# Optional varint comparison with the native compiler from 6af77b5
nice -n 19 python3 benchmarks/standard.py --rpi5 --perf --names varints \
    --labels ftftlc --previous historical/build/ftftlc
cp build/standard/run.json build/reference.json
# Optional two-worker comparison with the saved driver
nice -n 19 python3 benchmarks/standard.py --rpi5 --perf --names lookup histogram sad q8 varints \
    --labels ftftlc --previous build/before
cp build/standard/run.json build/control.json
for lang in native c cpp; do
    cp build/standard/$lang/previous build/previous-$lang
done
# Full four-compiler run
nice -n 19 python3 benchmarks/standard.py --rpi5 --perf
cp build/standard/run.json build/final.json
# Optional short alternating trials with the two sets of worker binaries
for lang in native c cpp; do
    cp build/previous-$lang build/standard/$lang/previous
done
nice -n 19 python3 study/rpi5/probe.py
```

The [probe runner](probe.py) writes `probes.csv`, `histogram.csv`, `histogram-lengths.csv`, `lookup-density.csv` and `lengths.csv` under `build/rpi5-probes`. It expects the paired comparison's `previous` and `ftftlc` executables in the `native`, `c` and `cpp` worker directories. For the additional short-input comparisons, pass `--original build/original`. Put the C and C++ workers compiled by `7744d4a` at `build/original/c/previous` and `build/original/cpp/previous`. Put those compiled by `6af77b5` at `build/original/c/ftftlc` and `build/original/cpp/ftftlc`. The runner checks all four SHA-256 hashes against the [saved control](results/blocks/control.json) before writing `recovery.csv`.

For the three-way checks, place the workers from `b7dc178` in `build/original/{native,c,cpp}/b7dc178`. The [previous comparison](results/fourbins/control.json) supplies SHA-256 hashes for both the earlier workers and the push at `e3d178b`. The three-way checks cover Q8 (`boundaries.csv`), lookup on each core (`lookup-verify.csv`), eight lookup densities, histograms with 1, 2, 4, 8 and 16 active bins, fourteen short histogram cases and eighteen SAD lengths (`regressions.csv`). Pass `--retry-control build/original/native/b7dc178` to run only the three-worker lookup check. The runner also measures Q8 at 2 through 8, 10, 14, 16 through 32, 255 and 256 blocks (`cores.csv`) and SAD at 1 through 9, 17, 24, 26, 27, 28, 29 and 32 blocks (`sad-cores.csv`) on each allowed core in turn and restores its affinity afterward. The runner repeats the per-core Q8 tests for 15 selected lengths in `repeat.csv`. It also checks fourteen histogram cases (`histogram-repeat.csv`) and lookup at 896, 928, 960 and 992 occupied slots (`dense-cores.csv`) on each core. The `lookup-cores.csv` trials run both lookup workers on each core, alternating the first worker over ten rounds. The additional `extended.csv` trials alternate the two current workers at full length for 15 rounds of about 400 ms each.

The historical lookup check used a separate saved pre-regression compiler with `--names lookup --labels ftftlc --previous PATH`. Run the short trials before changing either worker.

Each sustained invocation replaces `build/standard/run.json` and `build/standard/summary.md`. The optional [Linux perf group](../../benchmarks/rpi5_perf.py) needs permission to count user events for child processes. If unavailable, omit `--perf` for CPU timing alone. Record load, clock and throttle conditions on the board when comparing runs.
