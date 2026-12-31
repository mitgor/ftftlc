# Compute measurements

Apple M4 Max · macOS-27.2.1-arm64-arm-64bit-Mach-O · `-O3`

## Median process CPU time per task (µs)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.1347 | 0.5648 | 0.5583 | 0.1303 | 0.1282 |
| Sobel | 3.5071 | 3.4805 | 3.4721 | 3.2983 | 3.2403 |
| Block SAD | 0.1302 | 0.1851 | 0.1858 | 0.2712 | 0.1383 |
| NGINX hash | 3.9175 | 3.9709 | 3.9268 | 3.4227 | 3.7245 |
| NGINX escape | 4.7322 | 4.7260 | 4.6698 | 4.9720 | 5.3474 |

## Median instructions per task

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 3,599 | 10,004 | 10,003 | 2,831 | 2,835 |
| Sobel | 100,729 | 100,728 | 100,727 | 100,752 | 92,663 |
| Block SAD | 2,128 | 3,409 | 3,409 | 4,115 | 2,005 |
| NGINX hash | 68,068 | 68,076 | 68,070 | 73,512 | 77,609 |
| NGINX escape | 123,593 | 123,596 | 123,609 | 99,019 | 131,507 |

## Median cycles per task

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 394 | 1,643 | 1,638 | 379 | 374 |
| Sobel | 11,494 | 11,477 | 11,449 | 10,859 | 10,635 |
| Block SAD | 401 | 569 | 570 | 841 | 428 |
| NGINX hash | 12,764 | 12,848 | 12,761 | 11,148 | 12,072 |
| NGINX escape | 14,685 | 14,684 | 14,559 | 15,417 | 16,550 |

## Median absolute deviation of CPU time (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 1.22 | 0.79 | 0.65 | 0.49 | 0.50 |
| Sobel | 5.53 | 5.55 | 4.81 | 5.60 | 5.57 |
| Block SAD | 2.81 | 2.87 | 2.34 | 2.04 | 2.46 |
| NGINX hash | 5.53 | 4.85 | 6.03 | 6.11 | 5.18 |
| NGINX escape | 8.72 | 5.69 | 7.37 | 6.69 | 6.01 |

## Instructions on performance cores (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 95.9 | 95.1 | 95.3 | 96.7 | 95.7 |
| Sobel | 99.0 | 99.0 | 98.9 | 98.8 | 98.8 |
| Block SAD | 96.2 | 95.9 | 96.2 | 95.1 | 95.6 |
| NGINX hash | 97.9 | 97.4 | 97.5 | 98.2 | 98.2 |
| NGINX escape | 94.3 | 94.3 | 94.3 | 92.1 | 92.9 |

## CPU time as a share of wall time (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 68.6 | 69.0 | 69.1 | 69.0 | 68.6 |
| Sobel | 89.7 | 88.8 | 89.3 | 89.1 | 89.4 |
| Block SAD | 56.5 | 56.6 | 57.0 | 56.4 | 56.3 |
| NGINX hash | 89.7 | 89.4 | 89.5 | 89.7 | 89.8 |
| NGINX escape | 46.6 | 46.7 | 46.8 | 46.7 | 46.7 |
