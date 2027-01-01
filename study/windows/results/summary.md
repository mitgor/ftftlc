# Four compilers on two native hosts

[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_cursor/run.json) · [Windows instruction traces](trace.json)

All four compilers ran the same 15 workloads at plain `-O3` on a Ryzen 9 9950X3D with [this Windows x64 build](https://github.com/mitgor/ftftlc/commit/a05e7218117b58be3cd05163fa088a5be9247306). One executable covers the original ten tasks. Two more cover the five C and C++ kernels. The [assembly study](../blend.md) explains the [separate comparison with PR #23](#windows-compositing-and-lookup). FTFTLC and FTLC require AVX2 and BMI2. Clang and GCC use their default targets. See the earlier [Zen 5](#windows-zen-5-comparison) and [Q8](#windows-q8-instruction-sets) runs for other flags.

The Mac results use the [Apple ARM64 update](https://github.com/mitgor/ftftlc/commit/aaa0db69bb30992143977b71328f510f0a3aca6f). All 15 Apple tasks ran alongside the PR #22 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_cursor/README.md) includes the raw batches, timing including migrations, and the control build.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_cursor/results.md) · [Final Apple rebuild](../../apple_cursor/rebuild.json)

The [0.4.0 Windows smoke build](release.json) matches both current application workers. The prior [Windows rebuild](arm-sync.json) matches the PR #23 native control. The [macOS release build](release-macos.json) remains the control for the [earlier Apple run](../../apple_wide/results.md). Smoke timings are excluded.

Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **8.052** | 14.932 | 12.413 | 8.109 |
| FIR | **1.466** | 13.691 | 7.432 | 16.380 |
| Fluid | **19.845** | 24.152 | 27.482 | 24.848 |
| JSON scan | **4.170** | 17.180 | 11.908 | 11.161 |
| Lookup | **1.389** | 2.615 | 2.379 | 2.553 |
| Decimal | **1.990** | 6.505 | 5.192 | 5.805 |
| Histogram | **3.047** | 4.062 | 3.730 | 3.706 |
| Gzip | **98.695** | 181.275 | 153.081 | 157.385 |
| Composite | **0.113** | 5.652 | 1.701 | 5.228 |
| Varints | **3.254** | 6.119 | 5.640 | 7.048 |
| Q8 dot | **0.0552** | 0.2509 | 0.5098 | 0.3549 |
| Sobel | **0.2015** | 2.9918 | 3.0045 | 3.1442 |
| Block SAD | **0.0478** | 0.0481 | 0.4461 | 0.0954 |
| NGINX hash | **1.1071** | 3.0108 | 2.6501 | 2.7484 |
| NGINX escape | **0.3901** | 2.7154 | 2.8354 | 3.2238 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **11.885** | 12.795 | 14.844 | 15.306 |
| FIR | **1.805** | 11.392 | 2.250 | 9.284 |
| Fluid | **13.923** | 20.738 | 17.550 | 17.435 |
| JSON scan | **4.022** | 14.074 | 13.677 | 16.336 |
| Lookup | **3.076** | 4.545 | 4.306 | 5.282 |
| Decimal | **2.696** | 5.625 | 6.949 | 7.563 |
| Histogram | **3.244** | 3.868 | 3.563 | 3.653 |
| Gzip | **65.502** | 193.438 | 171.145 | 159.085 |
| Composite | **0.470** | 3.682 | 1.228 | 3.605 |
| Varints | **3.636** | 6.194 | 4.253 | 4.980 |
| Q8 dot | **0.1066** | 0.4899 | 0.1132 | 0.1116 |
| Sobel | **0.6198** | 4.0065 | 3.7781 | 3.7080 |
| Block SAD | **0.1244** | 0.1899 | 0.2852 | 0.1443 |
| NGINX hash | **1.7983** | 4.4211 | 3.8191 | 4.1438 |
| NGINX escape | **1.1247** | 4.7265 | 5.1386 | 5.4876 |


## Dynamic instructions

![Dynamic instructions](./instructions.svg)

Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **167,245** | 192,704 | 199,113 | 197,439 |
| FIR | **20,998** | 285,618 | 174,529 | 383,549 |
| Fluid | **354,994** | 420,273 | 513,665 | 439,027 |
| JSON scan | **60,054** | 301,198 | 309,227 | 266,234 |
| Lookup | **45,574** | 81,978 | 72,270 | 81,127 |
| Decimal | **67,625** | 172,022 | 187,993 | 169,978 |
| Histogram | **36,927** | 69,684 | 57,460 | 57,463 |
| Gzip | **1,411,894** | 2,372,641 | 2,154,773 | 2,148,494 |
| Composite | **2,212** | 100,380 | 34,889 | 94,245 |
| Varints | **70,065** | 135,794 | 154,525 | 151,456 |
| Q8 dot | **1,223** | 6,929 | 8,983 | 10,779 |
| Sobel | **5,440** | 112,451 | 102,345 | 104,257 |
| Block SAD | **841** | 1,486 | 11,731 | 2,390 |
| NGINX hash | **44,406** | 87,976 | 83,264 | 91,059 |
| NGINX escape | **5,599** | 119,538 | 119,538 | 139,882 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **168,968** | 176,072 | 169,184 | 206,623 |
| FIR | **26,846** | 249,033 | 37,816 | 232,684 |
| Fluid | **310,003** | 415,296 | 341,191 | 337,056 |
| JSON scan | **51,728** | 184,212 | 247,375 | 212,067 |
| Lookup | **44,710** | 67,032 | 64,809 | 73,716 |
| Decimal | **67,664** | 92,645 | 145,893 | 147,951 |
| Histogram | **69,525** | 82,171 | 82,087 | 90,284 |
| Gzip | **654,619** | 1,543,352 | 1,768,978 | 1,661,988 |
| Composite | **6,335** | 67,652 | 18,997 | 67,647 |
| Varints | **54,466** | 102,620 | 103,718 | 107,926 |
| Q8 dot | **1,274** | 10,005 | 2,832 | 2,836 |
| Sobel | **10,514** | 100,758 | 100,779 | 92,691 |
| Block SAD | **1,719** | 3,408 | 4,113 | 2,005 |
| NGINX hash | **42,668** | 68,079 | 73,525 | 77,623 |
| NGINX escape | **17,668** | 123,536 | 98,955 | 131,437 |


## Process cycles and Windows cycle units

Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | 35,024 | 62,841 | 53,235 | **34,179** |
| FIR | **6,145** | 58,645 | 32,044 | 69,808 |
| Fluid | **85,881** | 102,079 | 116,460 | 105,183 |
| JSON scan | **18,027** | 72,584 | 51,775 | 47,713 |
| Lookup | **5,956** | 11,219 | 10,204 | 10,943 |
| Decimal | **8,520** | 27,854 | 22,258 | 24,887 |
| Histogram | **13,161** | 17,462 | 15,996 | 15,628 |
| Gzip | **425,774** | 782,912 | 660,860 | 678,332 |
| Composite | **484** | 24,019 | 7,254 | 22,289 |
| Varints | **14,065** | 26,714 | 24,222 | 30,320 |
| Q8 dot | **236** | 1,082 | 2,183 | 1,522 |
| Sobel | **864** | 12,813 | 12,875 | 13,511 |
| Block SAD | **205** | 206 | 1,915 | 409 |
| NGINX hash | **4,732** | 12,911 | 11,365 | 11,769 |
| NGINX escape | **1,674** | 11,657 | 12,145 | 13,790 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **35,416** | 38,165 | 44,197 | 45,523 |
| FIR | **5,458** | 34,502 | 6,825 | 28,034 |
| Fluid | **40,777** | 60,879 | 51,529 | 51,076 |
| JSON scan | **12,523** | 44,048 | 42,588 | 51,120 |
| Lookup | **9,230** | 13,696 | 12,969 | 15,903 |
| Decimal | **8,606** | 18,089 | 22,304 | 24,267 |
| Histogram | **10,130** | 12,079 | 11,131 | 11,407 |
| Gzip | **198,942** | 588,966 | 520,039 | 481,875 |
| Composite | **1,428** | 11,213 | 3,739 | 10,988 |
| Varints | **10,898** | 18,635 | 12,800 | 14,973 |
| Q8 dot | **347** | 1,602 | 363 | 362 |
| Sobel | **1,780** | 11,507 | 10,851 | 10,631 |
| Block SAD | **358** | 548 | 822 | 416 |
| NGINX hash | **5,127** | 12,636 | 10,936 | 11,848 |
| NGINX escape | **3,173** | 13,323 | 14,502 | 15,468 |

## Windows compositing and lookup

The [merged PR #23](https://github.com/mitgor/ftftlc/commit/4fa42b2) and current FTFTLC workers ran together in a [separate two-process comparison](blend-control.json). Each worker warmed up for three CPU seconds and ran ten intervals of at least two CPU seconds each. Changes use unrounded medians within this run. Negative values mean less work or time.

The standard lookup has 75% hits. Both [additional fixtures](../probes.py) have 50% hits. All three use 2,048 queries and 1,024 slots. Compare the two builds within a row. See the [x64 assembly and checks](../blend.md).

| Workload | PR #23 µs | Current µs | Time change | PR #23 instructions | Current instructions | Count change |
|---|---:|---:|---:|---:|---:|---:|
| Composite | 0.0987 | 0.0988 | +0.11% | 2,568 | 2,212 | -13.87% |
| Lookup, 75% full | 1.5280 | 1.3715 | -10.25% | 53,340 | 45,581 | -14.55% |
| Lookup, 25% full | 0.7009 | 0.6930 | -1.12% | 22,205 | 21,724 | -2.17% |
| Lookup, 87.5% full | 5.4819 | 4.3910 | -19.90% | 200,485 | 156,988 | -21.70% |

### Foreground as output

This [separate comparison](inplace.json) uses the [same alias check as on Apple Silicon](../../apple_cursor/inplace.c) with the original compositing kernel. Each batch restores the input once. After the first call, pixels are opaque and later calls preserve them. These two-worker measurements are excluded from the 15-workload charts.

| Build | CPU µs | Estimated instructions |
|---|---:|---:|
| PR #23 | 3.97604 | 100,413 |
| FTFTLC | 0.09748 | 2,213 |

## Windows timing variability

A [second run](repeat.json) covers every workload where at least one compiler's median absolute deviation exceeded 5% of its median CPU time. All four original executables ran together again using the [same protocol](../repeat.py). Heapsort still exceeded the threshold in the second run, so a third check reused the same workers. The charts and rankings above retain the first run. Each entry gives median CPU time in µs followed by relative median absolute deviation.

| Workload | Run | FTFTLC | FTLC | Clang | GCC |
|---|---|---:|---:|---:|---:|
| Heapsort | First | 8.0522 (9.81%) | 14.9316 (1.36%) | 12.4125 (1.26%) | 8.1092 (7.63%) |
| Heapsort | Repeat | 6.2599 (25.88%) | 15.3286 (2.22%) | 11.9896 (4.91%) | 6.3387 (23.69%) |
| Heapsort | [Third](heapsort-check.json) | 4.5938 (0.26%) | 15.6774 (0.24%) | 11.0830 (0.32%) | 4.8275 (0.14%) |
| FIR | First | 1.4659 (2.72%) | 13.6911 (8.19%) | 7.4320 (4.57%) | 16.3803 (9.47%) |
| FIR | Repeat | 1.2961 (0.27%) | 8.9951 (0.49%) | 6.3341 (0.39%) | 11.0584 (0.23%) |
| Fluid | First | 19.8453 (5.77%) | 24.1518 (7.97%) | 27.4821 (4.50%) | 24.8481 (4.91%) |
| Fluid | Repeat | 13.4281 (0.49%) | 18.5485 (0.34%) | 20.7094 (0.60%) | 19.2001 (0.36%) |
| JSON scan | First | 4.1696 (5.13%) | 17.1802 (8.87%) | 11.9077 (6.02%) | 11.1607 (7.22%) |
| JSON scan | Repeat | 3.0183 (0.11%) | 9.7222 (0.52%) | 7.2966 (0.58%) | 7.0717 (0.12%) |
| Histogram | First | 3.0468 (4.65%) | 4.0620 (5.49%) | 3.7303 (9.35%) | 3.7059 (7.10%) |
| Histogram | Repeat | 2.2180 (0.43%) | 3.0730 (0.58%) | 2.5832 (0.38%) | 2.5774 (0.29%) |
| Gzip | First | 98.6945 (2.94%) | 181.2750 (5.53%) | 153.0814 (3.24%) | 157.3849 (6.14%) |
| Gzip | Repeat | 70.5579 (0.32%) | 130.4631 (0.31%) | 119.7426 (0.44%) | 106.7126 (0.51%) |
| Varints | First | 3.2539 (10.75%) | 6.1192 (10.74%) | 5.6404 (13.86%) | 7.0476 (6.75%) |
| Varints | Repeat | 2.1121 (0.37%) | 4.0833 (0.34%) | 3.3094 (0.20%) | 5.1617 (0.23%) |

## Apple compiler change

The PR #22 and new FTFTLC workers ran on the same fixtures with FTLC, Clang and GCC. Negative changes indicate lower CPU time. The [Apple report](../../apple_cursor/results.md) includes all batches, even those with core migrations. The five processes ran concurrently, so CPU frequency and shared resources can affect the measurements.

| Workload | PR #22 µs | New µs | Change | PR #22 cycles | New cycles | PR #22 instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Heapsort | 11.8920 | 11.8851 | -0.06% | 35,448 | 35,416 | 168,974 | 168,968 |
| FIR | 1.8057 | 1.8050 | -0.04% | 5,456 | 5,458 | 26,847 | 26,846 |
| Fluid | 13.8972 | 13.9231 | +0.19% | 40,797 | 40,777 | 310,012 | 310,003 |
| JSON scan | 4.0197 | 4.0219 | +0.05% | 12,565 | 12,523 | 51,727 | 51,728 |
| Lookup | 3.2083 | 3.0759 | -4.13% | 9,660 | 9,230 | 49,270 | 44,710 |
| Decimal | 2.7027 | 2.6960 | -0.25% | 8,605 | 8,606 | 67,664 | 67,664 |
| Histogram | 3.2393 | 3.2437 | +0.14% | 10,123 | 10,130 | 69,524 | 69,525 |
| Gzip | 65.3399 | 65.5022 | +0.25% | 198,269 | 198,942 | 654,570 | 654,619 |
| Composite | 0.4710 | 0.4700 | -0.20% | 1,428 | 1,428 | 6,341 | 6,335 |
| Varints | 3.6776 | 3.6361 | -1.13% | 11,050 | 10,898 | 54,466 | 54,466 |
| Q8 dot | 0.1070 | 0.1066 | -0.39% | 347 | 347 | 1,274 | 1,274 |
| Sobel | 0.6215 | 0.6198 | -0.27% | 1,780 | 1,780 | 10,514 | 10,514 |
| Block SAD | 0.1242 | 0.1244 | +0.14% | 358 | 358 | 1,719 | 1,719 |
| NGINX hash | 1.7789 | 1.7983 | +1.09% | 5,101 | 5,127 | 42,669 | 42,668 |
| NGINX escape | 1.1277 | 1.1247 | -0.27% | 3,172 | 3,173 | 17,667 | 17,668 |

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
