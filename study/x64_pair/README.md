# Mirrored FIR and packed varints on x64

[Windows results](windows.md) · [Windows CSV](windows.csv) · [Linux results](linux.md) · [Linux CSV](linux.csv) · [Assembly](loops.asm)

The comparison uses a Ryzen 9 9950X3D running Windows 11 and Ubuntu 24.04 under WSL 2. Linux workers are x86-64 ELF executables running inside the WSL virtual machine. The separate Linux machine lacked the AVX2 and BMI2 required by the bootstrap. Compiler versions, CPU scheduling and counting methods differ between systems. Compare compilers within each system.

## Results

Locked FTFTLC recorded lower median process CPU time than all three comparison compilers on **15 of 15** workloads in each repeat. Across the 15 workloads, its geometric mean speedup over native Clang was **2.34× on Windows** and **2.47× on Linux**. The narrowest margins were 1.7% against Clang on Windows histogram and 9.2% against GCC on Linux fluid dynamics. Windows decimal reversed order between runs.

| Change from previous locked FTFTLC | Windows FIR | Windows varints | Linux FIR | Linux varints |
|---|---:|---:|---:|---:|
| CPU time, side by side | −11.66% | −11.78% | −36.23% | −58.41% |
| Instructions per call | −12.67% | −21.48% | −46.17% | −71.24% |

Windows instruction changes use the [previous trace](../fir/trace.json) and [current trace](trace.json). Linux uses the counters from the controls. Both platforms had **13 of 15** instruction wins. Clang used fewer instructions on FIR and GCC used fewer on fluid dynamics.

The Linux controls for standard FIR and varints ran under variable load, with relative median absolute deviations up to 42.2%. Treat their timing changes as approximate. In the shuffled and grouped cases the previous and current Linux compilers both had dispersion below 0.3%. The new compiler cut CPU time by 63.3% and 63.1% respectively. The exact input mix matters.

## What changed in the compiler

The [Apple Silicon study](../apple_fir/README.md) showed two opportunities. Equal coefficients at opposite ends of a filter allow one multiply to serve two samples. In a base-128 decoder, packing the payload bits together can shorten the dependency chain.

* [FIR selection](../../src/arch/x64/fir.h) checks output length, index wrap and overlap before comparing coefficient pairs. For 8 or 16 unsigned taps it XORs the two ends of each pair and ORs the differences. A zero result selects the mirrored loop. Unsigned addition and multiplication distribute modulo 2³², including when a pair overflows. Unequal weights retain the general vector loop. Aliasing and short inputs retain the original scalar path.
* The [x64 emitter](../../src/arch/x64/codegen.cpp) generates two 16-lane vectors per iteration. Each half uses four independent accumulators. A mirrored 16-tap block has 16 `vpmulld` and eight coefficient broadcasts per 32 outputs, down from 32 and 16. The trade is 16 explicit vector loads and 16 memory-source `vpaddd` instructions. Both AVX-512 loops finish at the last complete in-bounds window, repeating up to 31 identical stores. The disjointness checks make this safe. The regular AVX2 path still uses scalar cleanup.
* The [base-128 lowering](../../src/arch/base128.h) keeps the short tail and the scalar fallback for long continuations. With at least five bytes left, eligible locked builds read one unaligned dword, test the four continuation bits in order and execute one `pext` for lengths two through five. Only the five-byte path reads byte five and shifts it by 28. Each new value reloads the input after the prior store, including when buffers overlap. This version requires a locked profile with AVX-VNNI and BMI2 to avoid using slow `pext` on older BMI2 targets. Plain `-O3` retains byte loads.
* Linux x64 now uses the guarded byte, image, dot product and word-loop passes previously available on Windows. The driver reserves the high ZMM registers for these paths. Default executables check CPU features and OS vector state at startup. The feature word uses a RIP-relative store in Linux PIE executables. Locking resolves the feature tests at compile time. Bounds and alias checks still run.

The [disassembly](loops.asm) pairs each excerpt with a worker SHA-256. In both new workers the mirrored loop back edge spans 87 instructions and 633 bytes. The general loop and symmetry test add code outside that path. The Windows varint fast region shrank from 64 instructions to 54. On Linux the older code used a short scalar loop with a variable shift for every byte. Static instruction counts describe the code layout. The tables count instructions executed for the whole call.

## Measurement

All workers use `-O3`. FTFTLC appears twice in the tables to expose the effect of `-lockcputype`. Charts use the locked build. The three peers use `-march=native`.

| System | FTLC | Clang | GCC | Counter source |
|---|---|---|---|---|
| Windows 11 | 0.6.2 | 23.1.8 | 16.2.0 | DynamoRIO basic blocks |
| Ubuntu 24.04 on WSL 2 | 0.6.2 | 18.1.3 | 13.2.0 | Linux perf user instructions and cycles |

The [driver](../cpu/run_native.py) invokes the unchanged [standard suite](../../benchmarks/standard.py). The source, codec, input and reference hashes match the [previous Windows study](../windows/fir/windows.json). Only the Linux measurement adapter adds a manifest entry. Each workload launches five single-threaded workers with rotating launch order. Each worker warms up for three process CPU seconds and accumulates ten samples of at least two CPU seconds each. The runner checks outputs before and after timing and checks every batch checksum. The fluid case permits a maximum absolute error of 10⁻⁶ and checks mass. Gzip output must decompress correctly.

The tables report medians per call. The CSV includes wall time, cycle units and CPU time dispersion. Process time excludes most time descheduled, but contention, core placement and clock frequency can still affect it. No clock or affinity was fixed. The two full timing runs used the operating systems in sequence. The [utilization log](load.txt) samples total host utilization every two seconds from partway through the first Windows pass. It includes the workers. It cannot attribute activity to individual processes. During the Linux first pass (14:24:39 to 14:30:38) median host utilization was 85.3%. During the repeat (14:32:38 to 14:38:24) it was 21.7%.

**Windows.** The first full run had substantial background load. Locked decimal had 21.6% median absolute deviation relative to the median. We chose to [repeat the entire timing pass](repeat.py) before seeing any repeat results. The main table and chart use this complete second pass. [First-pass samples](windows-first.json) and medians are retained separately. The repeat verifies the same files, executables and fixtures. `GetProcessTimes` measures CPU time. `QueryProcessCycleTime` supplies OS units that may follow a fixed-rate clock. The [instruction pass](../cpu/count_windows.py) uses the same executables with DynamoRIO trace formation disabled. Each estimate is the median of three differences in whole-process instructions for 288 and 32 invocations divided by 256. [Raw totals](trace.json) include both ends of each pair.

**Linux.** The [counter adapter](../cpu/linux_perf.py) reads the worker process CPU clock and groups hardware events for user instructions and cycles on its single thread. It rejects incomplete or multiplexed groups. WSL virtualizes these counters. A separate compression job occupied much of the CPU during the first Linux pass. As on Windows, the main table and chart use a complete repeat on identical binaries. [First-pass samples](linux-first.json) remain available. The [calibration loop](../cpu/perf_check.c) adds 100 million iterations of two instructions each. The [three observed differences](calibration.txt) were within 0.003% of 200 million. This checks instruction counting on this host. It does not calibrate cycles or eliminate VM scheduling effects.

**Controls.** [Separate runs](control.py) compare the previous and current locked builds side by side. Windows reuses the compiler from the preceding Windows study, whose locked worker hash matches the archived result. Linux uses the merged PR #38 baseline. Only these two workers run for FIR, an asymmetric FIR variant and standard varints. Flipping one bit in the middle coefficient pair tests the general vector path with an independently computed reference. The two [reordered varint inputs](../../benchmarks/native10/order.py) keep the same values and add Clang and GCC. These diagnostics use separate files and do not enter the 15-workload averages.

## Reproduce

Build the [compiler](../../docs/ftftlc.md#building-on-each-host) and prepare the [fixtures and Windows tools](../cpu/README.md#reproduce-the-comparison). Preserve a locked-capable compiler built from [PR #38](https://github.com/mitgor/ftftlc/commit/728cfe50851affd919aa09995439e0d4af1a6350) as `before.exe` on Windows or `build/before` on Linux. Use Python 3.10 or later. Run at the repository root.

~~~powershell
python study/cpu/check.py
python study/windows/check_bytes.py
python study/cpu/run_native.py --smoke
python study/cpu/run_native.py
python study/cpu/count_windows.py
python study/x64_pair/repeat.py
python study/x64_pair/control.py
~~~

Linux needs GNU objdump and access to hardware events for the child processes. Set `CLANG` and `GCC` if their command names differ. This run used `clang-18` and `x86_64-linux-gnu-gcc-13` with a private sysroot. The exact link flags are recorded in [linux.json](linux.json). Leave `FTFTLC_SYSROOT` unset for a system installation.

~~~sh
sh build-linux.sh
python3 study/prepare.py
python3 study/cpu/check.py
sh study/x64_pair/check-linux.sh
cc -O2 -shared -fPIC study/cpu/perf_check.c -o build/loop.so
python3 study/cpu/linux_perf.py
python3 study/cpu/run_native.py --smoke
python3 study/cpu/run_native.py
python3 study/x64_pair/repeat.py
python3 study/x64_pair/control.py
~~~

Fresh runs write to `build/cpu`. Archive `run.json` and `repeat.json` as `windows-first.json` and `windows.json` or `linux-first.json` and `linux.json` respectively. Each platform has a separate `control.json`. Use `python3 study/x64_pair/report.py` to validate the archive and `--write` to regenerate the charts, CSV and tables.
