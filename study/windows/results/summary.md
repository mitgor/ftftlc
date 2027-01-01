# Four compilers on two native hosts

[Windows study](../README.md) · [Apple lookup and decimal](../../apple_probe/README.md) · [Apple heapsort, JSON and gzip](../../apple_scan/README.md) · [CSV with variability and wall time](native.csv) · [Windows samples](windows.json) · [Apple samples](../../apple_groups/run.json) · [Windows instruction traces](trace.json)

All four compilers ran the same 15 workloads at plain `-O3` on a Ryzen 9 9950X3D with [this Windows x64 build](https://github.com/mitgor/ftftlc/commit/e5eddba03a0725f9ae9169731d296b70f5badff6). One executable covers the original ten tasks. Two more cover the five C and C++ kernels. The [assembly study](../blend.md) explains the [separate comparison with PR #19](#windows-compositing-and-lookup). FTFTLC and FTLC require AVX2 and BMI2. Clang and GCC use their default targets. See the earlier [Zen 5](#windows-zen-5-comparison) and [Q8](#windows-q8-instruction-sets) runs for other flags.

The Mac results use the [Apple ARM64 update](https://github.com/mitgor/ftftlc/commit/5c5f9e661c66ccddd4cb6c652c719c810c2bc8a9). All 15 Apple tasks ran alongside the PR #18 compiler. Each sample accumulated at least two CPU seconds from batches with at least 99% of instructions on performance cores. The [Apple study](../../apple_groups/README.md) includes the raw batches, timing including migrations, and the control build.

[Windows compute samples](compute.json) · [Windows compute traces](compute-trace.json) · [Final Windows rebuild](rebuild.json) · [Apple comparisons and raw batches](../../apple_groups/results.md) · [Final Apple rebuild](../../apple_groups/rebuild.json)

The [0.4.0 Windows smoke build](release.json) reproduces all three timed FTFTLC executables after integrating the ARM64 changes. The [macOS release build](release-macos.json) matches the native and C workers from the Apple study and the C++ worker from the [later Q8 scheduling change](https://github.com/mitgor/ftftlc/commit/5fef5f6). Mac tables retain the original four-compiler comparison. Smoke timings are excluded.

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
| Heapsort | **8.973** | 9.677 | 11.209 | 11.502 |
| FIR | **1.474** | 9.676 | 1.838 | 7.638 |
| Fluid | **15.011** | 22.433 | 18.960 | 18.779 |
| JSON scan | **3.191** | 11.296 | 10.980 | 12.962 |
| Lookup | **2.580** | 3.504 | 3.324 | 4.064 |
| Decimal | **2.294** | 4.797 | 5.869 | 6.383 |
| Histogram | **2.749** | 3.288 | 3.054 | 3.161 |
| Gzip | **49.738** | 147.268 | 130.252 | 119.884 |
| Composite | **0.363** | 2.877 | 0.956 | 2.813 |
| Varints | **2.891** | 4.830 | 3.331 | 3.751 |
| Q8 dot | **0.0984** | 0.4542 | 0.1027 | 0.1025 |
| Sobel | **0.6891** | 4.4099 | 4.1500 | 4.0778 |
| Block SAD | **0.1393** | 0.2132 | 0.3199 | 0.1618 |
| NGINX hash | **1.9642** | 4.8484 | 4.1953 | 4.5448 |
| NGINX escape | **1.1608** | 4.8571 | 5.2828 | 5.6394 |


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
| Heapsort | **168,881** | 175,971 | 169,075 | 206,493 |
| FIR | **26,835** | 248,952 | 37,800 | 232,619 |
| Fluid | **309,979** | 415,269 | 341,164 | 337,023 |
| JSON scan | **51,695** | 184,104 | 247,266 | 211,957 |
| Lookup | **51,351** | 66,993 | 64,776 | 73,676 |
| Decimal | **67,643** | 92,606 | 145,839 | 147,890 |
| Histogram | **69,503** | 82,145 | 82,061 | 90,258 |
| Gzip | **654,097** | 1,541,941 | 1,767,600 | 1,660,690 |
| Composite | **7,231** | 67,626 | 18,988 | 67,619 |
| Varints | **54,437** | 102,578 | 103,686 | 107,881 |
| Q8 dot | **1,273** | 10,000 | 2,831 | 2,835 |
| Sobel | **10,513** | 100,748 | 100,769 | 92,681 |
| Block SAD | **1,719** | 3,407 | 4,112 | 2,004 |
| NGINX hash | **42,663** | 68,069 | 73,515 | 77,611 |
| NGINX escape | **17,666** | 123,528 | 98,944 | 131,427 |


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
| Heapsort | **35,207** | 37,971 | 44,061 | 45,195 |
| FIR | **5,451** | 34,912 | 6,808 | 28,127 |
| Fluid | **40,738** | 60,823 | 51,476 | 51,000 |
| JSON scan | **12,543** | 44,176 | 42,895 | 50,981 |
| Lookup | **9,994** | 13,682 | 12,962 | 15,900 |
| Decimal | **8,620** | 18,130 | 22,210 | 24,187 |
| Histogram | **10,078** | 12,054 | 11,131 | 11,414 |
| Gzip | **195,804** | 579,429 | 512,624 | 471,942 |
| Composite | **1,420** | 11,232 | 3,736 | 10,962 |
| Varints | **11,262** | 18,724 | 12,880 | 14,567 |
| Q8 dot | **346** | 1,597 | 361 | 360 |
| Sobel | **1,780** | 11,404 | 10,727 | 10,530 |
| Block SAD | **358** | 547 | 821 | 415 |
| NGINX hash | **5,113** | 12,617 | 10,932 | 11,824 |
| NGINX escape | **3,167** | 13,244 | 14,439 | 15,417 |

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

The PR #18 and new FTFTLC workers ran on the same fixtures with FTLC, Clang and GCC. Negative changes indicate lower CPU time. The [Apple report](../../apple_groups/results.md) includes all batches, even those with core migrations. The five processes ran concurrently, so CPU frequency and shared resources can affect the measurements.

| Workload | PR #18 µs | New µs | Change | PR #18 cycles | New cycles | PR #18 instructions | New instructions |
|---|---:|---:|---:|---:|---:|---:|---:|
| Heapsort | 9.0264 | 8.9733 | -0.59% | 35,338 | 35,207 | 168,880 | 168,881 |
| FIR | 1.4702 | 1.4742 | +0.28% | 5,453 | 5,451 | 26,835 | 26,835 |
| Fluid | 15.0049 | 15.0105 | +0.04% | 40,743 | 40,738 | 309,987 | 309,979 |
| JSON scan | 3.1872 | 3.1905 | +0.11% | 12,570 | 12,543 | 51,694 | 51,695 |
| Lookup | 2.9547 | 2.5798 | -12.69% | 11,560 | 9,994 | 54,843 | 51,351 |
| Decimal | 2.2920 | 2.2939 | +0.08% | 8,591 | 8,620 | 67,643 | 67,643 |
| Histogram | 2.7666 | 2.7491 | -0.63% | 10,075 | 10,078 | 69,503 | 69,503 |
| Gzip | 49.7511 | 49.7379 | -0.03% | 195,723 | 195,804 | 654,078 | 654,097 |
| Composite | 0.3640 | 0.3629 | -0.29% | 1,420 | 1,420 | 9,275 | 7,231 |
| Varints | 2.8558 | 2.8909 | +1.23% | 11,008 | 11,262 | 54,438 | 54,437 |
| Q8 dot | 0.0984 | 0.0984 | -0.01% | 346 | 346 | 1,273 | 1,273 |
| Sobel | 0.6892 | 0.6891 | -0.00% | 1,779 | 1,780 | 10,512 | 10,513 |
| Block SAD | 0.1394 | 0.1393 | -0.09% | 358 | 358 | 1,719 | 1,719 |
| NGINX hash | 1.9460 | 1.9642 | +0.94% | 5,059 | 5,113 | 42,664 | 42,663 |
| NGINX escape | 1.1620 | 1.1608 | -0.10% | 3,167 | 3,167 | 17,666 | 17,666 |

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
