# NGINX 1.31.11 · x64 loopback

[Method and limitations](README.md) · [Chart](servers.svg)

## Windows 11

[First round](windows.json) · [Second round](windows-repeat.json)

| File | Clients | Server | Requests/s | Rate MAD | CPU µs/request | p95 µs | Verified requests |
|---|---:|---|---:|---:|---:|---:|---:|
| 1 KiB | 1 | FTFTLC | 19,540 | 1.56% | 50.00 | 72.5 | 892,089 |
| 1 KiB | 1 | FTLC | 19,385 | 2.61% | 50.17 | 76.0 | 895,400 |
| 1 KiB | 1 | Clang (Win32) | 14,220 | 2.07% | 69.19 | 98.0 | 662,383 |
| 1 KiB | 8 | FTFTLC | 19,303 | 18.56% | 50.93 | 553.0 | 868,563 |
| 1 KiB | 8 | FTLC | 19,383 | 17.71% | 50.67 | 506.0 | 896,639 |
| 1 KiB | 8 | Clang (Win32) | 12,767 | 27.57% | 74.60 | 955.5 | 623,720 |
| 64 KiB | 8 | FTFTLC | 15,696 | 1.53% | 63.35 | 569.5 | 700,062 |
| 64 KiB | 8 | FTLC | 15,661 | 2.12% | 63.85 | 550.5 | 701,383 |
| 64 KiB | 8 | Clang (Win32) | 12,315 | 1.36% | 81.03 | 1,117.5 | 554,618 |

## Ubuntu on WSL 2

[First round](wsl.json) · [Second round](wsl-repeat.json)

| File | Clients | Server | Requests/s | Rate MAD | CPU µs/request | p95 µs | Verified requests |
|---|---:|---|---:|---:|---:|---:|---:|
| 1 KiB | 1 | FTFTLC | 12,430 | 1.10% | 50.78 | 96.0 | 585,978 |
| 1 KiB | 1 | FTLC | 12,481 | 0.22% | 50.63 | 95.5 | 599,631 |
| 1 KiB | 1 | GCC (Linux) | 12,227 | 1.06% | 51.94 | 98.0 | 569,358 |
| 1 KiB | 8 | FTFTLC | 25,811 | 1.64% | 38.73 | 543.0 | 1,173,423 |
| 1 KiB | 8 | FTLC | 25,765 | 2.19% | 38.80 | 542.5 | 1,137,417 |
| 1 KiB | 8 | GCC (Linux) | 25,423 | 0.46% | 39.30 | 549.5 | 1,210,429 |
| 64 KiB | 8 | FTFTLC | 17,373 | 5.02% | 57.52 | 823.5 | 716,643 |
| 64 KiB | 8 | FTLC | 14,490 | 28.44% | 72.48 | 912.5 | 631,959 |
| 64 KiB | 8 | GCC (Linux) | 15,049 | 20.14% | 67.83 | 918.0 | 638,466 |

## Native Linux

[Raw data](xeon.json)

| File | Clients | Server | Requests/s | Rate MAD | CPU µs/request | p95 µs | Verified requests |
|---|---:|---|---:|---:|---:|---:|---:|
| 1 KiB | 1 | GCC (Xeon) | 21,733 | 1.77% | 40.80 | 56.0 | 517,566 |
| 1 KiB | 8 | GCC (Xeon) | 31,541 | 3.47% | 31.70 | 417.5 | 766,707 |
| 64 KiB | 8 | GCC (Xeon) | 15,350 | 2.77% | 65.14 | 881.0 | 369,149 |

Rate MAD is the median absolute deviation of the rates divided by their median. Rates, CPU costs and p95 latencies are medians over all 12 trials on the Ryzen or six on the Xeon. Counts exclude warmup. The Xeon is a separate machine.

## Throughput by round

Each rate is the median of six trials. The second round used the same binaries and reversed which operating system ran first. All trials contribute to the tables above.

| System | File | Clients | Server | Round 1 req/s | Round 2 req/s |
|---|---|---:|---|---:|---:|
| Windows 11 | 1 KiB | 1 | FTFTLC | 18,402 | 19,844 |
| Windows 11 | 1 KiB | 1 | FTLC | 18,063 | 19,698 |
| Windows 11 | 1 KiB | 1 | Clang (Win32) | 14,114 | 14,311 |
| Windows 11 | 1 KiB | 8 | FTFTLC | 13,129 | 22,689 |
| Windows 11 | 1 KiB | 8 | FTLC | 14,974 | 22,699 |
| Windows 11 | 1 KiB | 8 | Clang (Win32) | 9,961 | 16,286 |
| Windows 11 | 64 KiB | 8 | FTFTLC | 15,508 | 15,918 |
| Windows 11 | 64 KiB | 8 | FTLC | 15,447 | 15,980 |
| Windows 11 | 64 KiB | 8 | Clang (Win32) | 12,222 | 12,444 |
| Ubuntu on WSL 2 | 1 KiB | 1 | FTFTLC | 12,538 | 12,232 |
| Ubuntu on WSL 2 | 1 KiB | 1 | FTLC | 12,538 | 12,469 |
| Ubuntu on WSL 2 | 1 KiB | 1 | GCC (Linux) | 12,302 | 12,196 |
| Ubuntu on WSL 2 | 1 KiB | 8 | FTFTLC | 24,418 | 25,864 |
| Ubuntu on WSL 2 | 1 KiB | 8 | FTLC | 23,683 | 26,013 |
| Ubuntu on WSL 2 | 1 KiB | 8 | GCC (Linux) | 25,422 | 25,423 |
| Ubuntu on WSL 2 | 64 KiB | 8 | FTFTLC | 11,894 | 17,649 |
| Ubuntu on WSL 2 | 64 KiB | 8 | FTLC | 7,907 | 17,892 |
| Ubuntu on WSL 2 | 64 KiB | 8 | GCC (Linux) | 8,467 | 17,597 |
