# Native compilation results

[Method and flags](README.md) · [CSV](native.csv) · [Raw samples](raw) · [Calibration](calibration.md)

The table gives the geometric mean of each comparison build’s median divided by locked FTFTLC’s median. A ratio above 1 favors the locked build. The last column counts outright wins against all three other compilers, excluding default FTFTLC.

| Host | Metric | vs default FTFTLC | vs FTLC 0.6.2 | vs Clang | vs GCC | Wins |
|---|---|---:|---:|---:|---:|---:|
| Apple M4 Max | Process CPU time (µs) | 1.001× | 2.614× | 2.034× | 2.403× | 15/15 |
| Apple M4 Max | Instructions per call | 1.000× | 2.818× | 2.280× | 2.761× | 15/15 |
| Ryzen 9 9950X3D | Process CPU time (µs) | 1.001× | 3.694× | 2.196× | 3.048× | 13/15 |
| Ryzen 9 9950X3D | Instructions per call | 0.998× | 4.086× | 2.145× | 3.783× | 13/15 |

![Change versus default](comparison.svg)

## Executable sizes

File sizes in bytes include runtime, headers, alignment and all kernels in the worker.

| Host | Worker | Default | Locked | Change |
|---|---|---:|---:|---:|
| Apple M4 Max | native | 166,512 | 249,072 | +82,560 |
| Apple M4 Max | c | 83,952 | 83,952 | +0 |
| Apple M4 Max | cpp | 67,440 | 67,440 | +0 |
| Ryzen 9 9950X3D | native | 91,648 | 91,648 | +0 |
| Ryzen 9 9950X3D | c | 65,024 | 64,000 | -1,024 |
| Ryzen 9 9950X3D | cpp | 58,880 | 57,344 | -1,536 |

## Apple M4 Max

Bold marks the lowest unrounded result. The change column compares the locked build to default FTFTLC. Negative values mean a reduction.

### Process CPU time (µs)

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 2.3220 | **2.3158** | 4.9373 | 5.9714 | 6.4861 | -0.27% |
| Histogram | **2.8387** | 2.8437 | 3.3986 | 3.1473 | 3.2429 | +0.17% |
| FIR | 1.5948 | **1.5812** | 10.3121 | 1.9855 | 8.2341 | -0.85% |
| Heapsort | 8.9001 | **8.8943** | 10.0276 | 11.5027 | 11.7747 | -0.07% |
| Gzip | **58.1009** | 58.4246 | 157.7375 | 141.2391 | 130.4969 | +0.56% |
| Alpha blend | 0.4166 | **0.4161** | 3.0485 | 1.0919 | 3.2280 | -0.12% |
| JSON scan | **3.3563** | 3.3631 | 11.9762 | 11.6244 | 13.7813 | +0.20% |
| Varints | **3.2554** | 3.2896 | 5.5482 | 3.8272 | 4.3850 | +1.05% |
| Lookup | 1.8425 | **1.7818** | 4.0588 | 3.8632 | 4.7353 | -3.29% |
| Fluid dynamics | **11.9485** | 11.9507 | 17.8506 | 15.1017 | 14.9734 | +0.02% |
| Q8 dot | **0.1119** | 0.1119 | 0.2724 | 0.1171 | 0.1168 | +0.01% |
| Sobel | **0.6498** | 0.6500 | 4.4026 | 3.9244 | 3.8478 | +0.03% |
| Block SAD | **0.1165** | 0.1165 | 0.1786 | 0.2676 | 0.1349 | +0.00% |
| NGINX hash | **1.8124** | 1.8261 | 4.1742 | 3.6060 | 3.9023 | +0.75% |
| NGINX escape | **1.1859** | 1.1865 | 4.9293 | 5.3970 | 5.7491 | +0.05% |

### Instructions per call

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | 67,642 | **67,642** | 92,603 | 145,837 | 147,888 | -0.00% |
| Histogram | **69,521** | 69,521 | 82,142 | 82,060 | 90,256 | +0.00% |
| FIR | 26,835 | **26,835** | 248,951 | 37,800 | 232,619 | -0.00% |
| Heapsort | **150,515** | 150,516 | 175,779 | 169,074 | 206,489 | +0.00% |
| Gzip | **777,949** | 777,950 | 1,496,822 | 1,767,771 | 1,660,873 | +0.00% |
| Alpha blend | 6,110 | **6,110** | 67,624 | 18,988 | 67,618 | -0.00% |
| JSON scan | 51,693 | **51,693** | 180,823 | 247,262 | 211,945 | -0.00% |
| Varints | 54,447 | **54,447** | 102,594 | 103,697 | 107,898 | -0.00% |
| Lookup | **41,602** | 41,718 | 66,995 | 64,778 | 73,679 | +0.28% |
| Fluid dynamics | **309,898** | 309,899 | 415,143 | 341,060 | 336,920 | +0.00% |
| Q8 dot | 1,289 | **1,289** | 6,163 | 2,831 | 2,835 | -0.00% |
| Sobel | 10,509 | **10,509** | 112,086 | 100,757 | 92,669 | -0.00% |
| Block SAD | **1,583** | 1,583 | 3,409 | 4,111 | 2,004 | +0.00% |
| NGINX hash | 42,659 | **42,659** | 68,058 | 73,502 | 77,597 | -0.00% |
| NGINX escape | **17,667** | 17,667 | 107,150 | 98,951 | 131,436 | +0.00% |

## Ryzen 9 9950X3D

Bold marks the lowest unrounded result. The change column compares the locked build to default FTFTLC. Negative values mean a reduction.

### Process CPU time (µs)

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | **1.9059** | 1.9109 | 6.3076 | 2.1577 | 5.0394 | +0.26% |
| Histogram | **2.2247** | 2.2266 | 2.6683 | 2.2653 | 2.5852 | +0.09% |
| FIR | 1.3055 | 1.3071 | 9.0666 | **1.2096** | 7.1507 | +0.13% |
| Heapsort | **3.8988** | 3.9099 | 16.2228 | 11.0935 | 4.8308 | +0.28% |
| Gzip | **71.2683** | 71.4493 | 129.5840 | 114.6727 | 97.8258 | +0.25% |
| Alpha blend | **0.0998** | 0.1000 | 4.0295 | 0.1900 | 3.8997 | +0.19% |
| JSON scan | **2.9282** | 2.9461 | 10.3261 | 7.9193 | 7.1666 | +0.61% |
| Varints | 2.1447 | 2.1172 | 3.5900 | **1.8533** | 3.7839 | -1.28% |
| Lookup | 1.3553 | **1.3546** | 2.6170 | 2.2879 | 2.5770 | -0.05% |
| Fluid dynamics | **13.5387** | 13.5399 | 18.6164 | 15.2129 | 14.7780 | +0.01% |
| Q8 dot | 0.0548 | **0.0544** | 0.2452 | 0.1879 | 0.2508 | -0.61% |
| Sobel | 0.2051 | **0.2010** | 2.9874 | 2.9409 | 3.0138 | -1.98% |
| Block SAD | 0.0250 | **0.0248** | 0.0490 | 0.0973 | 0.0317 | -0.71% |
| NGINX hash | **1.0967** | 1.1018 | 2.9600 | 2.6406 | 2.7674 | +0.47% |
| NGINX escape | **0.3908** | 0.3917 | 2.7316 | 2.6829 | 3.2349 | +0.23% |

### Instructions per call

| Workload | Default | Locked | FTLC 0.6.2 | Clang | GCC | Change |
|---|---:|---:|---:|---:|---:|---:|
| Decimal | **65,573** | 65,574 | 172,017 | 72,221 | 169,978 | +0.00% |
| Histogram | **35,898** | 35,900 | 57,401 | 39,984 | 57,463 | +0.01% |
| FIR | 20,848 | 20,838 | 277,455 | **9,513** | 240,763 | -0.05% |
| Heapsort | **143,533** | 143,535 | 200,828 | 198,141 | 196,227 | +0.00% |
| Gzip | 1,359,606 | **1,359,605** | 2,321,441 | 1,708,046 | 2,008,479 | -0.00% |
| Alpha blend | 2,164 | **2,161** | 94,233 | 4,418 | 94,245 | -0.16% |
| JSON scan | 57,559 | **57,557** | 301,193 | 262,747 | 266,234 | -0.00% |
| Varints | 70,061 | **70,060** | 135,794 | 72,747 | 144,189 | -0.00% |
| Lookup | 50,874 | **50,870** | 79,931 | 68,921 | 81,127 | -0.01% |
| Fluid dynamics | 354,992 | 354,991 | 420,269 | 370,670 | **342,770** | -0.00% |
| Q8 dot | 1,225 | **1,218** | 6,673 | 3,356 | 6,165 | -0.53% |
| Sobel | 5,510 | **5,312** | 108,610 | 100,620 | 104,257 | -3.59% |
| Block SAD | **474** | 487 | 1,453 | 1,811 | 791 | +2.67% |
| NGINX hash | **44,397** | 44,404 | 87,462 | 87,181 | 92,079 | +0.02% |
| NGINX escape | **5,600** | 5,853 | 119,542 | 108,315 | 131,686 | +4.51% |
