# Compute measurements

Apple M4 Max · macOS-27.2.1-arm64-arm-64bit-Mach-O · `-O3`

## Median process CPU time per task (µs)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.3333 | 0.3422 | 1.5202 | 0.5269 | 0.4035 |
| Sobel | 3.9393 | 3.9368 | 14.3063 | 12.9839 | 12.8874 |
| Block SAD | 0.3059 | 0.4084 | 0.5883 | 0.6633 | 0.3906 |
| NGINX hash | 7.5523 | 7.5857 | 10.5277 | 12.8149 | 12.9110 |
| NGINX escape | 14.6251 | 14.7253 | 18.6717 | 14.8341 | 17.4866 |

## Median instructions per task

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 1,620 | 1,756 | 10,064 | 2,853 | 2,852 |
| Sobel | 31,067 | 31,068 | 101,336 | 101,303 | 93,203 |
| Block SAD | 1,732 | 2,143 | 3,431 | 4,139 | 2,019 |
| NGINX hash | 47,892 | 47,894 | 68,465 | 74,006 | 78,102 |
| NGINX escape | 91,345 | 91,347 | 124,281 | 99,521 | 132,125 |

## Median cycles per task

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 566 | 577 | 2,586 | 893 | 678 |
| Sobel | 6,735 | 6,742 | 24,501 | 22,138 | 22,101 |
| Block SAD | 538 | 718 | 1,036 | 1,162 | 681 |
| NGINX hash | 13,718 | 13,715 | 19,040 | 23,203 | 23,303 |
| NGINX escape | 25,149 | 25,142 | 32,033 | 25,379 | 29,884 |

## Median absolute deviation of CPU time (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 1.20 | 1.35 | 1.57 | 1.46 | 1.30 |
| Sobel | 2.92 | 4.39 | 3.97 | 4.13 | 4.36 |
| Block SAD | 4.27 | 3.70 | 3.86 | 3.47 | 3.10 |
| NGINX hash | 3.28 | 3.14 | 2.29 | 3.10 | 3.10 |
| NGINX escape | 4.80 | 3.91 | 4.63 | 4.87 | 4.06 |

## Instructions on performance cores (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 |
| Sobel | 3.8 | 3.7 | 3.8 | 3.7 | 3.8 |
| Block SAD | 5.7 | 7.0 | 7.1 | 5.4 | 6.2 |
| NGINX hash | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 |
| NGINX escape | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 |

## CPU time as a share of wall time (%)

| Workload | ftftlc | previous | ftlc | clang | gcc |
|---|---:|---:|---:|---:|---:|
| Q8 dot | 16.1 | 16.1 | 16.1 | 16.1 | 16.2 |
| Sobel | 17.6 | 17.6 | 17.6 | 17.6 | 17.5 |
| Block SAD | 22.9 | 22.9 | 22.9 | 22.9 | 22.8 |
| NGINX hash | 27.7 | 27.7 | 27.7 | 27.7 | 27.7 |
| NGINX escape | 23.0 | 22.9 | 22.9 | 22.9 | 22.9 |
