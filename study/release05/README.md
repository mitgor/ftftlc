# FTFTLC 0.5.0 on three physical hosts

[Results](results.md) · [CPU time](cpu_us.svg) · [Instructions](instructions.svg) · [CSV](native.csv) · [Compiler source](https://github.com/mitgor/ftftlc/tree/8ee9273b63205b6d75807e621ae919ac49304af1)

On January 2, 2027 we ran the [15 standard workloads](../../benchmarks/README.md#standard-native-suite) after merging [PR #30](https://github.com/mitgor/ftftlc/pull/30) and [FTLC 0.6.2](../../docs/ftftlc.md#upstream-integration). The FTFTLC driver reports `0.6.2-ftftlc.1`. The upstream control is the unmodified FTLC 0.6.2 release binary for each host. The manifests include the compiler versions, flags and SHA-256 hashes for compilers, workers, sources and fixtures.

| Machine | OS | Clang | GCC | Flags for all four compilers | Samples |
|---|---|---|---|---|---|
| Apple M4 Max | macOS 27.2.1 | Apple 21.0.0 | 16.2.0 | `-O3` | [Apple](raw/apple.json) |
| Ryzen 9 9950X3D | Windows 11 x64 | LLVM MinGW 23.1.8 | 16.2.0 | `-O3` | [Windows](raw/windows.json) |
| Raspberry Pi 5 Model B | 64-bit Linux 6.12 | Debian 19.1.7 | 12.2.0 | `-O3 -mcpu=cortex-a76` | [Pi](raw/pi.json) |

## Which builds were timed

The first run used [the merged tree](https://github.com/mitgor/ftftlc/commit/8437574c37eb444aa4fb615080b785663e438a5e) on all three hosts. It exposed a Windows heapsort regression. We kept the [first Windows timings](raw/windows-merged.json) and [instruction traces](raw/trace-merged.json), applied the [x64 fix](https://github.com/mitgor/ftftlc/commit/8ee9273b63205b6d75807e621ae919ac49304af1), then ran all 15 tasks and traces again with all four Windows compilers. The tables use the second Windows run throughout. The [Apple](raw/apple-release.json) and [Pi](raw/pi-release.json) release checks reproduced the same compiler and worker hashes as their timed runs. The report excludes smoke samples from all statistics. The benchmark directory has Git tree ID `26985dff10e831e7be479c8afe9be6542c40f0ae` on both revisions.

### Windows heapsort

On the merged build FTFTLC took 11.469 µs per call. GCC took 4.790 µs. Upstream's tree pass inserted two prefetch hints before FTFTLC checked whether it could specialize the descent. The [safety check](../../src/arch/selected_load.h) rejected the header because prefetch shares an IR opcode with other memory operations. The hot loop used two conditional moves even for a small heap. The selected index lies on the dependency chain for the next pair of loads.

The release accepts only single-operand prefetch hints in this check. It keeps both hints in the large-tree loop. At 2,304 nodes or fewer it uses a branch and omits the prefetch address calculations. The [assembly excerpts](descent.asm) show both paths. The [test suite](../windows/verify.c) checks 126 input combinations including sizes immediately around the cutoff.

The new run measured **4.846 µs** for FTFTLC and **4.873 µs** for GCC. The 0.55% gap is too small to establish a consistent lead. The two FTFTLC timings come from separate sessions. They do not isolate the effect of individual instructions.

### Apple core placement

The Apple runner retained 244,587 of 324,840 measured batches (75.3%). FTFTLC had the lowest median process CPU time on all 15 tasks both with the performance-core filter and with all batches included. The initial unfiltered timing attempt was stopped under heavy load. Both Apple summaries here use the same complete batch run.

### Pi 5 throughput

Block SAD shows why instruction count alone can mislead. GCC used about 2,004 instructions per task and FTFTLC used 2,078. FTFTLC finished in 556 user cycles versus GCC’s 691, retiring about 3.74 instructions per cycle versus 2.90. Its median CPU time was 0.233 µs versus 0.290 µs. The board clock stayed near 2.4 GHz across 101 readings. Temperatures ranged from 56.0 to 68.6 °C and all throttle flags were clear.

## What a number means

Each worker runs one task repeatedly on resident input. The [runner](../../benchmarks/native10/run.py) checks the output before and after timing and verifies each batch checksum. It validates gzip members by decompression and checks the fluid simulation against a double-precision reference with a tolerance of 10⁻⁶ and a mass check. Fixture generation, compilation, startup and validation are outside the timed samples.

The four single-threaded workers run concurrently on each host. After three seconds of process CPU warm-up, each collects ten intervals of at least two CPU seconds. For each metric we divide the interval by the number of calls, then take the median of those ten values. A call processes one complete fixture. A speedup is the rival median divided by FTFTLC's median. Geometric means give all 15 tasks equal weight.

The hosts also ran other processes during testing. CPU time excludes time waiting for a core. Frequency, core placement and contention for cache or memory can still affect it. The CSV includes median wall time per call, the ratio of CPU time to elapsed time (`scheduled_pct`) and median absolute deviation as a percentage of the CPU median (`cpu_mad_pct`). Small leads can change on a repeat run. The tasks use fixed inputs, so these numbers do not predict the performance of an entire application.

* **Apple Silicon** uses [process counters](../../benchmarks/suite/counters.c) and the existing [Apple runner](../../benchmarks/apple/batches.py). Under substantial concurrent load, each sample accumulates two CPU seconds from batches with at least 99% of instructions on performance cores. This rule uses core placement alone. [Raw compressed batches](raw/) include all intervals. The CSV reports the retained fraction (`apple_kept_pct`) and the median including migrations (`apple_all_us`). Wall time and scheduling share for this host cover retained batches only.
* **Windows** measures process time with `GetProcessTimes`. `QueryProcessCycleTime` supplies OS cycle units, which may follow a fixed-rate clock. [DynamoRIO](../../benchmarks/native10/trace.py) counts dynamic instructions separately on the same binaries. The estimate is the median of three differences between runs of 288 and 32 calls, each divided by 256. [Trace totals](raw/trace.json) include both counts for every pair. FTFTLC can select AVX-512 at runtime. Clang and GCC use their default x64 targets. This comparison does not use `-march=native`.
* **Raspberry Pi 5** runs at nice +19 alongside existing services. [Linux perf](../../benchmarks/rpi5_perf.py) groups user instructions and cycles and rejects multiplexed counters. The [board log](raw/pi-thermal.log) records Unix time, one-, five- and fifteen-minute load averages, throttle flags, temperature and CPU clock about every five seconds.

## Reproduce

Run from the checkout root with Python 3.10 or later and assertions enabled. Use the [build guide](../../docs/ftftlc.md) and [fixture preparation](../../study/prepare.py). The runner disables the FTLC build cache. Each full run replaces its local output under `build/standard`.

### macOS

```sh
sh build-macos.sh
python3 study/prepare.py
python3 benchmarks/standard.py --smoke
python3 benchmarks/apple/batches.py
```

The smoke pass builds all twelve workers. The batch runner verifies their hashes and writes `build/standard/batches/run.json` plus one compressed file per task.

### Windows

Use the [Windows tool layout](../windows/README.md#reproduce). Place the upstream 0.6.2 Windows binary at `./ftlc.exe`. Copy the Mac's `build/codec.c` and `build/native10/fixtures` into the corresponding locations on Windows.

```powershell
./build-windows.ps1 -Bootstrap ./ftlc.exe
./benchmarks/native10/count.ps1
python benchmarks/standard.py --smoke
python benchmarks/standard.py
python study/windows/trace_compute.py
```

The trace script iterates over all workers in `build/standard/run.json`. Its output is `build/standard/compute-trace.json`.

### Raspberry Pi 5

Use 64-bit Linux with permission to count user events in child processes. Put both C and C++ toolchains on the path. Generate fixtures locally or copy the same pinned inputs used on the Mac.

```sh
sh build-linux.sh
python3 study/prepare.py
nice -n 19 python3 benchmarks/standard.py --rpi5 --perf --smoke
nice -n 19 python3 benchmarks/standard.py --rpi5 --perf
```

## Audit the published run

Run `python3 study/release05/report.py` from the root to check the manifests, input hashes, sample lengths, performance-core filtering, trace pairs, CSV, charts and README scorecard. Add `--write` to regenerate the derived files. No compiler or target hardware is needed for this step.
