# Four compilers on two native hosts

[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_groups/run.json) · [Windows instruction traces](trace.json)

All four compilers ran the same 15 workloads at plain `-O3` on a Ryzen 9 9950X3D with [this Windows x64 build](https://github.com/mitgor/ftftlc/commit/c9352ab). One executable covers the original ten tasks. Two more cover the five C and C++ kernels. The [assembly study](../blend.md) explains the [separate comparison with PR #17](#windows-compositing-and-lookup). FTFTLC and FTLC require AVX2 and BMI2. Clang and GCC use their default targets. See the earlier [Zen 5](#windows-zen-5-comparison) and [Q8](#windows-q8-instruction-sets) runs for other flags.

The Mac results use the [Apple ARM64 update](https://github.com/mitgor/ftftlc/commit/d066dd83dac00570a2d3d95bdb5a61ff8390c55b). All 15 Apple tasks ran alongside the PR #18 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_groups/README.md) includes the raw batches, timing including migrations, and the control build.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_groups/results.md) · [Final Apple rebuild](../../apple_groups/rebuild.json)

Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.592** | 15.674 | 11.048 | 4.800 |
| FIR | **1.292** | 8.972 | 6.313 | 11.037 |
| Fluid | **13.417** | 18.571 | 20.646 | 19.191 |
| JSON scan | **3.009** | 9.682 | 7.265 | 7.054 |
| Lookup | **1.791** | 2.599 | 2.353 | 2.533 |
| Decimal | **1.898** | 6.243 | 4.956 | 5.683 |
| Histogram | **2.213** | 3.055 | 2.577 | 2.574 |
| Gzip | **71.048** | 129.895 | 119.825 | 106.638 |
| Composite | **0.218** | 3.926 | 1.490 | 3.759 |
| Varints | **2.103** | 4.089 | 3.291 | 5.110 |
| Q8 dot | **0.0537** | 0.2395 | 0.4922 | 0.3444 |
| Sobel | **0.2002** | 2.9574 | 2.9779 | 3.1162 |
| Block SAD | **0.0476** | 0.0478 | 0.4294 | 0.0949 |
| NGINX hash | **1.0985** | 2.9904 | 2.6320 | 2.7374 |
| NGINX escape | **0.3870** | 2.7080 | 2.8056 | 3.2046 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **12.488** | 13.612 | 15.791 | 16.115 |
| FIR | **2.102** | 13.302 | 2.623 | 10.820 |
| Fluid | **10.689** | 15.797 | 13.403 | 13.271 |
| JSON scan | **3.698** | 13.134 | 12.628 | 15.137 |
| Lookup | **2.542** | 3.502 | 3.304 | 4.056 |
| Decimal | **3.185** | 6.750 | 8.294 | 9.008 |
| Histogram | **3.954** | 4.720 | 4.353 | 4.451 |
| Gzip | **56.086** | 166.751 | 146.975 | 136.270 |
| Composite | **0.448** | 3.528 | 1.178 | 3.459 |
| Varints | **3.472** | 5.835 | 3.986 | 4.631 |
| Q8 dot | **0.1320** | 0.6077 | 0.1376 | 0.1374 |
| Sobel | **0.5340** | 3.5148 | 3.3118 | 3.2611 |
| Block SAD | **0.0995** | 0.1518 | 0.2254 | 0.1142 |
| NGINX hash | **1.4731** | 3.5789 | 3.1093 | 3.3242 |
| NGINX escape | **0.8848** | 3.8197 | 4.0496 | 4.3943 |


## Dynamic instructions

![Dynamic instructions](./instructions.svg)

Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **167,244** | 192,706 | 199,113 | 197,439 |
| FIR | **20,998** | 285,621 | 174,541 | 383,549 |
| Fluid | **354,994** | 420,268 | 513,665 | 439,027 |
| JSON scan | **60,059** | 301,198 | 309,227 | 266,234 |
| Lookup | **62,503** | 81,982 | 72,270 | 81,127 |
| Decimal | **67,626** | 172,015 | 187,993 | 169,978 |
| Histogram | **36,925** | 69,684 | 57,460 | 57,463 |
| Gzip | **1,411,894** | 2,372,644 | 2,154,773 | 2,148,494 |
| Composite | **5,976** | 100,376 | 34,889 | 94,245 |
| Varints | **70,062** | 135,799 | 154,525 | 151,456 |
| Q8 dot | **1,227** | 6,928 | 8,983 | 10,779 |
| Sobel | **5,439** | 112,445 | 102,345 | 104,257 |
| Block SAD | **840** | 1,487 | 11,731 | 2,390 |
| NGINX hash | **44,402** | 87,978 | 83,264 | 91,059 |
| NGINX escape | **5,601** | 119,538 | 119,538 | 139,882 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **168,905** | 175,999 | 169,112 | 206,531 |
| FIR | **26,840** | 248,980 | 37,807 | 232,646 |
| Fluid | **309,897** | 415,143 | 341,054 | 336,912 |
| JSON scan | **51,702** | 184,136 | 247,294 | 211,983 |
| Lookup | **51,351** | 66,992 | 64,776 | 73,676 |
| Decimal | **67,664** | 92,641 | 145,883 | 147,943 |
| Histogram | **69,512** | 82,156 | 82,072 | 90,269 |
| Gzip | **654,275** | 1,542,435 | 1,768,070 | 1,661,154 |
| Composite | **7,232** | 67,635 | 18,991 | 67,628 |
| Varints | **54,444** | 102,592 | 103,697 | 107,894 |
| Q8 dot | **1,274** | 10,004 | 2,832 | 2,835 |
| Sobel | **10,509** | 100,727 | 100,750 | 92,662 |
| Block SAD | **1,718** | 3,407 | 4,111 | 2,004 |
| NGINX hash | **42,656** | 68,051 | 73,497 | 77,592 |
| NGINX escape | **17,662** | 123,510 | 98,925 | 131,408 |


## Process cycles and Windows cycle units

Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **19,697** | 67,171 | 47,492 | 20,607 |
| FIR | **5,557** | 38,451 | 27,151 | 47,340 |
| Fluid | **57,515** | 79,638 | 88,585 | 82,301 |
| JSON scan | **12,917** | 41,611 | 31,145 | 30,310 |
| Lookup | **7,694** | 11,125 | 10,124 | 10,859 |
| Decimal | **8,150** | 26,783 | 21,285 | 24,368 |
| Histogram | **9,491** | 13,144 | 11,048 | 11,040 |
| Gzip | **303,654** | 558,865 | 512,772 | 457,315 |
| Composite | **940** | 16,864 | 6,406 | 16,098 |
| Varints | **9,049** | 17,576 | 14,156 | 21,994 |
| Q8 dot | **231** | 1,030 | 2,102 | 1,479 |
| Sobel | **858** | 12,700 | 12,767 | 13,349 |
| Block SAD | **204** | 205 | 1,841 | 407 |
| NGINX hash | **4,709** | 12,815 | 11,289 | 11,719 |
| NGINX escape | **1,662** | 11,585 | 12,057 | 13,747 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **34,818** | 37,922 | 44,003 | 44,899 |
| FIR | **5,437** | 34,406 | 6,785 | 27,974 |
| Fluid | **40,659** | 60,669 | 51,383 | 50,872 |
| JSON scan | **12,481** | 44,453 | 43,023 | 51,324 |
| Lookup | **9,906** | 13,658 | 12,921 | 15,813 |
| Decimal | **8,578** | 18,147 | 22,325 | 24,245 |
| Histogram | **10,089** | 12,051 | 11,103 | 11,373 |
| Gzip | **196,987** | 585,908 | 516,316 | 477,741 |
| Composite | **1,421** | 11,196 | 3,733 | 10,950 |
| Varints | **11,108** | 18,609 | 12,706 | 14,827 |
| Q8 dot | **347** | 1,600 | 362 | 361 |
| Sobel | **1,780** | 11,449 | 10,784 | 10,573 |
| Block SAD | **357** | 547 | 818 | 413 |
| NGINX hash | **5,042** | 12,613 | 10,908 | 11,830 |
| NGINX escape | **3,167** | 13,440 | 14,542 | 15,502 |

## Windows compositing and lookup

The [merged PR #17](https://github.com/mitgor/ftftlc/commit/a2e6789) and current FTFTLC workers ran together in a [separate two-process comparison](blend-control.json). Each worker warmed up for three CPU seconds and ran ten intervals of at least two CPU seconds each. Changes use unrounded medians within this run. Negative values mean less work or time.

The standard lookup has 75% hits. Both [additional fixtures](../probes.py) have 50% hits. All three use 2,048 queries and 1,024 slots. Compare the two builds within a row. See the [x64 assembly and checks](../blend.md).

| Workload | PR #17 µs | Current µs | Time change | PR #17 instructions | Current instructions | Count change |
|---|---:|---:|---:|---:|---:|---:|
| Composite | 0.6890 | 0.2167 | -68.56% | 16,447 | 5,966 | -63.73% |
| Lookup, 75% full | 1.9752 | 1.7632 | -10.73% | 63,111 | 62,503 | -0.96% |
| Lookup, 25% full | 0.8092 | 0.8099 | +0.09% | 32,033 | 30,738 | -4.04% |
| Lookup, 87.5% full | 8.4834 | 7.5155 | -11.41% | 210,261 | 210,307 | +0.02% |

## Apple compiler change

The PR #18 and new FTFTLC workers ran on the same fixtures with FTLC, Clang and GCC. Negative changes indicate lower CPU time. The [Apple report](../../apple_groups/results.md) includes all batches, even those with core migrations. The five processes ran concurrently, so CPU frequency and shared resources can affect the measurements.

| Workload | PR #18 µs | New µs | Change | PR #18 cycles | New cycles | PR #18 instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Heapsort | 12.4987 | 12.4880 | -0.09% | 34,873 | 34,818 | 168,904 | 168,905 |
| FIR | 2.1029 | 2.1019 | -0.05% | 5,441 | 5,437 | 26,840 | 26,840 |
| Fluid | 10.6813 | 10.6885 | +0.07% | 40,687 | 40,659 | 309,898 | 309,897 |
| JSON scan | 3.6682 | 3.6984 | +0.82% | 12,428 | 12,481 | 51,702 | 51,702 |
| Lookup | 2.9323 | 2.5415 | -13.33% | 11,451 | 9,906 | 54,842 | 51,351 |
| Decimal | 3.1756 | 3.1853 | +0.31% | 8,548 | 8,578 | 67,659 | 67,664 |
| Histogram | 3.9521 | 3.9544 | +0.06% | 10,091 | 10,089 | 69,512 | 69,512 |
| Gzip | 56.0295 | 56.0859 | +0.10% | 196,737 | 196,987 | 654,221 | 654,275 |
| Composite | 0.4480 | 0.4482 | +0.04% | 1,421 | 1,421 | 9,276 | 7,232 |
| Varints | 3.4453 | 3.4721 | +0.78% | 10,896 | 11,108 | 54,447 | 54,444 |
| Q8 dot | 0.1318 | 0.1320 | +0.16% | 347 | 347 | 1,274 | 1,274 |
| Sobel | 0.5350 | 0.5340 | -0.17% | 1,781 | 1,780 | 10,509 | 10,509 |
| Block SAD | 0.0992 | 0.0995 | +0.29% | 357 | 357 | 1,719 | 1,718 |
| NGINX hash | 1.4798 | 1.4731 | -0.46% | 5,085 | 5,042 | 42,656 | 42,656 |
| NGINX escape | 0.8888 | 0.8848 | -0.46% | 3,167 | 3,167 | 17,662 | 17,662 |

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
