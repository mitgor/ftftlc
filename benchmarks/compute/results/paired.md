# Compute measurements

Apple M4 Max · macOS-27.2.1-arm64-arm-64bit-Mach-O · `-O3`

## Median process CPU time per task (µs)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.1256 | 0.1249 | 0.5630 | 0.1312 | 0.1288 |
| Sobel | 1.1008 | 1.0975 | 3.9552 | 3.7302 | 3.6561 |
| Block SAD | 0.1184 | 0.1265 | 0.1789 | 0.2672 | 0.1354 |
| NGINX hash | 3.1867 | 3.1787 | 4.2965 | 3.8001 | 4.0886 |
| NGINX escape | 4.8947 | 4.8249 | 4.9933 | 5.3799 | 5.7560 |

## Median instructions per task

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 1,689 | 1,742 | 10,005 | 2,831 | 2,835 |
| Sobel | 30,906 | 30,908 | 100,731 | 100,754 | 92,664 |
| Block SAD | 1,722 | 2,127 | 3,407 | 4,111 | 2,004 |
| NGINX hash | 47,609 | 47,609 | 68,068 | 73,514 | 77,607 |
| NGINX escape | 90,790 | 90,793 | 123,560 | 98,972 | 131,464 |

## Median cycles per task

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 367 | 366 | 1,648 | 382 | 377 |
| Sobel | 3,195 | 3,199 | 11,474 | 10,849 | 10,590 |
| Block SAD | 362 | 386 | 548 | 821 | 414 |
| NGINX hash | 9,626 | 9,649 | 12,997 | 11,494 | 12,373 |
| NGINX escape | 14,289 | 14,133 | 14,638 | 15,639 | 16,837 |

## Median absolute deviation of CPU time (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 1.69 | 1.22 | 0.83 | 2.14 | 1.22 |
| Sobel | 1.66 | 1.88 | 1.80 | 2.15 | 1.39 |
| Block SAD | 1.66 | 2.36 | 2.22 | 2.03 | 2.27 |
| NGINX hash | 1.90 | 2.67 | 1.99 | 3.85 | 4.40 |
| NGINX escape | 2.52 | 2.37 | 3.42 | 2.21 | 3.24 |

## Instructions on performance cores (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 93.9 | 94.0 | 94.4 | 95.9 | 95.0 |
| Sobel | 99.0 | 99.1 | 99.2 | 99.0 | 99.1 |
| Block SAD | 98.9 | 99.1 | 99.1 | 99.1 | 98.9 |
| NGINX hash | 94.1 | 93.8 | 93.9 | 95.6 | 95.5 |
| NGINX escape | 90.8 | 91.2 | 92.6 | 89.8 | 90.9 |

## CPU time as a share of wall time (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 96.1 | 96.0 | 96.4 | 96.2 | 96.2 |
| Sobel | 98.7 | 98.7 | 98.7 | 98.7 | 98.7 |
| Block SAD | 98.9 | 98.9 | 99.0 | 99.1 | 98.9 |
| NGINX hash | 90.3 | 90.0 | 90.3 | 90.4 | 90.4 |
| NGINX escape | 82.1 | 81.0 | 81.8 | 81.8 | 80.9 |
