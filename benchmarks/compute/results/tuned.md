# Compute measurements

Apple M4 Max · macOS-27.2.1-arm64-arm-64bit-Mach-O · `-O3`

## Median process CPU time per task (µs)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.1137 | 0.1241 | 0.5134 | 0.1183 | 0.1172 |
| Sobel | 1.2176 | 4.3319 | 4.3696 | 4.1251 | 4.0127 |
| Block SAD | 0.1291 | 0.1280 | 0.1799 | 0.2683 | 0.1353 |
| NGINX hash | 2.9090 | 3.9146 | 3.9196 | 3.3919 | 3.6945 |
| NGINX escape | 3.8034 | 3.8961 | 3.8802 | 4.1812 | 4.5047 |

## Median instructions per task

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 1,742 | 3,599 | 10,003 | 2,831 | 2,835 |
| Sobel | 30,922 | 100,775 | 100,778 | 100,793 | 92,709 |
| Block SAD | 2,128 | 2,128 | 3,409 | 4,114 | 2,005 |
| NGINX hash | 47,613 | 68,074 | 68,076 | 73,518 | 77,610 |
| NGINX escape | 90,740 | 123,511 | 123,511 | 98,924 | 131,409 |

## Median cycles per task

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 353 | 380 | 1,604 | 363 | 362 |
| Sobel | 3,540 | 12,479 | 12,596 | 11,870 | 11,596 |
| Block SAD | 397 | 399 | 565 | 836 | 424 |
| NGINX hash | 9,487 | 12,813 | 12,751 | 11,150 | 12,089 |
| NGINX escape | 13,164 | 13,383 | 13,361 | 14,479 | 15,445 |

## Median absolute deviation of CPU time (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.89 | 1.01 | 1.28 | 1.07 | 1.41 |
| Sobel | 1.83 | 2.72 | 1.98 | 2.48 | 1.40 |
| Block SAD | 2.26 | 2.72 | 2.60 | 1.89 | 2.51 |
| NGINX hash | 1.35 | 0.75 | 1.29 | 2.01 | 1.54 |
| NGINX escape | 1.27 | 1.81 | 1.59 | 1.09 | 1.35 |

## Instructions on performance cores (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 98.6 | 98.9 | 98.5 | 99.1 | 98.8 |
| Sobel | 90.2 | 90.9 | 91.2 | 90.2 | 90.6 |
| Block SAD | 95.6 | 95.4 | 95.9 | 94.2 | 95.4 |
| NGINX hash | 97.7 | 97.5 | 97.7 | 98.1 | 98.0 |
| NGINX escape | 99.6 | 99.6 | 99.6 | 99.5 | 99.5 |

## CPU time as a share of wall time (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 98.1 | 98.2 | 98.0 | 98.2 | 98.0 |
| Sobel | 79.7 | 79.8 | 80.5 | 80.1 | 80.1 |
| Block SAD | 91.0 | 90.8 | 90.9 | 91.1 | 91.0 |
| NGINX hash | 96.1 | 96.9 | 96.5 | 96.1 | 96.2 |
| NGINX escape | 98.8 | 98.7 | 98.7 | 98.7 | 98.8 |
