# Four compilers on two native hosts

[Windows study](../README.md) · [NGINX servers on Windows](../nginx/README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_runs/run.json) · [Windows instruction traces](trace.json)

All four compilers ran the same 15 workloads at plain `-O3` on a Ryzen 9 9950X3D with [this Windows x64 build](https://github.com/mitgor/ftftlc/commit/7466b5d67e71593216b0e000468ec79d0c644744). One executable covers the original ten tasks. Two more cover the five C and C++ kernels. The [assembly study](../blend.md) explains the [separate comparison with PR #25](#windows-compositing-and-lookup). FTFTLC and FTLC require AVX2 and BMI2. Clang and GCC use their default targets. See the earlier [Zen 5](#windows-zen-5-comparison) and [Q8](#windows-q8-instruction-sets) runs for other flags.

The Mac results use the [Apple ARM64 update](https://github.com/mitgor/ftftlc/commit/fe8397cadc0d872edcc587b5c6f2ccdb84e87d04). All 15 Apple tasks ran alongside the PR #24 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_runs/README.md) includes the raw batches, timing including migrations, and the control build.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_runs/results.md) · [Final Apple rebuild](../../apple_runs/rebuild.json)

The [0.4.0 Windows smoke build](release.json) matches both current application workers. The prior [Windows rebuild](arm-sync.json) matches the PR #25 native control. The [macOS release build](release-macos.json) remains the control for the [earlier Apple run](../../apple_wide/results.md). Smoke timings are excluded.

Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.586** | 15.673 | 11.076 | 4.816 |
| FIR | **1.299** | 8.969 | 6.331 | 11.030 |
| Fluid | **13.403** | 18.579 | 20.652 | 19.227 |
| JSON scan | **3.013** | 9.695 | 7.276 | 7.079 |
| Lookup | **1.384** | 2.601 | 2.362 | 2.534 |
| Decimal | **1.905** | 6.256 | 4.990 | 5.724 |
| Histogram | **2.213** | 3.067 | 2.581 | 2.586 |
| Gzip | **70.469** | 130.591 | 119.474 | 106.482 |
| Composite | **0.098** | 3.986 | 1.513 | 3.814 |
| Varints | **2.091** | 4.089 | 3.309 | 5.122 |
| Q8 dot | **0.0536** | 0.2396 | 0.4893 | 0.3438 |
| Sobel | **0.1997** | 2.9579 | 2.9806 | 3.1433 |
| Block SAD | **0.0476** | 0.0479 | 0.4384 | 0.0948 |
| NGINX hash | **1.0972** | 2.9918 | 2.6263 | 2.7249 |
| NGINX escape | **0.3896** | 2.7060 | 2.7968 | 3.2210 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **12.815** | 13.966 | 16.112 | 16.526 |
| FIR | **2.178** | 13.807 | 2.736 | 11.246 |
| Fluid | **15.958** | 23.835 | 20.149 | 19.979 |
| JSON scan | **4.452** | 15.927 | 15.423 | 18.402 |
| Lookup | **2.968** | 5.025 | 4.754 | 5.827 |
| Decimal | **3.404** | 7.163 | 8.793 | 9.561 |
| Histogram | **4.035** | 4.822 | 4.448 | 4.569 |
| Gzip | **68.519** | 203.335 | 179.626 | 166.630 |
| Composite | **0.536** | 4.207 | 1.402 | 4.119 |
| Varints | **4.122** | 6.986 | 4.763 | 5.527 |
| Q8 dot | **0.1390** | 0.6418 | 0.1462 | 0.1455 |
| Sobel | **0.7229** | 4.6240 | 4.3580 | 4.2764 |
| Block SAD | **0.1400** | 0.2143 | 0.3213 | 0.1620 |
| NGINX hash | **2.0158** | 5.0298 | 4.3421 | 4.7107 |
| NGINX escape | **1.0242** | 4.3429 | 4.6884 | 4.9844 |


## Dynamic instructions

![Dynamic instructions](./instructions.svg)

Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **167,248** | 192,709 | 199,113 | 197,439 |
| FIR | **21,000** | 285,618 | 174,541 | 383,549 |
| Fluid | **354,992** | 420,268 | 513,665 | 439,027 |
| JSON scan | **60,056** | 301,202 | 309,227 | 266,234 |
| Lookup | **45,201** | 81,984 | 72,270 | 81,127 |
| Decimal | **67,626** | 172,018 | 187,993 | 169,978 |
| Histogram | **36,925** | 69,688 | 57,460 | 57,463 |
| Gzip | **1,411,892** | 2,372,638 | 2,154,773 | 2,148,494 |
| Composite | **2,176** | 100,374 | 34,889 | 94,245 |
| Varints | **70,062** | 135,796 | 154,525 | 151,456 |
| Q8 dot | **1,227** | 6,926 | 8,983 | 10,779 |
| Sobel | **5,442** | 112,446 | 102,345 | 104,257 |
| Block SAD | **840** | 1,488 | 11,731 | 2,390 |
| NGINX hash | **44,401** | 87,979 | 83,264 | 91,059 |
| NGINX escape | **5,600** | 119,539 | 119,538 | 139,882 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **168,955** | 176,056 | 169,178 | 206,599 |
| FIR | **26,846** | 249,020 | 37,813 | 232,665 |
| Fluid | **309,966** | 415,245 | 341,148 | 336,999 |
| JSON scan | **51,736** | 184,255 | 247,399 | 212,110 |
| Lookup | **42,250** | 67,008 | 64,791 | 73,697 |
| Decimal | **67,668** | 92,651 | 145,903 | 147,962 |
| Histogram | **69,538** | 82,184 | 82,100 | 90,296 |
| Gzip | **654,399** | 1,542,924 | 1,768,494 | 1,661,570 |
| Composite | **6,142** | 67,648 | 18,997 | 67,642 |
| Varints | **54,453** | 102,604 | 103,704 | 107,905 |
| Q8 dot | **1,274** | 10,005 | 2,832 | 2,836 |
| Sobel | **10,511** | 100,739 | 100,763 | 92,675 |
| Block SAD | **1,719** | 3,407 | 4,112 | 2,004 |
| NGINX hash | **42,666** | 68,072 | 73,517 | 77,615 |
| NGINX escape | **17,663** | 123,519 | 98,934 | 131,419 |


## Process cycles and Windows cycle units

Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **19,759** | 67,287 | 47,582 | 20,636 |
| FIR | **5,566** | 38,496 | 27,171 | 47,468 |
| Fluid | **57,635** | 79,662 | 88,668 | 82,380 |
| JSON scan | **12,905** | 41,615 | 31,230 | 30,352 |
| Lookup | **5,927** | 11,169 | 10,150 | 10,880 |
| Decimal | **8,147** | 26,805 | 21,389 | 24,503 |
| Histogram | **9,509** | 13,151 | 11,068 | 11,087 |
| Gzip | **302,978** | 560,162 | 512,849 | 456,486 |
| Composite | **422** | 17,139 | 6,504 | 16,339 |
| Varints | **8,961** | 17,530 | 14,200 | 22,019 |
| Q8 dot | **230** | 1,028 | 2,098 | 1,475 |
| Sobel | **859** | 12,698 | 12,769 | 13,491 |
| Block SAD | **204** | 205 | 1,881 | 407 |
| NGINX hash | **4,700** | 12,824 | 11,281 | 11,692 |
| NGINX escape | **1,671** | 11,619 | 12,040 | 13,754 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **35,059** | 38,029 | 44,125 | 45,067 |
| FIR | **5,448** | 34,459 | 6,798 | 27,998 |
| Fluid | **40,677** | 60,730 | 51,396 | 50,931 |
| JSON scan | **12,530** | 44,558 | 43,476 | 51,756 |
| Lookup | **8,116** | 13,691 | 12,974 | 15,881 |
| Decimal | **8,617** | 18,205 | 22,344 | 24,250 |
| Histogram | **10,101** | 12,088 | 11,142 | 11,410 |
| Gzip | **197,028** | 582,882 | 515,993 | 477,332 |
| Composite | **1,424** | 11,220 | 3,738 | 10,963 |
| Varints | **11,066** | 18,611 | 12,776 | 14,747 |
| Q8 dot | **347** | 1,601 | 363 | 362 |
| Sobel | **1,775** | 11,386 | 10,726 | 10,532 |
| Block SAD | **357** | 547 | 820 | 413 |
| NGINX hash | **5,049** | 12,626 | 10,903 | 11,827 |
| NGINX escape | **3,165** | 13,377 | 14,511 | 15,422 |

## Windows compositing and lookup

The [merged PR #25](https://github.com/mitgor/ftftlc/commit/09959d1) and current FTFTLC workers ran together in a [separate two-process comparison](blend-control.json). Each worker warmed up for three CPU seconds and ran ten intervals of at least two CPU seconds each. Changes use unrounded medians within this run. Negative values mean less work or time.

The standard lookup has 75% hits. Both [additional fixtures](../probes.py) have 50% hits. All three use 2,048 queries and 1,024 slots. Compare the two builds within a row. See the [x64 assembly and checks](../blend.md).

| Workload | PR #25 µs | Current µs | Time change | PR #25 instructions | Current instructions | Count change |
|---|---:|---:|---:|---:|---:|---:|
| Composite | 0.0984 | 0.0985 | +0.02% | 2,213 | 2,174 | -1.77% |
| Lookup, 75% full | 1.3734 | 1.3670 | -0.47% | 45,583 | 45,208 | -0.82% |
| Lookup, 25% full | 0.6860 | 0.6842 | -0.26% | 21,731 | 21,732 | +0.01% |
| Lookup, 87.5% full | 4.3286 | 4.2923 | -0.84% | 156,990 | 154,419 | -1.64% |

### Foreground as output

This [separate comparison](inplace.json) uses the [same alias check as on Apple Silicon](../../apple_cursor/inplace.c) with the original compositing kernel. Each batch restores the input once. After the first call, pixels are opaque and later calls preserve them. These two-worker measurements are excluded from the 15-workload charts.

| Build | CPU µs | Estimated instructions |
|---|---:|---:|
| PR #25 | 0.09839 | 2,206 |
| FTFTLC | 0.09870 | 2,183 |

### Short spans

The [same native workers](spans.json) process [prefixes of both standard planes](../spans.py). The 64-pixel case checks the previous loop boundary. These two-worker runs are separate from the main charts.

| Pixels | PR #25 ns | FTFTLC ns | CPU time change |
|---:|---:|---:|---:|
| 48 | 6.441 | 4.481 | -30.44% |
| 64 | 4.601 | 4.730 | +2.80% |
| 112 | 9.730 | 6.887 | -29.23% |

## Windows timing variability

No workload exceeded the [repeat threshold](../repeat.py) of 5% relative median absolute deviation for any compiler. See the [per-compiler measurements](native.csv).

The [extra heapsort check](heapsort-check.json) measured 4.6110 µs for FTFTLC, 15.7234 µs for FTLC, 11.1256 µs for Clang, 4.8134 µs for GCC. The charts retain the first run.

## Apple compiler change

The PR #24 and new FTFTLC workers ran on the same fixtures with FTLC, Clang and GCC. Negative changes indicate lower CPU time. The [Apple report](../../apple_runs/results.md) includes all batches, even those with core migrations. The five processes ran concurrently, so CPU frequency and shared resources can affect the measurements.

| Workload | PR #24 µs | New µs | Change | PR #24 cycles | New cycles | PR #24 instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Heapsort | 12.8742 | 12.8154 | -0.46% | 35,121 | 35,059 | 168,960 | 168,955 |
| FIR | 2.1847 | 2.1782 | -0.30% | 5,448 | 5,448 | 26,847 | 26,846 |
| Fluid | 15.9517 | 15.9576 | +0.04% | 40,686 | 40,677 | 309,969 | 309,966 |
| JSON scan | 4.4463 | 4.4516 | +0.12% | 12,544 | 12,530 | 51,729 | 51,736 |
| Lookup | 3.3986 | 2.9678 | -12.68% | 9,332 | 8,116 | 44,697 | 42,250 |
| Decimal | 3.3901 | 3.4045 | +0.43% | 8,606 | 8,617 | 67,667 | 67,668 |
| Histogram | 4.0339 | 4.0352 | +0.03% | 10,085 | 10,101 | 69,537 | 69,538 |
| Gzip | 68.6657 | 68.5187 | -0.21% | 197,326 | 197,028 | 654,425 | 654,399 |
| Composite | 0.5360 | 0.5356 | -0.08% | 1,425 | 1,424 | 6,335 | 6,142 |
| Varints | 4.1200 | 4.1217 | +0.04% | 10,988 | 11,066 | 54,453 | 54,453 |
| Q8 dot | 0.1396 | 0.1390 | -0.40% | 347 | 347 | 1,274 | 1,274 |
| Sobel | 0.7240 | 0.7229 | -0.15% | 1,775 | 1,775 | 10,511 | 10,511 |
| Block SAD | 0.1400 | 0.1400 | -0.05% | 357 | 357 | 1,719 | 1,719 |
| NGINX hash | 2.0165 | 2.0158 | -0.04% | 5,049 | 5,049 | 42,665 | 42,666 |
| NGINX escape | 1.0243 | 1.0242 | -0.01% | 3,165 | 3,165 | 17,664 | 17,663 |

## Earlier Apple comparison with PR #6

[PR #7 assembly study](../../apple_neon/README.md) · [Five workloads](../../apple_neon/five.json) · [Earlier rebuild](../../apple_neon/rebuild.json)

These five M4 Max workloads ran alongside the FTFTLC build from PR #6. Both columns use the same inputs and batch protocol. Negative percentages indicate lower process CPU time. The ten original workloads have identical FTFTLC executables across the two builds.

| Workload | Prior µs | New µs | Change | Prior cycles | New cycles | Prior instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Q8 dot | 0.1202 | 0.1196 | -0.49% | 355 | 353 | 1,606 | 1,638 |
| Sobel | 1.0778 | 0.6867 | -36.29% | 3,183 | 2,022 | 30,905 | 13,171 |
| Block SAD | 0.1249 | 0.1244 | -0.34% | 365 | 366 | 1,720 | 1,720 |
| NGINX hash | 3.0382 | 1.9079 | -37.20% | 9,395 | 5,923 | 47,599 | 39,690 |
| NGINX escape | 2.3050 | 2.3009 | -0.18% | 6,940 | 6,928 | 44,180 | 44,178 |

In a [separate alternating Q8 test](../../apple_neon/pairs.json), the previous and new binaries took turns. The following savings use the median of the ten within-pair changes.

* Cycles fell in 10 of 10 pairs. Median savings were 0.89%.
* CPU time fell in 8 of 10 pairs. Median savings were 1.58%.

## Windows byte loops before and after

The following byte loop, AVX2, Zen 5 and Q8 studies use the [PR #16 measurements](pr16-compute.json) and [traces](pr16-compute-trace.json). The C and C++ workers match the current Windows build byte for byte. The four-compiler tables above use fresh timings and traces.

In a [separate run](byte-control.json), [PR #15](https://github.com/mitgor/ftftlc/commit/3d0c618) and PR #16 ran together on the same fixtures. Each measured interval lasted at least two CPU seconds. The [instruction estimates](byte-control-trace.json) come from separate DynamoRIO runs on those binaries. See the [x64 assembly study](../packed.md) for each change.

| Workload | PR #15 µs | New µs | CPU time change | PR #15 instructions | New instructions |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.0584 | 0.0533 | -8.8% | 1,317 | 1,231 |
| Sobel | 0.2088 | 0.1979 | -5.2% | 5,690 | 5,444 |
| Block SAD | 0.0464 | 0.0464 | +0.1% | 842 | 842 |
| NGINX hash | 1.0867 | 1.0876 | +0.1% | 44,409 | 44,408 |
| NGINX escape | 0.4936 | 0.3827 | -22.5% | 7,785 | 5,600 |

We [repeated both NGINX tasks](nginx-repeat.json) on the same binaries to check how stable the timing differences were. MAD is the median absolute deviation relative to the median. Both runs are shown.

| Workload | Run | PR #15 µs | MAD | New µs | MAD | CPU time change |
|---|---|---:|---:|---:|---:|---:|
| NGINX hash | First | 1.0867 | 0.3% | 1.0876 | 0.1% | +0.1% |
| NGINX hash | Repeat | 1.0865 | 0.4% | 1.0859 | 0.4% | -0.1% |
| NGINX escape | First | 0.4936 | 0.4% | 0.3827 | 0.4% | -22.5% |
| NGINX escape | Repeat | 0.7240 | 0.3% | 0.3799 | 0.6% | -47.5% |

## Windows AVX2 comparison

![Default and AVX2 timings on Windows](avx2.svg)

In a [second run](avx2.json), Clang and GCC used `-O3 -mavx2 -mbmi2`. FTFTLC and FTLC used the same executables as above. All four were timed again with the [same schedule](../avx2.py). FTFTLC retained runtime dispatch to AVX-512 for Q8, Sobel and NGINX escaping. The next comparison enables both widths of VNNI for Clang and GCC. See the [x64 assembly study](../packed.md) for the differences between the loops.

### Median CPU time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **0.0539** | 0.2405 | 0.1977 | 0.2483 |
| Sobel | **0.2000** | 2.9652 | 2.9208 | 3.1059 |
| Block SAD | 0.0477 | 0.0480 | 0.1904 | **0.0477** |
| NGINX hash | **1.0970** | 2.9895 | 2.6226 | 2.7219 |
| NGINX escape | **0.3874** | 2.6978 | 2.7983 | 3.0442 |

### Median absolute deviation as a percentage of CPU time

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **0.14** | 0.42 | 0.45 | 0.28 |
| Sobel | 0.28 | **0.27** | 0.35 | 0.34 |
| Block SAD | 0.32 | 0.28 | **0.14** | 0.29 |
| NGINX hash | 0.45 | 0.40 | **0.35** | 0.38 |
| NGINX escape | **0.10** | 0.11 | 0.29 | 0.53 |

### Estimated dynamic instructions

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **1,230** | 6,935 | 4,372 | 5,653 |
| Sobel | **5,442** | 112,445 | 102,153 | 104,257 |
| Block SAD | **846** | 1,494 | 4,381 | 1,111 |
| NGINX hash | **44,403** | 87,974 | 83,264 | 91,571 |
| NGINX escape | **5,598** | 119,537 | 119,538 | 131,690 |

## Windows Zen 5 comparison

In this [separate run](zen5.json), Clang and GCC used `-O3 -march=znver5`. FTFTLC and FTLC used the unmodified plain `-O3` executables. A fifth worker used `-O3 -mno-avxvnni` to force the AVX2 fallback in FTFTLC. The [controller](../zen5.py) rechecked the inputs, driver hashes and output of each worker.

| Workload | Metric | FTFTLC | FTFTLC AVX2 | FTLC | Clang | GCC |
|---|---|---:|---:|---:|---:|---:|
| Q8 dot | CPU µs | 0.0543 | 0.1371 | 0.2421 | 0.1866 | 0.2488 |
| Q8 dot | MAD % | 0.23 | 0.24 | 0.12 | 0.25 | 0.36 |
| Q8 dot | Instructions | 1,228 | 2,979 | 6,924 | 3,356 | 6,165 |
| Sobel | CPU µs | 0.2015 | 0.2801 | 2.9877 | 2.8785 | 2.9522 |
| Sobel | MAD % | 0.19 | 0.14 | 0.26 | 0.35 | 0.41 |
| Sobel | Instructions | 5,440 | 8,228 | 112,442 | 100,608 | 104,257 |
| NGINX escape | CPU µs | 0.3901 | 1.5058 | 2.7143 | 2.6499 | 3.2149 |
| NGINX escape | MAD % | 0.43 | 0.56 | 0.22 | 0.32 | 0.25 |
| NGINX escape | Instructions | 5,600 | 42,163 | 119,542 | 108,315 | 131,686 |

## Windows Q8 instruction sets

An [additional run](q8-dispatch.json) on the same 256 blocks compares the default FTFTLC executable with the 256-bit AVX-VNNI and AVX2 paths. Clang and GCC could use both AVX-VNNI and AVX-512 VNNI in this run. The [controller](../q8_dispatch.py) uses the same warmup, sample duration and instruction counter as the standard run.

| Driver | Flags | CPU ns | MAD | Estimated instructions |
|---|---|---:|---:|---:|
| FTFTLC | `-O3` | 54.22 | 0.45% | 1,233 |
| FTFTLC | `-O3 -mno-avx512f` | 104.03 | 0.28% | 1,958 |
| FTFTLC | `-O3 -mno-avxvnni` | 137.59 | 0.21% | 2,982 |
| Clang | `-O3 -mavx2 -mbmi2 -mavxvnni -mavx512f -mavx512bw -mavx512vl -mavx512vnni` | 186.68 | 0.26% | 3,860 |
| GCC | `-O3 -mavx2 -mbmi2 -mavxvnni -mavx512f -mavx512bw -mavx512vl -mavx512vnni` | 248.43 | 0.44% | 6,165 |

## Windows compiler change

In a [separate two-process run](control.json), the pre-0.2 and 0.2 FTFTLC workers ran together on the same inputs. Each had three CPU seconds to warm up and ten intervals of at least two CPU seconds. These percentages compare only the paired run.

* Lookup went from 2.025 to 1.971 µs (-2.67% CPU time).
* Decimal went from 2.925 to 1.863 µs (-36.31% CPU time).

## Additional Windows inputs

These [0.2 sensitivity tests](https://github.com/mitgor/ftftlc/tree/v0.2.0/study/windows/results) are separate from the new 15-task run. These data use the original archived executables. The release comparison above uses fresh builds.

[Order and size checks](windows-extra.json) and [distribution and threshold checks](probes.json) use the same executables. Values are median CPU µs. The 1,024-element check uses a different array from the main heapsort row. Lookup suffixes count occupied slots out of 1,024.

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| varints-shuffled | **1.965** | 3.988 | 3.201 | 5.014 |
| varints-grouped | **1.954** | 3.998 | 3.192 | 4.685 |
| heap-1024 | **4.625** | 15.657 | 11.212 | 4.845 |
| heap-4096 | **45.152** | 72.090 | 54.040 | 114.923 |
| structural-shuffled | **2.107** | 10.408 | 6.274 | 5.899 |
| structural-grouped | **2.109** | 7.878 | 6.518 | 5.995 |
| lookup-256 | **0.826** | 1.213 | 0.969 | 1.148 |
| lookup-896 | **8.561** | 10.466 | 10.011 | 13.104 |
| heap-1536 | **7.368** | 24.164 | 17.607 | 7.680 |
| heap-1537 | **7.351** | 24.427 | 17.596 | 7.675 |
| heap-2816 | **22.856** | 47.591 | 34.595 | 23.972 |
| heap-2817 | **23.333** | 47.799 | 34.370 | 24.074 |

### Additional heapsort instructions

Estimated dynamic instructions per sort from [three paired traces](heap-trace.json) of each timed executable. The numeric suffix is the array length.

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| heap-1024 | **167,958** | 193,542 | 199,994 | 198,318 |
| heap-1536 | **267,209** | 308,747 | 318,409 | 316,283 |
| heap-1537 | **267,433** | 308,990 | 318,679 | 316,526 |
| heap-2816 | **538,091** | 615,851 | 633,638 | 630,859 |
| heap-2817 | **538,672** | 616,446 | 634,263 | 631,399 |
| heap-4096 | **825,546** | 938,609 | 964,499 | 961,703 |
