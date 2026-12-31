# Reducing time per task on ARM64 and x64

[All ten tasks and charts](results/summary.md) · [Per-task CSV](results/native.csv) · [Apple samples](results/apple.json) · [Windows samples](results/windows.json) · [Windows instruction traces](results/trace.json)

We rebuilt [FTFTLC at 8296fde](https://github.com/mitgor/ftftlc/commit/8296fdea08c0977ee8e0e023dc547236d0ac611e) and ran it alongside this revision, upstream FTLC 0.5.9, Clang and GCC. All five compiled the [same C worker](../../benchmarks/native10/worker.c) at `-O3` on each host. The [report checker](publish.py) verifies the source and input digests against the earlier suite. Apple used Clang 21.0.0 and GCC 16.2.0 on macOS 27.2.1. Windows build 26300 used LLVM-MinGW Clang 23.1.8 and w64devkit GCC 16.2.0. The compiler changes run after scalar simplification for speed-oriented level 3 builds. They match operations and data dependencies without looking up source names or fixture values.

## ARM64 fluid simulation

The [D2Q9 channel](../../benchmarks/native10/fluid.c) advances 256 cells through eight time steps. Each cell has one stationary population and four pairs of opposing directions. Although the destinations can wrap around or bounce off a wall, the four pairs share the same arithmetic. [ScatterSLP](../../src/arch/a64/scatter_slp.h) packs those independent expressions across branches that compute **addresses**. This vectorizes four directions within one cell. Each lane retains the source expression's order of floating-point operations.

The pass looks for an induction variable with a constant bound, adjacent input floats and alternating source and destination planes. It carries a common row term symbolically and bounds the remaining byte offsets, including wraparound choices. A four-byte source range must be disjoint from every intervening store before we reuse its value. Unknown bounds, extra memory effects or conditional stores prevent the transformation. Mixed vector constants move outside the inner loop. The density reduction, divisions and ordered scatter stores stay scalar.

These are consecutive instructions in the measured worker. The two unaligned vector loads cover fields 1–4 and 5–8. The next two instructions compute four half-sums.

```asm
ldur    q4, [x1, #0x4]
ldur    q3, [x1, #0x14]
fadd.4s v2, v4, v3
fmul.4s v2, v2, v21[0]
```

On the M4 Max, instructions fell from 415,630 to 310,211 per simulation. Median cycles per instruction also fell from 0.163 to 0.147. Together these brought cycles from 67,909 to 45,564 and CPU time from 22.52 to 15.08 µs. Clang took 18.92 µs and GCC took 18.54 µs. The cycle rate was similar for the two FTFTLC builds at about 3.02 cycles per CPU nanosecond.

## Varints on both targets

The [decoder pass](../../src/arch/base128.h) recognizes the four loop-carried values in an unsigned base-128 decoder. It checks the byte load, continuation test, shift increment, value accumulation, output index, resets and loop exits. Given at least five remaining bytes it emits a chain with constant shifts of 0, 7, 14, 21 and 28 bits. Each terminator immediately commits the result. No load crosses that store, even with overlapping buffers. A short tail or five continuation bits goes back to the original recurrence without committing a partial value. The original C contract still applies to malformed encodings.

Apple emits `ldrb`, `ubfiz`, `orr` and `tbnz`. Windows x64 emits `movzbl`, `andl`, immediate `shll`, `orl` and `testb`/`jne`. This removes the variable shift dependency and many loop tests, with more branch sites and a larger decoder.

On Apple the standard 3,072-value stream used 54,557 instructions, down from 80,928. CPI rose from 0.176 to 0.218, so a 32.6% instruction reduction yielded a 16.7% cycle reduction. Clang used 103,822 instructions at 0.133 CPI. Its 13,849 cycles were still above FTFTLC's 11,877. These counters show the net effect of the dependency and control-flow changes. They cannot isolate branch misses or stall causes.

On Windows, instructions fell from 92,221 to 73,137 per stream. CPU time fell by 3.6%, from 2.209 to 2.129 µs. Clang took 3.328 µs and GCC took 5.190 µs. The cost of the new branches depends on the sequence of lengths. In separate checks the CPU time reduction relative to the prior compiler was 5.6% on shuffled Apple input and 17.3% on grouped input. On Windows the corresponding gains were 3.7% and 12.4%. Compare the two builds within each row because host load also changed between rows.

## Windows x64 heapsort

The old worker compared two children, selected the larger child's index, then issued another load using the chosen index. This placed the address calculation and load on the path to the next comparison.

```asm
movl    (%rdx,%rbx,4), %ebx
cmpl    (%rdx,%r11,4), %ebx
cmoval  %eax, %ecx
movl    %ecx, %eax
movl    (%rdx,%rax,4), %eax
cmpl    %r10d, %eax
```

[SelectedLoad](../../src/arch/x64/selected_load.h) tracks both the winning index and the value. It requires the same array and subscripts and checks for intervening memory effects. The single-child path still reads just that child. On the two-child path, both candidate values are already in registers. With one comparison the compiler can select the winning index and value independently. This removes the load that used to wait for the index, while keeping the choice of child branchless.

```asm
movl    (%rdx,%r11,4), %r11d
movl    %eax, %ebx
movl    (%rdx,%rbx,4), %ebx
cmpl    %ebx, %r11d
cmovbl  %eax, %ecx
cmovbl  %ebx, %r11d
cmpl    %r10d, %r11d
```

On the standard 1,024-element heap, Ryzen CPU time fell by 27.9%, from 15.631 to 11.264 µs. Windows process cycle units fell from 67,085 to 48,451. Estimated instructions barely changed (192,702 to 192,714). The shorter dependency chain explains why counting instructions alone would miss this improvement. Clang was slightly faster at 11.063 µs and GCC led at 4.807 µs.

### Why keep the two conditional moves?

An [earlier experiment](results/rejected-branch.json) branched on the comparison and moved the winning pair in each arm. On the repeated 1,024-element fixture it took 5.742 µs against the older compiler's 15.691 µs. But on a separate random 4,096-element array it took 129.407 µs against 73.417 µs. This is consistent with sensitivity to branch prediction, though no branch misses were measured. We rejected that variant. Its two paired measurements are archived separately and excluded from the final tables. With conditional moves, the final compiler took 58.058 µs on that larger input against 73.224 µs for the prior compiler in the same run, a 20.7% reduction. Clang led there at 53.970 µs. On a fresh array of 1,024 elements FTFTLC reduced time by 28.1%.

## Measurement and correctness

* [The original timing protocol](../../benchmarks/native10/README.md#how-to-read-the-measurements) runs five single-threaded workers concurrently on each host. Each has three seconds of process CPU warm-up and ten intervals of at least two CPU seconds. The tables use the median per-call cost. Workers repeatedly process resident inputs. Batch dispatch is included. Startup and file loading are excluded.
* CPU time counts user and kernel execution. Elapsed time includes periods off CPU. On the busy Mac the FTFTLC fluid worker had 26.7% of one core over the measurement. Median elapsed time per call was 52.46 µs. Of its instructions, 92.4% ran on performance cores, compared with 90.5% for the prior build. Contention, placement and frequency can affect even CPU time. The CSV includes median absolute deviation, scheduling share and Apple performance-core share. Small changes on unrelated workloads are weak evidence of a compiler effect.
* [Apple counters](../../benchmarks/suite/counters.c) provide process instructions and cycles. Windows uses [GetProcessTimes](https://learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/nf-processthreadsapi-getprocesstimes) and [QueryProcessCycleTime](https://learn.microsoft.com/en-us/windows/win32/api/realtimeapiset/nf-realtimeapiset-queryprocesscycletime). Windows cycle units can follow a fixed-rate clock and cannot establish hardware CPI or frequency. Windows instructions come from [separate DynamoRIO runs](trace_windows.py) on the same hashed executables. The median of three differences between 288 and 32 calls, divided by 256, estimates dynamic instructions per call. The zero instruction fields in Windows timing samples indicate missing hardware counts.
* The unchanged controller checks return values throughout, compares output before and after timing, verifies compressed streams and checks the floating-point grid against an independent reference with absolute tolerance 1e-6 and a mass check. [Extra regression tests](regress.c) exercise 1,566 heaps, 975 prefixes of encoded data, an incomplete five-byte group, 32 in-place streams and 18 different flow grids at 0–17 steps. All 41,472 flow results matched the prior compiler and scalar Clang byte for byte on both hosts.
* [Input checks](sensitivity.py) run separately using the same timed executables. We shuffle the same varint values and group them by encoded length. The Windows checks also sort two fresh deterministic arrays. These diagnostic inputs do not enter the ten-task results.

## Reproduce

Use the [original host setup and toolchain versions](../../benchmarks/native10/reproduce.md) with the prior revision below. Run commands from the checkout root with Python 3.12 and assertions enabled. Both compiler revisions report the same version string. Keep the prior driver in a separate location.

### Apple Silicon

```sh
mkdir -p build/cycles
git worktree add --detach build/cycles/prior 8296fdea08c0977ee8e0e023dc547236d0ac611e
(cd build/cycles/prior && sh build.sh)
cp build/cycles/prior/build/ftftlc build/cycles/before
sh build.sh
python3 study/prepare.py
python3 benchmarks/native10/fixtures.py
python3 study/cycles/check.py
python3 study/cycles/measure.py --names fluid varints heapsort decimal histogram fir gzip composite structural lookup
python3 study/cycles/sensitivity.py
```

### Windows x64

Copy the generated codec and fixture directory from Apple as in the original setup. Keep LF line endings. Build 8296fde in its own checkout with the same bootstrap script and copy its compiler to `build/cycles/before.exe`.

```powershell
./benchmarks/native10/build.ps1
python study/cycles/check.py
python study/cycles/measure.py
./benchmarks/native10/count.ps1
python study/cycles/trace_windows.py
python study/cycles/sensitivity.py
```

Copy `apple.json`, `windows.json`, both `*-extra.json` files and `trace.json` from the hosts' respective `build/cycles` directories into `study/cycles/results` in a scratch checkout. Use `python3 study/cycles/publish.py --write` to regenerate the charts, tables and CSV. Omit `--write` to validate the published results offline.
