# llama.cpp Q8 on the M4 Max at 256 blocks

[All 15 results](results.md) · [Measured assembly](loops.asm) · [Standard counters](run.json) · [Continuous control](control.json) · [Six input lengths](lengths.json)

The [integer Q8_0 kernel](../../compute/kernels.cpp) multiplies two planes of signed bytes and sums each group of 32 products into a 32-bit word. At 256 blocks the worker reads 16 KiB and writes 1 KiB. It skips every cleanup path. This measures the integer dot product in isolation and excludes scales and model inference.

## What changed at full size

The new loop retires **328 fewer instructions per call**. Its median CPU time was 4.89% below Apple Clang and 3.75% below GCC. The prior compiler led them by 4.73% and 3.59% in the same run. The much smaller difference between the two FTFTLC timings falls inside sample variation.

| Median per 256 blocks | FTFTLC | Prior FTFTLC | Apple Clang 21 | GCC 16.2 |
|---|---:|---:|---:|---:|
| Process CPU ns | 94.32 | 94.48 | 99.16 | 97.99 |
| Cycles | 351.88 | 351.98 | 362.68 | 361.43 |
| Retired instructions | 1,268.39 | 1,596.39 | 2,830.47 | 2,834.47 |

The two FTFTLC builds each won five of the [ten paired samples](results.md#paired-q8-cpu-time-in-ns-per-call). Median absolute deviation in CPU time was 1.23% for the new build and 0.97% for the prior build. Including migrated batches gave 94.31 and 94.72 ns respectively.

The [continuous repeat](results.md#continuous-q8-control) included all intervals and measured 107.07 ns against 107.04 ns previously. A separate [four-worker P-core repeat](results.md#q8-by-block-count) measured 123.62 ns against 123.40 ns previously, 126.92 ns for Clang and 126.59 ns for GCC. FTFTLC led Clang and GCC at full size in all three runs. The small timing difference against prior FTFTLC changed direction. Only the instruction savings were consistent.

At 255 blocks, seven trips saved 287 instructions and CPU time rose from 127.21 to 127.59 ns. With one block, both FTFTLC versions retired about 36 instructions, but the new build took 6.01 cycles (1.69 ns) against 5.01 cycles (1.40 ns). The cleanup instructions match after adjusting branch addresses. Their placement moved by 164 bytes. These measurements do not isolate the cause of the one-cycle difference. Clang and GCC led on the shorter inputs, with all four compilers within 0.01 ns at three blocks.

Across the [15 standard workloads](results.md), FTFTLC had the lowest median CPU time, cycles and retired instructions against FTLC, Clang and GCC in every workload. The six other measurements are separate checks of input length.

## Reading the loop

| Dynamic counts in the loop only | [FTFTLC](loops.asm#L12) | [Prior FTFTLC](loops.asm#L248) | [Clang](loops.asm#L523) | [GCC](loops.asm#L548) |
|---|---:|---:|---:|---:|
| Trips | 8 | 8 | 256 | 256 |
| Instructions per trip | 156 | 197 | 11 | 11 |
| Load instructions | 256 | 512 | 768 | 768 |
| 16-byte input vectors | 1,024 | 1,024 | 1,024 | 1,024 |
| SDOT | 512 | 512 | 512 | 512 |
| Horizontal reductions | 192 ADDP | 192 ADDP | 256 ADDV | 256 ADDV |
| Store instructions | 16 | 64 | 256 | 256 |
| Total loop instructions | 1,248 | 1,576 | 2,816 | 2,816 |

Clang and GCC read one plane with a paired load and the other with two individual loads. Two dependent SDOTs accumulate into one register, then ADDV reduces its four lanes. Clang stores a single lane with ST1 and decrements a count. GCC stores the low word with STR S and checks the output pointer against the end. Both branch after every output.

FTFTLC still makes 32 results per trip. It now uses four-register LD1 and ST1 with a 64-byte pointer update. LD1 transfers contiguous vectors in order without deinterleaving them, as described in [Arm’s Coding for Neon guide](https://developer.arm.com/-/media/Arm%20Developer%20Community/PDF/Neon%20Programmers%20Guide/102159_0104_01_CodingForNeon.pdf?revision=a3235e10-ded9-4ac8-a415-badcafdd56a6#page=10).

1. [Two LD1s](loops.asm#L12) fetch four blocks from the first plane into v16 through v23. The third fetches two blocks from the second plane. Two independent accumulators alternate between low and high halves.
2. After those four SDOTs, the [next LD1](loops.asm#L21) can reuse v16 through v19. The first pairwise reduction runs between the two halves of the next pair of dot products. Three ADDPs produce one vector of four sums.
3. Four such vectors fit in v0 through v3. A [single ST1](loops.asm#L88) writes 16 results. The [second store](loops.asm#L165) advances the same cursor to the next trip. The loop compares this cursor to the aligned end and branches.

Each trip replaces 64 paired loads, eight individual vector stores and three pointer adds with 32 loads and two stores. That saves 41 instructions per trip and shrinks the loop body by 164 bytes. Eight trips explain the entire 328-instruction difference. Entry checks and the worker repeat loop account for the difference between static loop counts and measured totals.

Retired instructions fell 20.55% against prior FTFTLC. The savings against Clang rose from 43.60% to 55.19% and against GCC from 43.68% to 55.25%. Cycles fell just 0.03% against prior FTFTLC. The same bytes must still pass through the load and store units, and the same 512 dot products must execute. A four-register load counts as one retired instruction regardless of its internal work. Short exploratory tests with 64, 128 and 256 blocks per trip showed no consistent cycle advantage, so the compiler keeps the smaller 32-block body.

## Eligibility and tests

The [ARM64 loop transform](../../../src/arch/a64/byte_windows.h) applies this schedule on macOS to bounded signed or unsigned 32-byte dots with statically disjoint input and output storage. It can safely defer writes until 16 results are ready. When overlap is uncertain the existing guards and scalar fallback remain. The [emitter](../../../src/arch/a64/codegen.cpp) combines two adjacent vector pairs and an in-place 64-byte pointer add only when the base, offsets, direction and physical register order all match. Ordinary instructions remain valid if the allocator chooses different registers.

The [remainder test](../../../study/apple_pair/remainders.c) uses an odd gap between planes, sentinel words and counts from 0 through 258 with a 257-block limit. The [prefix check](../q8_lengths.py) compares the timed FTFTLC executable with an independent reference at every nonempty length through 256. The [previous study](../q8-loads/README.md) explains the unchanged quartet, pair and final word.

## Measurement

The [standard runner](../../standard.py) built five workers for each source set at `-O3`. The timed compiler came from [be49b3d](https://github.com/mitgor/ftftlc/commit/be49b3d). The control compiler came from [7744d4a](https://github.com/mitgor/ftftlc/commit/7744d4a3adf11db28f405cae227a720a1ac470ab). Its Q8 disassembly matches the preceding study. The input fixtures and kernel sources are unchanged. For earlier archives that predate the optional Raspberry Pi counters, the report checker verifies the exact [earlier runner sources](../../native10/results/ee536dd/) against their recorded hashes.

The [batch controller](../batches.py) warms each worker for three process CPU seconds. Five workers run concurrently and synchronize for each of ten samples. Each sample accumulates at least two CPU seconds from batches targeting 5 ms. macOS schedules the threads. Hardware counters qualify each batch with at least 99% of instructions on performance cores. The archive retains all attempts. Workers verify output before and after timing and check each batch’s return sum. Other jobs ran on this Mac, so compare compilers within a run.

## Integrated build

After integrating [changes to main](https://github.com/mitgor/ftftlc/commit/547f883), the [rebuild](recheck/rebuild.json) passed all 15 correctness checks. Fourteen of 15 executable hashes matched, including every Q8 worker. In the FTFTLC native worker, comparing `otool -tvV` output found exactly three changed instructions. The [gzip wrapper](../../native10/worker.c#L29) now increments a byte offset by 4,096 instead of incrementing a word index by 1,024 and shifting twice. All other assembly matched.

| Address | Timed worker | Integrated worker |
|---|---|---|
| 0x10000125c | `add x0, x22, x28, lsl #2` | `add x0, x22, x28` |
| 0x100001284 | `add x2, x25, x28, lsl #2` | `add x2, x25, x28` |
| 0x1000012a8 | `add x28, x28, #0x400` | `add x28, x28, #0x1, lsl #12` |

The [separate gzip repeat](results.md#gzip-after-integration) uses the rebuilt workers and the same five-way protocol. The standard table retains the original full run.

## Reproduce

Follow the [native prerequisites](../../README.md#standard-native-suite) on Apple Silicon. From the repository root, build the prior driver in a separate worktree.

```sh
git worktree add --detach build/q8-baseline 7744d4a
sh build/q8-baseline/build-macos.sh
sh benchmarks/run.sh --native --smoke --previous build/q8-baseline/build/ftftlc
sh benchmarks/compute/check-macos.sh
sh study/apple_pair/check.sh
python3 benchmarks/apple/batches.py
python3 benchmarks/apple/q8_control.py
python3 benchmarks/apple/q8_lengths.py
python3 benchmarks/apple/batch_report.py --q8-wide --local
otool -tvV build/standard/cpp/ftftlc
```

Local results go to `build/standard/batches/`. Run `python3 benchmarks/apple/batch_report.py --q8-wide` on any host to verify the archived samples, assembly checks and tables.
