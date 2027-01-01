# Q8 at 31 blocks on Apple M4 Max

[All 15 results](results.md) · [Q8 by length](results.md#q8-by-block-count) · [Cleanup groups](results.md#q8-cleanup-groups) · [Three generations](results.md#three-ftftlc-generations) · [Disassembly](loops.asm)

At **31 blocks**, FTFTLC used **1.02% less CPU time than the prior build, 1.36% less than Apple Clang and 1.95% less than GCC**. It beat each in all ten [paired samples](lengths.json). The prior build's leads over Clang and GCC were 0.34% and 0.94% in the same run. Retired instructions fell from 216.16 to 188.16 per call.

FTFTLC led FTLC, Clang and GCC on median process CPU time, cycles and retired instructions in [all 15 standard workloads](results.md). The standard Q8 input is 256 blocks. The other lengths are separate diagnostics.

## Results per call

| Blocks | FTFTLC ns | Prior ns | Apple Clang 21 ns | GCC 16.2 ns | FTFTLC cycles | Prior cycles | Clang cycles | GCC cycles |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [8](q8_8.json.gz) | **4.225** | 4.244 | 4.347 | 4.471 | 11.43 | 11.43 | 11.73 | 12.06 |
| [31](q8_31.json.gz) | **15.273** | 15.430 | 15.483 | 15.577 | 42.79 | 43.20 | 43.41 | 43.75 |
| [256 standard](q8.json.gz) | 97.59 | **96.46** | 103.35 | 102.08 | 346.12 | 346.26 | 361.61 | 360.85 |

At eight blocks the [fixed-offset loads](../q8-eight/README.md#fixed-offset-loads) retained their advantage. FTFTLC used 2.80% less CPU time than Clang and 5.49% less than GCC. At 255 blocks, the new path also removed 28 instructions and reduced the median from 122.43 to 121.98 ns. All ten diagnostic lengths had lower medians than Clang and GCC.

At 256 blocks FTFTLC used 5.57% less CPU time than Clang and 4.40% less than GCC. It beat both in all ten [standard samples](results.md#paired-q8-cpu-time-in-ns-per-call). The time relative to the prior build varied across repeats. In the standard run, the median rose 1.17% as cycles fell 0.04%. The relative median absolute deviations were 1.65% and 1.86%. Including migrations gave 97.62 ns against 96.45 ns previously. The [four-worker test](results.md#q8-by-block-count) measured 126.99 versus 126.43 ns, while the [continuous unfiltered repeat](results.md#continuous-q8-control) measured 126.69 versus 127.55 ns. The data show a sustained lead over both external compilers with no consistent change in the full loop.

## Did the regression disappear?

The [previous study](../q8-eight/README.md) found that fixed offsets improved eight blocks but cost 0.72% in CPU time at 31. To separate that effect from changes in clock speed, the [three-generation comparison](results.md#three-ftftlc-generations) reran the same 31-block input concurrently on all three builds, Clang and GCC. The oldest worker's SHA-256 matches the control in the [previous archive](../q8-eight/run.json).

| FTFTLC build | Median ns | Median cycles | Retired instructions |
|---|---:|---:|---:|
| [Before fixed offsets](https://github.com/mitgor/ftftlc/commit/00c2a2307395be53d546f62d13b524c7297ffc10) | 16.604 | 42.781 | 208.09 |
| [Prior main](https://github.com/mitgor/ftftlc/commit/a2e67894165b413c64c6765058688297423c1d52) | 16.729 | 43.056 | 216.09 |
| [Streamed remainder](https://github.com/mitgor/ftftlc/commit/f6a7cc8be200302377a880cdfdbfd65e4d307f54) | **16.557** | **42.645** | **188.09** |

The new build used less CPU time and fewer cycles than each of the other four workers in all ten [31-block samples](generations/q8_31.json.gz). CPU time fell by 1.03% versus prior main and 0.29% versus the oldest worker. The gain over the oldest worker is small. At eight blocks the new build retained the 5.16% CPU-time reduction relative to that worker. At 256 blocks all three FTFTLC times were within 0.07% of one another.

## The 31-block path

Each output in the [C++ kernel](../../compute/kernels.cpp) sums 32 signed byte products. This measures the integer part of llama.cpp Q8_0 and excludes scaling and inference. The two 8 KiB planes are disjoint from the output. The [Apple ARM64 pass](../../../src/arch/a64/byte_windows.h) also handles unsigned byte dots. It requires a proven upper bound and separate global storage before using the large-array schedule.

A call with 31 blocks [enters the second half](loops.asm#L128) of the 32-block body. That computes 16 results and advances two input pointers and one output pointer. The [prior code](loops.asm#L646) rebuilt the input addresses and handled the remaining 15 as 8 + 4 + 2 + 1. Both larger groups had more work after them, so neither early exit helped. The [last block](loops.asm#L764) needed an index calculation and two single vector loads on the second plane.

The [new test](loops.asm#L209) runs only after a full half when more input remains. If the low four count bits are all set, exactly 15 blocks remain. This works at 31, 47, 63 and every subsequent multiple of 16 minus one in range. It uses the three pointers already in registers.

1. [Twelve blocks](loops.asm#L314) use six four-register loads per plane. Each load advances its pointer by 64 bytes. The last quartet stops lookahead. A paired store and a single vector store write the first 48 output bytes.
2. [Three blocks](loops.asm#L374) use six paired loads. Three independent accumulators consume their low halves, then their high halves. Two `ADDP` instructions reduce the first two results and `ADDV` reduces the last. The final stores write eight bytes and four bytes, ending exactly at the requested length.

| Executed after the common remainder check | Prior FTFTLC | FTFTLC |
|---|---:|---:|
| Input bytes / output bytes | 960 / 60 | 960 / 60 |
| Four-register loads with writeback | 0 | 12 |
| Paired / single vector loads | 29 / 2 | 6 / 0 |
| `SDOT` / `ADDP` / `ADDV` | 30 / 11 / 1 | 30 / 11 / 1 |
| Conditional branches | 6 | 1 |
| Instructions through the exit branch | 112 | 84 |

The static counts follow the executed paths in [the timed workers](loops.asm). The new test and body add 84 instructions (336 bytes) to this worker's Q8 region. Other nonempty remainders following a full half pay three more instructions. The [eight-block path](loops.asm#L43) branches past the new test because there are no full halves. An input of 15 also uses the existing cleanup. A 256-block call [exits before the new test](loops.asm#L207). The full loop retains the same instructions and registers, with eight trips of 156 instructions.

[Apple Clang](loops.asm#L791) and [GCC](loops.asm#L814) use one paired load, two single loads, two dependent signed dot products and a horizontal sum per block. Clang stores a single lane and counts down. GCC stores the low word and compares pointers. Both execute 341 loop instructions at 31 blocks and 2,816 at 256. These loop counts exclude dispatch and the outer worker loop. The measured times and counters include both.

## Verification and measurement

The [timed compiler](https://github.com/mitgor/ftftlc/commit/f6a7cc8be200302377a880cdfdbfd65e4d307f54) was built before integration with the Windows changes in PR #18. Rebuilding after integration produced byte-identical workers for all 15 workloads. The control is [main at a2e6789](https://github.com/mitgor/ftftlc/commit/a2e67894165b413c64c6765058688297423c1d52). It includes the [compositing and lookup changes](../../../study/apple_extended/README.md). Its Q8 assembly matches the [fixed-offset study](../q8-eight/loops.asm). The [report verifier](../batch_report.py) checks the source, fixture and worker hashes, the longest remainder, the fixed-offset groups, and the full-loop instructions. The [prefix tests](../q8_lengths.py) check every output byte at lengths 1 through 256. [Signed and unsigned tests](../../../study/apple_pair/remainders.c) also cover zero, invalid lengths, extrema, an odd distance between planes and output sentinels.

The [controller](../batches.py) runs five workers concurrently at `-O3` on an Apple M4 Max. It checks outputs before and after timing and verifies each batch's return sum. Workers warm up for three process CPU seconds and synchronize at the start of ten samples. Batches target 5 ms. Each sample accumulates at least two CPU seconds from batches with at least 99% of instructions retired on performance cores. macOS controls placement. All attempts are archived, including migrations.

The [continuous repeat](results.md#continuous-q8-control) includes all intervals without filtering. The [six lengths](results.md#q8-by-block-count) and [four cleanup cases](results.md#q8-cleanup-groups) use the performance-core rule with four workers. The [three-generation repeat](results.md#three-ftftlc-generations) adds the older worker to those four. Each number is the median across ten sample averages for repeated calls. Percentages use unrounded medians. Compare workers within a run because load and frequency varied.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite) on Apple Silicon. Build the timed compiler and the two controls in separate worktrees. Run the following from the repository root of the study revision.

```sh
git worktree add --detach build/q8-timed f6a7cc8
git worktree add --detach build/q8-control a2e6789
git worktree add --detach build/q8-before 00c2a23
sh build/q8-control/build-macos.sh
sh build/q8-before/build-macos.sh
sh build/q8-timed/build-macos.sh
python3 study/prepare.py
cp build/q8-timed/build/ftlc-a64-macos build/ftlc-a64-macos
cp build/q8-timed/build/ftftlc build/ftftlc
python3 benchmarks/standard.py --smoke --previous build/q8-control/build/ftftlc
python3 study/apple_release/check.py
sh benchmarks/compute/check-macos.sh
sh study/apple_pair/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/q8_lengths.py
python3 benchmarks/apple/q8_lengths.py --cleanup
FTLC_NOCACHE=1 FTLC_VERIFY_IR=1 build/q8-before/build/ftftlc -O3 \
  benchmarks/compute/kernels.cpp -o build/q8-before/build/previous
python3 benchmarks/apple/q8_lengths.py --before build/q8-before/build/previous
python3 benchmarks/apple/batch_report.py --q8-31 --local
otool -tvV build/standard/cpp/ftftlc
```

Local results go to `build/standard/batches/`. The older worker uses the same output filename as the previous study so the Mach-O identifier and signature match. On any host run `python3 benchmarks/apple/batch_report.py --q8-31` to verify the archived assembly, hashes, batches and tables.
