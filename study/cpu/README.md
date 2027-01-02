# CPU profiles for FTFTLC

[Native measurements](results.md) · [CPU chart](comparison.svg) · [Calibration](calibration.md) · [CSV](native.csv)

The [newest Apple Silicon comparison](../apple_fluid/README.md) includes the 15 native workloads and separate 7-Zip measurements. The [newest x64 comparison](../x64_fluid/README.md) covers the same workloads on Windows and Linux under WSL 2. The [Apple Silicon](../apple_fir/README.md) and [Windows](../windows/fir/README.md) follow-ups rerun all 15 workloads with new FIR and varint code generation using the same native flags. The results here preserve the original CPU profile comparison.

## Findings

* On the M4 Max, the larger lookup group cut CPU time from 1.8425 to 1.7818 µs on the standard input. The native worker grew by 82,560 bytes. A separate [calibration](calibration.md) favored 256 sites over 512 on other input lengths. The C and C++ compute workers had identical machine code in both modes, so their small timing differences give no evidence of a compiler improvement.
* On Windows, the three default workers each contained four `cpuid` instructions and an `xgetbv` for feature detection. The locked workers contained none. The C and C++ executables shrank by 1,024 and 1,536 bytes respectively. Initialization runs once, before the timed loop, so removing startup detection alone cannot reduce steady-state CPU time.
* Native Clang beat locked FTFTLC on Windows FIR and varints. It took 1.210 µs versus 1.307 µs for FIR and 1.853 µs versus 2.117 µs for varints. Both hosts saw less than 0.2% change in geometric mean CPU time between FTFTLC modes. Keep tuning opt-in and measure with real inputs.

## Pick a build mode

Use plain `-O3` for the established defaults. For a known deployment target, the source build adds two ways to specialize.

```sh
build/ftftlc -O3 -mtune=native program.c -o tuned
build/ftftlc -O3 -lockcputype program.c -o local
```

* `-mtune=native` selects cache policies while retaining the existing ISA and runtime feature checks.
* `-lockcputype` also permits instructions supported by the selected target. The x64 driver uses its ISA detection and OS vector-state checks. The x64 backend resolves its private AVX feature word at compile time. On macOS, the driver already targets Apple Silicon, so locking and native tuning use the same ISA.
* `-lockcputype=znver5` and `-lockcputype=apple-m4` select explicit target presets on the corresponding architectures. The presets describe representative caches. Use an exported profile to capture a specific machine.
* `-mcpu-profile=local.json` tunes for the supplied profile. Add `-lockcputype` to authorize its instruction set. Use one profile source. A lock and a separate `-march` or `-mcpu` selection conflict.

**A locked binary can fault on hardware that lacks the selected instructions.** Use it only when every deployment CPU and OS supports the selected ISA. The flag does not pin threads, reserve cache, check a CPU serial number or prevent execution on other compatible CPUs. Normal Windows scheduling can move a process between chiplets. Data-dependent size checks, alias tests and scalar tails still apply.

## Save and replay

```powershell
./build/ftftlc.exe --detect-cpu --export-profile=local.json
./build/ftftlc.exe -O3 -lockcputype -mcpu-profile=local.json program.c -o local.exe
```

Detection and export are standalone commands. The [driver](../../src/driver/cpu_profile.h) reads Windows cache records across chiplets, Linux x64 CPU 0 cache entries from sysfs, or macOS performance and efficiency level properties. Native profiles currently support these three hosts. Use the same architecture and a compatible driver when replaying. The firmware and OS can limit the information available to the process.

Version 1 uses a flat JSON object of unsigned integers. `arch` is 64 for x64 and 1 for Apple ARM64. `isa` is the compiler's internal x64 feature mask. Treat the profile as a trusted compiler target description. Preserve the detected ISA field when tuning. Cache sizes are in KiB, line size is in bytes and zero denotes an unavailable cache value or automatic policy. The compiler hashes the resolved profile into build, program and function cache identities. The [tests](check.py) replace a profile at the same path and verify that the generated binary changes and then reproduces.

## Code generation

| Decision | Policy |
|---|---|
| x64 heap descent | Bound the branch path to a quarter of L1 data capacity for four-byte keys, capped at 2,304 nodes. The cap preserves the proof for the final leaf and limits branch mispredictions. |
| x64 tree prefetch | Compute the possible descendant span in cache lines. For a known static tree bigger than L2 use a T1 hint, or T2 above the smallest reported L3. Unknown sizes keep T0. These are speculative hints. |
| Windows x64 probe groups | Use 16 sites below 32 KiB L1I and 32 otherwise. Calibration can choose 16, 32 or 64. |
| Apple Silicon probe groups | For large packed tables, use 128 sites on small instruction caches, 256 normally or 512 for a 128-byte line and at least 192 KiB L1I. Small and unpacked tables retain their shorter group. |
| x64 vector dispatch | Keep general allocation out of the private high ZMM bank. Resolve AVX-VNNI, wide dot and byte compression eligibility at compile time from the profile and feature exclusions. Fold the private feature load and remove dead branches. |

For the M4 Max the profile uses the performance-core caches. The second set of cache sizes is diagnostic. The Ryzen 9 9950X3D reported distinct 32 and 96 MiB L3 caches. Only the smaller capacity guides the static hints. These limits are estimates of useful capacity under load.

## Optional local calibration

```sh
python3 study/cpu/calibrate.py --output=local.cpu
build/ftftlc -O3 -lockcputype -mcpu-profile=local.cpu program.c -o calibrated
```

Run on an idle Apple Silicon or Windows x64 host from the checkout root. The [calibrator](calibrate.py) uses the local driver and a [separate test program](calibration.c). It records dependent access latency and sequential scan rate across 4 KiB to 256 MiB in `local.cpu.samples.json`. These measurements help interpret the hardware profile. The selection step compiles candidate layouts and measures fresh lookup inputs on both hosts and fresh heaps on Windows. The standard fixtures are excluded. Each candidate gets five trials of at least 60 ms per input length. A setting must reduce the geometric mean time by more than 3% to displace the automatic policy. Repeated inputs favor warmed branches and caches. Check results on the actual workload before deploying.

## Reproduce the comparison

Use the [source build instructions](../../docs/ftftlc.md#building-on-each-host) and [fixture setup](../release05/README.md#windows). On the Mac, run `python3 study/prepare.py` first. Transfer `build/codec.c` and `build/native10/fixtures` to the Windows checkout and use `./benchmarks/native10/count.ps1` to build the DynamoRIO client there. Run these commands on each host with Python 3.10 or later.

```sh
python3 study/cpu/check.py
python3 study/cpu/run_native.py --smoke
python3 study/cpu/run_native.py
# Windows only, after the full run
python study/cpu/count_windows.py
```

[The runner](run_native.py) uses the same source and fixture hashes for all five builds on each host. Default and locked FTFTLC use the same driver. FTLC 0.6.2, Clang and GCC use `-O3 -march=native` on Windows and Linux x64 and `-O3 -mcpu=native` on Apple Silicon. Each compiler determines which features to use. The measurements use the automatic profiles from [this compiler revision](https://github.com/mitgor/ftftlc/commit/07f4075). The calibration runs followed the standard measurements.

Five single-threaded workers run concurrently with rotating launch order. Each warms up for three process CPU seconds and accumulates ten samples of at least two CPU seconds each. Input and output checks run outside the timed interval. Apple uses [performance-core batch filtering](../../benchmarks/apple/batches.py) with a 99% instruction residency threshold and per-sample synchronization. Windows uses [process times](../../benchmarks/native10/run.py) and a [separate DynamoRIO pass](count_windows.py) over the timed workers. Estimates subtract two whole-process instruction totals at 288 and 32 calls, divide by 256 and take the median of three pairs. This can be noisy for short kernels. The CSV includes wall time, CPU dispersion and cycle units. Windows cycle units can differ from physical core cycles.

The native Clang and GCC gzip workers failed their round trip inside DynamoRIO with its default trace optimization, including a reproduction without the instruction counter. With `-disable_traces`, DynamoRIO instruments basic blocks without forming optimized traces. We used that setting for every Windows count, verified the output and checksum of each process, and kept all timing outside DynamoRIO.

Local files are in `build/cpu`. The [archive](raw) stores each host's `run.json` under its host name, the Windows trace and the separate calibration profiles and samples. Run `python3 study/cpu/report.py` to verify these files and the derived results, or add `--write` to regenerate the reports. This five-worker experiment has different load and target flags from earlier four-worker studies. Compare builds within the same run.
