# Fluid dynamics and 7-Zip on x64

[Windows 11](windows.md) · [Ubuntu 24.04 on WSL 2](linux.md) · [Assembly excerpts](loops.asm) · [Earlier x64 study](../x64_pair/README.md)

## Results

Locked FTFTLC recorded lower median process CPU time than FTLC 0.6.2, native Clang and GCC on **15 of 15 workloads** on both systems. The geometric mean speedup over Clang was **2.36× on Windows** and **2.49× on Linux**. The closest Windows comparison was histogram, where locked FTFTLC took 1.7% less CPU time than Clang. Clang used fewer instructions on FIR, the only instruction-count loss on either system.

| Change in median CPU time from PR #40 | Windows 11 | Linux on WSL 2 |
|---|---:|---:|
| Fluid dynamics | −12.97% | −13.31% |
| 7-Zip LZMA encode | −1.45% | −0.69% |
| 7-Zip LZMA decode | −32.42% | −32.99% |

These are separate head-to-head measurements. Fluid used **34.5% fewer instructions**. Linux decoding retired **30.6% more instructions** while taking **33.0% fewer cycles**. Encoding changed much less. Its Linux timing difference is smaller than the new build’s relative median absolute deviation of 1.2%.

## Code generation

The [Apple Silicon work](../apple_fluid/README.md) suggested two ways to move decisions off the critical path. The x64 version uses the same IR proofs and a different vector schedule. It requires no benchmark names, source annotations or new flags.

**Fluid dynamics.** The [scatter pass](../../src/arch/scatter_slp.h) checks that the two planes do not overlap and that the stores are unconditional. It creates a separate path for rows where all invariant boundary tests are false. That path shares the column part of the address calculation across neighboring stores. The boundary path still wraps at the edges. This duplicates some machine code to reduce the work done on each interior cell.

The compiler keeps the scalar reduction and two `vdivss` instructions in source order. It broadcasts each quotient, multiplies by a four-lane coefficient vector and uses `vpxor` for explicit sign changes. Zero coefficients still participate in the multiplication. The older code built vectors with repeated shuffles and blends. It also joined two halves for one `vsubps` and immediately split them again. Keeping the two XMM results separate removes a duplicate 32-byte load, `vinserti128` and `vextracti128`. The [disassembly](loops.asm) includes both versions of the cell arithmetic.

**LZMA decoding.** The [conditional store pass](../../src/ir/ifconvert.cpp) recognizes short arithmetic paths that update the same integer weight after comparing an unsigned product. In the unrolled decoder, the old `jb` leads to one of two stores. The new loop computes both alternatives, uses one comparison and four `cmovb` instructions, then stores the selected 16-bit weight once. It executes more arithmetic but avoids an input-dependent branch. This is a plausible explanation for the timing change. We did not measure branch misses. The pass excludes speculative loads, calls, volatile accesses and unrelated stores. It keeps a guard for loop-carried table lookups.

**LZMA encoding.** The [inliner](../../src/ir/inline.cpp) can expose a caller’s local variables to scalar promotion when a nonrecursive helper contains a small loop. It retains the caller size budget, site limit and cold-call checks. We tried the Apple tree traversal transform separately. On x64 the trial added work in the encoder, so the tree transform remains ARM64-only.

## Measurement

Both systems used the same Ryzen 9 9950X3D. Linux ran inside WSL 2. Compare compilers within an operating system. The Linux numbers include VM scheduling effects. Both FTFTLC builds used the same compiler binary. The default uses `-O3` and the locked build adds `-lockcputype`. FTLC 0.6.2, Clang and GCC use `-O3 -march=native`. Windows used Clang 23.1.8 and GCC 16.2.0. Linux used Clang 18.1.3 and GCC 13.2.0.

The [native driver](../cpu/run_native.py) starts five single-threaded workers together for each of the 15 workloads, rotating launch order. Each warms up for three seconds of process CPU time and records ten samples of at least two CPU seconds each. The runner checks outputs before and after timing and checks batch totals. The [standard suite](../../benchmarks/standard.py), worker sources, codec, inputs and references match the previous x64 study. The articles report per-call medians and median absolute deviation relative to the median. The CSVs include wall time and cycle units.

Process CPU time excludes time waiting to be scheduled. It still depends on core placement, frequency, shared caches and contention. We did not lock frequency or affinity. The Windows and Linux timing passes ran in sequence.

During the [first Windows pass](windows-first.json) from 15:44:56 to 15:51:28, another workload was running. The [host log](load.csv) recorded 15 of 37 readings above 70%. We repeated all 15 workloads on the same binaries from 16:02:06 to 16:07:52. None of the 34 readings exceeded 70%. The median of the 15 locked relative timing deviations fell from 2.52% to 0.52%. The chart uses the full repeat. Linux ran from about 15:52:18 to 15:58:09 and had a median deviation of 0.34%. Host readings sample Windows `Win32_Processor.LoadPercentage` about every ten seconds. They flag broad changes in activity and cannot quantify contention on a particular core or within WSL.

* Windows uses [DynamoRIO](../cpu/count_windows.py) basic blocks on the same binaries in separate untimed runs. The estimate is the median of three differences between 288 and 32 calls, divided by 256. The driver verifies the output on every trace. Fluid control counts use the same hashes as the corresponding suite workers. Windows cycle units come from `QueryProcessCycleTime` and need not equal core cycles.
* Linux collects grouped user-mode cycles and retired instructions during each [timed interval](../cpu/linux_perf.py). Three [calibration differences](calibration.txt) for 200 million extra instructions were within 3,875 instructions. This checks instruction counting only.

**Windows SDK instrumentation limitation.** We excluded both SDK instruction comparisons on Windows. The [DynamoRIO probes](count_sdk.py) found the same [output differences](sdk-trace.json) with and without the instruction counter. FTLC and FTFTLC wrote 451,147 bytes on a first encode under instrumentation, versus the verified native 451,050. Instrumented Clang and GCC exited with status 3 on encode and 4 on decode. All native timed builds passed, and all 15 standard Windows workers passed their count checks.

## Separate controls

The previous compiler was built from [merged PR #40](https://github.com/mitgor/ftftlc/commit/a0a9cded322726e1502f85009e716813b65d7ef5). Its locked native workers match the previously published x64 binaries byte for byte. The two locked workers ran fluid side by side. Comparing this pair isolates the compiler change better than comparing timings recorded on different days.

The [7-Zip 26.06 SDK](https://github.com/ip7z/7zip/tree/26.06/C) tests use the unchanged [Apple study worker](../apple_fluid/worker.c), upstream `LzmaEnc.c`, `LzmaDec.c`, `LzFind.c` and `CpuArch.c` with `-DZ7_ST`. Six single-threaded workers run concurrently, including the previous compiler. The test uses level 5, a 1 MiB dictionary and 1,114,112 bytes from the upstream benchmark generator. Each build must reproduce the same 451,050-byte stream and decode it exactly. Python’s LZMA library checks the reference stream independently. These measurements cover the LZMA codec and exclude the CLI, archive file I/O and multithreaded compression. They do not enter the 15-workload averages.

The [differential checks](check.py) compare 72 fluid states and 262,144 range decisions with Clang at `-O0 -ffp-contract=off`, including zero steps, wraparound and equality. They run with `-Os`, plain and locked `-O3`, and `-O3 -mno-avx512f`. The Linux SDK binaries also passed the [periodic, dictionary-window and random input checks](../apple_fluid/roundtrip.py).

## Reproduce

Follow the [build](../../docs/ftftlc.md#building-on-each-host) and [fixture setup](../cpu/README.md#reproduce-the-comparison). Preserve the earlier compiler as `before.exe` on Windows or `build/before` on Linux. Run at the repository root with Python 3.10 or later. Set `CXX` for the upstream fixture generator or copy the hash-checked `build/7z/plain.bin` from the Apple study. The driver downloads the pinned archive if needed. On Windows, use the LLVM-MinGW compiler and DynamoRIO paths from the fixture setup.

~~~powershell
python study/cpu/check.py
python study/windows/check_bytes.py
python study/x64_fluid/check.py
python study/cpu/run_native.py --smoke
python study/cpu/run_native.py
python study/cpu/count_windows.py
python study/x64_fluid/measure.py
python study/x64_fluid/count_sdk.py
~~~

Linux needs access to per-process hardware events. Set `CLANG` and `GCC` to the desired compilers. Our Linux build used a private sysroot recorded in [linux.json](linux.json). Leave `FTFTLC_SYSROOT` unset for a system installation.

~~~sh
python3 study/cpu/linux_perf.py
python3 study/cpu/check.py
sh study/x64_pair/check-linux.sh
python3 study/x64_fluid/check.py
python3 study/cpu/run_native.py --smoke
python3 study/cpu/run_native.py
python3 study/x64_fluid/measure.py
python3 study/apple_fluid/roundtrip.py
~~~

Use [repeat.py](../x64_pair/repeat.py) to repeat the suite without rebuilding. The suite writes to `build/cpu` and the extra controls to `build/7z`. The published data files use an OS prefix, except for the Windows counts in `trace.json` and `sdk-trace.json`. Run `python3 study/x64_fluid/report.py` to verify the archived results, or add `--write` to regenerate the tables, CSVs and charts.
