# Four compilers on two native hosts

[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_pair/run.json) · [Windows instruction traces](trace.json)

The first ten Windows tasks use the original worker, which was byte-identical in PR #11 and the new build. The five additional tasks use separate C and C++ workers. All 15 Apple tasks ran alongside the PR #10 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_pair/README.md) includes the raw batches, timing including migrations, and the control build. All 15 Windows workloads were rerun on the Ryzen 9 9950X3D. The [x64 assembly study](../packed.md) explains the separate comparison with PR #11. FTFTLC selected AVX-512 VNNI at runtime for Q8 on this CPU. See the [Q8 comparison](#windows-q8-instruction-sets) for alternative target flags.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_pair/results.md) · [Final Apple rebuild](../../apple_pair/rebuild.json)

Each result is a median per task at `-O3`. Bold marks the lowest unrounded median. Displayed values can tie after rounding. Small differences may reflect clock changes or scheduling. The charts use independent scales per workload and host.

## Process CPU time in µs

![Process CPU time in µs](./cpu_us.svg)

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **4.584** | 15.621 | 11.051 | 4.798 |
| FIR | **1.294** | 9.014 | 6.318 | 11.114 |
| Fluid | **13.393** | 18.457 | 20.666 | 19.128 |
| JSON scan | **3.004** | 9.693 | 7.252 | 7.048 |
| Lookup | **1.999** | 2.589 | 2.357 | 2.522 |
| Decimal | **1.900** | 6.230 | 4.954 | 5.682 |
| Histogram | **2.211** | 3.056 | 2.573 | 2.576 |
| Gzip | **70.550** | 130.280 | 119.325 | 106.596 |
| Composite | **0.682** | 3.863 | 1.462 | 3.692 |
| Varints | **2.105** | 4.081 | 3.304 | 5.138 |
| Q8 dot | **0.0681** | 0.2374 | 0.4834 | 0.3408 |
| Sobel | **0.2722** | 2.8926 | 2.9129 | 3.0342 |
| Block SAD | **0.0475** | 0.0477 | 0.4351 | 0.0948 |
| NGINX hash | **1.0892** | 2.9747 | 2.6314 | 2.7334 |
| NGINX escape | **1.4809** | 2.6691 | 2.7669 | 3.1583 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **8.816** | 9.607 | 11.133 | 11.334 |
| FIR | **1.412** | 9.207 | 1.758 | 7.266 |
| Fluid | **10.308** | 15.342 | 12.994 | 12.871 |
| JSON scan | **3.140** | 11.329 | 10.933 | 13.023 |
| Lookup | **2.968** | 3.455 | 3.275 | 4.011 |
| Decimal | **2.187** | 4.760 | 5.656 | 6.149 |
| Histogram | **2.638** | 3.148 | 2.926 | 3.020 |
| Gzip | **49.695** | 145.955 | 129.327 | 118.931 |
| Composite | **0.721** | 2.862 | 0.949 | 2.788 |
| Varints | **2.804** | 4.672 | 3.244 | 3.735 |
| Q8 dot | **0.0928** | 0.4221 | 0.0969 | 0.0955 |
| Sobel | **0.4817** | 3.1877 | 3.0065 | 2.9284 |
| Block SAD | **0.0913** | 0.1394 | 0.2086 | 0.1053 |
| NGINX hash | **1.4227** | 3.4699 | 3.0118 | 3.2355 |
| NGINX escape | **1.4530** | 3.6814 | 4.0061 | 4.2768 |


## Dynamic instructions

![Dynamic instructions](./instructions.svg)

Windows uses separate DynamoRIO estimates. Apple uses process counters. Compare within each host.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **167,246** | 192,708 | 199,113 | 197,439 |
| FIR | **20,995** | 285,617 | 174,541 | 383,549 |
| Fluid | **354,992** | 420,270 | 513,665 | 439,027 |
| JSON scan | **60,057** | 301,198 | 309,227 | 266,234 |
| Lookup | **63,116** | 81,981 | 72,270 | 81,127 |
| Decimal | **67,623** | 172,018 | 187,993 | 169,978 |
| Histogram | **36,922** | 69,682 | 57,460 | 57,463 |
| Gzip | **1,411,895** | 2,372,640 | 2,154,773 | 2,148,494 |
| Composite | **16,446** | 100,370 | 34,889 | 94,245 |
| Varints | **73,135** | 135,795 | 154,525 | 151,456 |
| Q8 dot | **1,389** | 6,923 | 8,983 | 10,779 |
| Sobel | **8,232** | 112,441 | 102,345 | 104,257 |
| Block SAD | **839** | 1,483 | 11,731 | 2,390 |
| NGINX hash | **44,402** | 87,983 | 83,264 | 91,059 |
| NGINX escape | **42,149** | 119,540 | 119,538 | 139,882 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **168,873** | 175,965 | 169,069 | 206,486 |
| FIR | **26,834** | 248,943 | 37,798 | 232,613 |
| Fluid | **309,893** | 415,135 | 341,048 | 336,906 |
| JSON scan | **51,691** | 184,092 | 247,254 | 211,936 |
| Lookup | **58,969** | 66,989 | 64,772 | 73,671 |
| Decimal | **67,641** | 92,601 | 145,834 | 147,884 |
| Histogram | **69,500** | 82,141 | 82,058 | 90,254 |
| Gzip | **654,048** | 1,541,809 | 1,767,496 | 1,660,595 |
| Composite | **14,899** | 67,622 | 18,987 | 67,615 |
| Varints | **54,433** | 102,571 | 103,681 | 107,877 |
| Q8 dot | **1,596** | 10,000 | 2,830 | 2,834 |
| Sobel | **10,941** | 100,725 | 100,748 | 92,661 |
| Block SAD | **1,718** | 3,407 | 4,111 | 2,004 |
| NGINX hash | **42,659** | 68,053 | 73,499 | 77,595 |
| NGINX escape | **41,090** | 123,509 | 98,925 | 131,408 |


## Process cycles and Windows cycle units

Windows reports QueryProcessCycleTime units. They can track a fixed-rate clock. Only Apple has measured CPI in the CSV.

### Windows · Ryzen 9 9950X3D

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **19,691** | 67,074 | 47,393 | 20,570 |
| FIR | **5,577** | 38,651 | 27,215 | 47,509 |
| Fluid | **57,451** | 79,398 | 88,555 | 82,223 |
| JSON scan | **12,907** | 41,470 | 31,136 | 30,318 |
| Lookup | **8,569** | 11,099 | 10,090 | 10,827 |
| Decimal | **8,144** | 26,714 | 21,254 | 24,365 |
| Histogram | **9,495** | 13,110 | 11,037 | 11,041 |
| Gzip | **302,680** | 559,273 | 512,551 | 456,485 |
| Composite | **2,927** | 16,566 | 6,295 | 15,801 |
| Varints | **9,042** | 17,516 | 14,171 | 22,041 |
| Q8 dot | **292** | 1,019 | 2,078 | 1,461 |
| Sobel | **1,169** | 12,449 | 12,483 | 13,043 |
| Block SAD | **204** | 205 | 1,871 | 407 |
| NGINX hash | **4,690** | 12,798 | 11,274 | 11,690 |
| NGINX escape | **6,344** | 11,437 | 11,888 | 13,538 |

### macOS · Apple M4 Max

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Heapsort | **34,765** | 37,873 | 43,952 | 44,726 |
| FIR | **5,451** | 34,928 | 6,798 | 28,064 |
| Fluid | **40,586** | 60,583 | 51,252 | 50,782 |
| JSON scan | **12,395** | 44,657 | 43,168 | 51,331 |
| Lookup | **11,735** | 13,642 | 12,912 | 15,884 |
| Decimal | **8,540** | 18,635 | 22,208 | 24,155 |
| Histogram | **10,048** | 12,043 | 11,110 | 11,409 |
| Gzip | **195,919** | 575,888 | 510,949 | 469,925 |
| Composite | **2,830** | 11,210 | 3,727 | 10,916 |
| Varints | **11,043** | 18,474 | 12,787 | 14,712 |
| Q8 dot | **351** | 1,596 | 361 | 360 |
| Sobel | **1,780** | 11,455 | 10,765 | 10,604 |
| Block SAD | **358** | 546 | 818 | 413 |
| NGINX hash | **5,146** | 12,655 | 11,013 | 11,866 |
| NGINX escape | **5,197** | 13,318 | 14,613 | 15,440 |

## Apple compiler change

The PR #10 and new FTFTLC workers ran on the same fixtures with FTLC, Clang and GCC. The [Sobel control](../../apple_pair/results.md#additional-inputs-and-sobel-control) separates the intervening scheduling change. Negative changes indicate lower CPU time. The ten original tasks have identical FTFTLC instruction listings, so their small differences show timing variation.

| Workload | PR #10 µs | New µs | Change | PR #10 cycles | New cycles | PR #10 instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Heapsort | 8.8370 | 8.8159 | -0.24% | 34,855 | 34,765 | 168,873 | 168,873 |
| FIR | 1.4074 | 1.4120 | +0.33% | 5,458 | 5,451 | 26,834 | 26,834 |
| Fluid | 10.2966 | 10.3081 | +0.11% | 40,584 | 40,586 | 309,893 | 309,893 |
| JSON scan | 3.1436 | 3.1402 | -0.11% | 12,414 | 12,395 | 51,691 | 51,691 |
| Lookup | 2.9713 | 2.9683 | -0.10% | 11,726 | 11,735 | 58,969 | 58,969 |
| Decimal | 2.1868 | 2.1867 | -0.01% | 8,523 | 8,540 | 67,641 | 67,641 |
| Histogram | 2.6309 | 2.6384 | +0.28% | 10,051 | 10,048 | 69,500 | 69,500 |
| Gzip | 49.6215 | 49.6951 | +0.15% | 195,921 | 195,919 | 654,042 | 654,048 |
| Composite | 0.7200 | 0.7212 | +0.17% | 2,831 | 2,830 | 14,899 | 14,899 |
| Varints | 2.8069 | 2.8040 | -0.10% | 11,065 | 11,043 | 54,433 | 54,433 |
| Q8 dot | 0.0933 | 0.0928 | -0.47% | 352 | 351 | 1,637 | 1,596 |
| Sobel | 0.4894 | 0.4817 | -1.57% | 1,799 | 1,780 | 11,497 | 10,941 |
| Block SAD | 0.0912 | 0.0913 | +0.07% | 358 | 358 | 1,718 | 1,718 |
| NGINX hash | 1.4207 | 1.4227 | +0.14% | 5,152 | 5,146 | 42,659 | 42,659 |
| NGINX escape | 1.5496 | 1.4530 | -6.23% | 5,590 | 5,197 | 42,111 | 41,090 |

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

In a [separate run](byte-control.json), the PR #11 and new FTFTLC workers ran together on the same fixtures. Each measured interval lasted at least two CPU seconds. The [instruction estimates](byte-control-trace.json) come from separate DynamoRIO runs on those binaries. See the [x64 assembly study](../packed.md) for each change.

| Workload | PR #11 µs | New µs | CPU time change | PR #11 instructions | New instructions |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.1009 | 0.0672 | -33.4% | 1,948 | 1,393 |
| Sobel | 0.2895 | 0.2688 | -7.2% | 8,658 | 8,226 |
| Block SAD | 0.0464 | 0.0463 | -0.2% | 852 | 844 |
| NGINX hash | 1.0835 | 1.0827 | -0.1% | 44,404 | 44,403 |
| NGINX escape | 1.5082 | 1.4447 | -4.2% | 46,791 | 42,148 |

We [repeated both NGINX tasks](nginx-repeat.json) on the same binaries to check how stable the timing differences were. MAD is the median absolute deviation relative to the median. Both runs are shown.

| Workload | Run | PR #11 µs | MAD | New µs | MAD | CPU time change |
|---|---|---:|---:|---:|---:|---:|
| NGINX hash | First | 1.0835 | 0.2% | 1.0827 | 0.2% | -0.1% |
| NGINX hash | Repeat | 1.0824 | 0.4% | 1.0835 | 0.6% | +0.1% |
| NGINX escape | First | 1.5082 | 0.5% | 1.4447 | 0.3% | -4.2% |
| NGINX escape | Repeat | 1.5083 | 0.7% | 1.4399 | 0.3% | -4.5% |

## Windows AVX2 comparison

![Default and AVX2 timings on Windows](avx2.svg)

In a [second run](avx2.json), Clang and GCC used `-O3 -mavx2 -mbmi2`. FTFTLC and FTLC used the same executables as above. All four were timed again with the [same schedule](../avx2.py). FTFTLC still dispatched to AVX-512 VNNI for Q8. The next comparison enables both widths of VNNI for Clang and GCC. See the [x64 assembly study](../packed.md) for the differences between the loops.

### Median CPU time in µs

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **0.0683** | 0.2390 | 0.1964 | 0.2460 |
| Sobel | **0.2724** | 2.8998 | 2.8602 | 3.0470 |
| Block SAD | **0.0475** | 0.0479 | 0.1904 | 0.0477 |
| NGINX hash | **1.0902** | 2.9812 | 2.6231 | 2.7007 |
| NGINX escape | **1.4929** | 2.6561 | 2.7583 | 2.9964 |

### Median absolute deviation as a percentage of CPU time

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | 0.40 | 0.53 | **0.32** | 0.48 |
| Sobel | 0.26 | 0.41 | **0.24** | 0.55 |
| Block SAD | 0.36 | **0.26** | 0.31 | 0.38 |
| NGINX hash | **0.17** | 0.51 | 0.42 | 0.28 |
| NGINX escape | **0.22** | 0.34 | 0.78 | 0.27 |

### Estimated dynamic instructions

| Workload | FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|
| Q8 dot | **1,379** | 6,927 | 4,372 | 5,653 |
| Sobel | **8,230** | 112,438 | 102,153 | 104,257 |
| Block SAD | **841** | 1,491 | 4,381 | 1,111 |
| NGINX hash | **44,401** | 87,981 | 83,264 | 91,571 |
| NGINX escape | **42,148** | 119,542 | 119,538 | 131,690 |

## Windows Q8 instruction sets

An [additional run](q8-dispatch.json) on the same 256 blocks compares the default FTFTLC executable with the 256-bit AVX-VNNI and AVX2 paths. Clang and GCC could use both AVX-VNNI and AVX-512 VNNI in this run. The [controller](../q8_dispatch.py) uses the same warmup, sample duration and instruction counter as the standard run.

| Driver | Flags | CPU ns | MAD | Estimated instructions |
|---|---|---:|---:|---:|
| FTFTLC | `-O3` | 69.11 | 0.32% | 1,391 |
| FTFTLC | `-O3 -mno-avx512f` | 103.24 | 0.53% | 1,952 |
| FTFTLC | `-O3 -mno-avxvnni` | 137.02 | 0.31% | 2,968 |
| Clang | `-O3 -mavx2 -mbmi2 -mavxvnni -mavx512f -mavx512bw -mavx512vl -mavx512vnni` | 185.77 | 0.21% | 3,860 |
| GCC | `-O3 -mavx2 -mbmi2 -mavxvnni -mavx512f -mavx512bw -mavx512vl -mavx512vnni` | 247.53 | 0.48% | 6,165 |

## Windows compiler change

In a [separate two-process run](control.json), the pre-0.2 and 0.2 FTFTLC workers ran together on the same inputs. Each had three CPU seconds to warm up and ten intervals of at least two CPU seconds. These percentages compare only the paired run.

* Lookup went from 2.025 to 1.971 µs (-2.67% CPU time).
* Decimal went from 2.925 to 1.863 µs (-36.31% CPU time).

## Additional Windows inputs

These [0.2 sensitivity tests](https://github.com/mitgor/ftftlc/tree/v0.2.0/study/windows/results) are separate from the new 15-task run. The FTFTLC ten-task executable is byte-identical across the two studies. The Clang executable changed.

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
