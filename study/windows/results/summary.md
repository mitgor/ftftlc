# Four compilers on two native hosts

[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_wide/run.json) · [Windows instruction traces](trace.json)

All four compilers ran the same 15 workloads at plain `-O3` on a Ryzen 9 9950X3D with [this Windows x64 build](https://github.com/mitgor/ftftlc/commit/e5eddba03a0725f9ae9169731d296b70f5badff6). One executable covers the original ten tasks. Two more cover the five C and C++ kernels. The [assembly study](../blend.md) explains the [separate comparison with PR #19](#windows-compositing-and-lookup). FTFTLC and FTLC require AVX2 and BMI2. Clang and GCC use their default targets. See the earlier [Zen 5](#windows-zen-5-comparison) and [Q8](#windows-q8-instruction-sets) runs for other flags.

The Mac results use the [Apple ARM64 update](https://github.com/mitgor/ftftlc/commit/ebb4856fc572233397c0f1375a5fed0f84f1cc8e). All 15 Apple tasks ran alongside the PR #20 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_wide/README.md) includes the raw batches, timing including migrations, and the control build.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_wide/results.md) · [Final Apple rebuild](../../apple_wide/rebuild.json)

The [0.4.0 Windows smoke build](release.json) reproduces all three timed FTFTLC executables after integrating the ARM64 changes. The [macOS release build](release-macos.json) supplies the PR #20 control for all 15 Apple workloads. Smoke timings are excluded.

Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **7.559** | 14.583 | 12.349 | 7.606 |
| FIR | **1.428** | 14.588 | 8.464 | 17.315 |
| Fluid | **18.823** | 22.905 | 27.619 | 25.765 |
| JSON scan | **3.153** | 9.986 | 7.344 | 7.168 |
| Lookup | **1.746** | 2.611 | 2.386 | 2.557 |
| Decimal | **3.189** | 8.692 | 8.001 | 7.959 |
| Histogram | **2.229** | 3.092 | 2.601 | 2.591 |
| Gzip | **71.034** | 131.130 | 120.431 | 107.138 |
| Composite | **0.109** | 4.022 | 1.525 | 3.839 |
| Varints | **3.438** | 6.029 | 5.425 | 6.840 |
| Q8 dot | **0.0707** | 0.3160 | 0.5632 | 0.4603 |
| Sobel | **0.2768** | 4.7067 | 4.3576 | 4.9626 |
| Block SAD | **0.0613** | 0.0677 | 0.6350 | 0.1178 |
| NGINX hash | **1.2152** | 3.5850 | 2.8327 | 2.9802 |
| NGINX escape | **0.3881** | 2.7257 | 2.8290 | 3.2108 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **11.698** | 12.600 | 14.587 | 14.974 |
| FIR | **1.852** | 11.716 | 2.321 | 9.585 |
| Fluid | **13.949** | 20.838 | 17.600 | 17.507 |
| JSON scan | **4.110** | 14.499 | 14.014 | 16.778 |
| Lookup | **3.234** | 4.573 | 4.336 | 5.296 |
| Decimal | **2.930** | 6.188 | 7.631 | 8.260 |
| Histogram | **3.433** | 4.108 | 3.795 | 3.891 |
| Gzip | **62.738** | 185.904 | 163.868 | 152.454 |
| Composite | **0.465** | 3.640 | 1.218 | 3.570 |
| Varints | **3.591** | 6.090 | 4.196 | 4.903 |
| Q8 dot | **0.1153** | 0.5328 | 0.1211 | 0.1205 |
| Sobel | **0.6280** | 4.0423 | 3.8223 | 3.7456 |
| Block SAD | **0.1255** | 0.1924 | 0.2881 | 0.1455 |
| NGINX hash | **1.7240** | 4.3364 | 3.7407 | 4.0558 |
| NGINX escape | **1.0891** | 4.5813 | 4.9846 | 5.3176 |


## Dynamic instructions

![Dynamic instructions](./instructions.svg)

Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **167,248** | 192,708 | 199,113 | 197,439 |
| FIR | **20,996** | 285,618 | 174,541 | 383,549 |
| Fluid | **354,996** | 420,272 | 513,665 | 439,027 |
| JSON scan | **60,057** | 301,201 | 309,227 | 266,234 |
| Lookup | **54,406** | 81,981 | 72,270 | 81,127 |
| Decimal | **67,617** | 172,014 | 187,993 | 169,978 |
| Histogram | **36,925** | 69,684 | 57,460 | 57,463 |
| Gzip | **1,411,894** | 2,372,639 | 2,154,773 | 2,148,494 |
| Composite | **2,757** | 100,375 | 34,889 | 94,245 |
| Varints | **70,062** | 135,796 | 154,525 | 151,456 |
| Q8 dot | **1,230** | 6,926 | 8,983 | 10,779 |
| Sobel | **5,445** | 112,444 | 102,357 | 104,257 |
| Block SAD | **839** | 1,484 | 11,731 | 2,390 |
| NGINX hash | **44,408** | 87,980 | 83,264 | 91,059 |
| NGINX escape | **5,599** | 119,538 | 119,538 | 139,882 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **168,991** | 176,090 | 169,214 | 206,649 |
| FIR | **26,850** | 249,047 | 37,818 | 232,701 |
| Fluid | **310,017** | 415,309 | 341,212 | 337,051 |
| JSON scan | **51,732** | 184,238 | 247,387 | 212,078 |
| Lookup | **49,275** | 67,033 | 64,817 | 73,724 |
| Decimal | **67,667** | 92,655 | 145,904 | 147,960 |
| Histogram | **69,530** | 82,176 | 82,093 | 90,289 |
| Gzip | **654,650** | 1,543,519 | 1,769,058 | 1,662,092 |
| Composite | **6,342** | 67,657 | 18,998 | 67,649 |
| Varints | **54,467** | 102,624 | 103,721 | 107,928 |
| Q8 dot | **1,274** | 10,005 | 2,832 | 2,836 |
| Sobel | **10,514** | 100,760 | 100,782 | 92,696 |
| Block SAD | **1,719** | 3,408 | 4,113 | 2,005 |
| NGINX hash | **42,667** | 68,081 | 73,526 | 77,621 |
| NGINX escape | **17,670** | 123,551 | 98,963 | 131,453 |


## Process cycles and Windows cycle units

Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **32,615** | 63,532 | 52,431 | 33,256 |
| FIR | **6,139** | 61,811 | 36,620 | 73,436 |
| Fluid | **82,755** | 99,173 | 119,458 | 110,541 |
| JSON scan | **13,505** | 43,246 | 31,429 | 30,606 |
| Lookup | **7,486** | 11,245 | 10,223 | 10,985 |
| Decimal | **13,817** | 37,394 | 34,388 | 34,620 |
| Histogram | **9,568** | 13,232 | 11,146 | 11,124 |
| Gzip | **304,932** | 562,689 | 516,322 | 459,502 |
| Composite | **467** | 17,234 | 6,535 | 16,448 |
| Varints | **14,641** | 25,697 | 23,504 | 29,604 |
| Q8 dot | **303** | 1,377 | 2,441 | 2,000 |
| Sobel | **1,195** | 20,040 | 18,863 | 21,574 |
| Block SAD | **262** | 291 | 2,726 | 507 |
| NGINX hash | **5,186** | 15,500 | 12,145 | 12,786 |
| NGINX escape | **1,668** | 11,661 | 12,116 | 13,803 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **35,365** | 38,167 | 44,228 | 45,442 |
| FIR | **5,461** | 34,508 | 6,820 | 28,053 |
| Fluid | **40,788** | 60,892 | 51,554 | 51,068 |
| JSON scan | **12,523** | 44,277 | 42,896 | 51,394 |
| Lookup | **9,670** | 13,706 | 12,976 | 15,926 |
| Decimal | **8,594** | 18,141 | 22,333 | 24,254 |
| Histogram | **10,095** | 12,080 | 11,136 | 11,401 |
| Gzip | **198,826** | 588,858 | 520,689 | 483,926 |
| Composite | **1,428** | 11,198 | 3,741 | 10,992 |
| Varints | **10,988** | 18,631 | 12,846 | 15,009 |
| Q8 dot | **347** | 1,602 | 363 | 362 |
| Sobel | **1,780** | 11,492 | 10,854 | 10,633 |
| Block SAD | **358** | 548 | 822 | 416 |
| NGINX hash | **5,031** | 12,640 | 10,907 | 11,845 |
| NGINX escape | **3,176** | 13,370 | 14,534 | 15,503 |

## Windows compositing and lookup

The [merged PR #19](https://github.com/mitgor/ftftlc/commit/4c81ec8) and current FTFTLC workers ran together in a [separate two-process comparison](blend-control.json). Each worker warmed up for three CPU seconds and ran ten intervals of at least two CPU seconds each. Changes use unrounded medians within this run. Negative values mean less work or time.

The standard lookup has 75% hits. Both [additional fixtures](../probes.py) have 50% hits. All three use 2,048 queries and 1,024 slots. Compare the two builds within a row. See the [x64 assembly and checks](../blend.md).

| Workload | PR #19 µs | Current µs | Time change | PR #19 instructions | Current instructions | Count change |
|---|---:|---:|---:|---:|---:|---:|
| Composite | 0.2218 | 0.1079 | -51.37% | 5,964 | 2,759 | -53.73% |
| Lookup, 75% full | 1.7743 | 1.7075 | -3.76% | 62,502 | 54,410 | -12.95% |
| Lookup, 25% full | 0.8200 | 0.6404 | -21.90% | 30,738 | 22,809 | -25.79% |
| Lookup, 87.5% full | 7.6320 | 7.1252 | -6.64% | 210,307 | 201,964 | -3.97% |

## Windows timing variability

A [second run](repeat.json) covers every workload where at least one compiler's median absolute deviation exceeded 5% of its median CPU time. All four original executables ran together again using the [same protocol](../repeat.py). The charts and rankings above retain the first run. Each entry gives median CPU time in µs followed by relative median absolute deviation.

| Workload | Run | FTFTLC | FTLC | Clang | GCC |
|---|---|---:|---:|---:|---:|
| Decimal | First | 3.1892 (8.35%) | 8.6921 (7.20%) | 8.0014 (11.61%) | 7.9587 (9.03%) |
| Decimal | Repeat | 1.9096 (0.48%) | 6.2592 (0.33%) | 4.9907 (0.32%) | 5.7212 (0.37%) |
| Heapsort | First | 7.5593 (13.80%) | 14.5831 (1.28%) | 12.3490 (2.74%) | 7.6057 (14.25%) |
| Heapsort | Repeat | 4.6085 (0.44%) | 15.7312 (0.31%) | 11.1527 (0.31%) | 4.8355 (0.26%) |
| FIR | First | 1.4281 (0.72%) | 14.5876 (11.67%) | 8.4639 (4.17%) | 17.3147 (8.30%) |
| FIR | Repeat | 1.3000 (0.49%) | 8.9896 (0.38%) | 6.3446 (0.17%) | 11.0425 (0.58%) |
| Fluid | First | 18.8231 (9.69%) | 22.9052 (3.72%) | 27.6192 (5.10%) | 25.7649 (7.02%) |
| Fluid | Repeat | 13.4197 (0.51%) | 18.5495 (0.46%) | 20.6068 (0.29%) | 19.1886 (0.26%) |
| Varints | First | 3.4378 (6.97%) | 6.0286 (7.64%) | 5.4249 (9.12%) | 6.8399 (6.46%) |
| Varints | Repeat | 2.1287 (0.43%) | 4.1107 (0.56%) | 3.3225 (0.62%) | 5.1803 (0.53%) |
| Q8 dot | First | 0.0707 (6.69%) | 0.3160 (6.24%) | 0.5632 (3.77%) | 0.4603 (8.15%) |
| Q8 dot | Repeat | 0.0538 (0.27%) | 0.2391 (0.38%) | 0.4907 (0.53%) | 0.3446 (0.26%) |
| Sobel | First | 0.2768 (5.25%) | 4.7067 (8.17%) | 4.3576 (4.92%) | 4.9626 (9.99%) |
| Sobel | Repeat | 0.2008 (0.45%) | 2.9702 (0.64%) | 2.9801 (0.69%) | 3.0687 (1.08%) |
| Block SAD | First | 0.0613 (3.46%) | 0.0677 (3.61%) | 0.6350 (8.19%) | 0.1178 (2.46%) |
| Block SAD | Repeat | 0.0477 (0.47%) | 0.0480 (0.26%) | 0.4400 (1.07%) | 0.0951 (0.26%) |
| NGINX hash | First | 1.2152 (10.07%) | 3.5850 (15.24%) | 2.8327 (6.55%) | 2.9802 (8.78%) |
| NGINX hash | Repeat | 1.0994 (0.36%) | 3.0028 (0.55%) | 2.6467 (0.50%) | 2.7410 (0.23%) |

## Apple compiler change

The PR #20 and new FTFTLC workers ran on the same fixtures with FTLC, Clang and GCC. Negative changes indicate lower CPU time. The [Apple report](../../apple_wide/results.md) includes all batches, even those with core migrations. The five processes ran concurrently, so CPU frequency and shared resources can affect the measurements.

| Workload | PR #20 µs | New µs | Change | PR #20 cycles | New cycles | PR #20 instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Heapsort | 11.6866 | 11.6980 | +0.10% | 35,443 | 35,365 | 168,996 | 168,991 |
| FIR | 1.8589 | 1.8520 | -0.37% | 5,461 | 5,461 | 26,851 | 26,850 |
| Fluid | 13.9394 | 13.9486 | +0.07% | 40,787 | 40,788 | 310,007 | 310,017 |
| JSON scan | 4.1329 | 4.1102 | -0.55% | 12,574 | 12,523 | 51,732 | 51,732 |
| Lookup | 3.3931 | 3.2339 | -4.69% | 10,111 | 9,670 | 51,380 | 49,275 |
| Decimal | 2.9407 | 2.9299 | -0.37% | 8,600 | 8,594 | 67,667 | 67,667 |
| Histogram | 3.4324 | 3.4325 | +0.00% | 10,074 | 10,095 | 69,528 | 69,530 |
| Gzip | 62.9066 | 62.7384 | -0.27% | 198,969 | 198,826 | 654,641 | 654,650 |
| Composite | 0.4645 | 0.4645 | -0.00% | 1,428 | 1,428 | 7,234 | 6,342 |
| Varints | 3.5673 | 3.5915 | +0.68% | 10,921 | 10,988 | 54,469 | 54,467 |
| Q8 dot | 0.1152 | 0.1153 | +0.11% | 347 | 347 | 1,275 | 1,274 |
| Sobel | 0.6291 | 0.6280 | -0.18% | 1,780 | 1,780 | 10,514 | 10,514 |
| Block SAD | 0.1257 | 0.1255 | -0.13% | 358 | 358 | 1,719 | 1,719 |
| NGINX hash | 1.7496 | 1.7240 | -1.46% | 5,095 | 5,031 | 42,668 | 42,667 |
| NGINX escape | 1.0901 | 1.0891 | -0.09% | 3,178 | 3,176 | 17,672 | 17,670 |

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
