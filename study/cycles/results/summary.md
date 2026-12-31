# CPU time and cycles per task

[How to read these numbers](../README.md) · [Full data including elapsed time and variability](native.csv) · [Apple samples](apple.json) · [Windows samples](windows.json) · [Windows instruction traces](trace.json)

Each cell gives **CPU µs / cycles** at `-O3`. Windows reports OS cycle units, which cannot establish hardware CPI. The last column gives the change in CPU time relative to the prior FTFTLC ([8296fde](https://github.com/mitgor/ftftlc/commit/8296fdea08c0977ee8e0e023dc547236d0ac611e)). Negative is faster. Small differences can reflect scheduling, frequency and measurement noise.

## Apple M4 Max

![Apple M4 Max CPU time and Apple process cycles](./apple.svg)

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | CPU change |
|---|---:|---:|---:|---:|---:|---:|
| Fluid | 15.076 / 45,564 | 22.522 / 67,909 | 22.226 / 67,052 | 18.916 / 56,810 | 18.538 / 55,892 | -33.1% |
| Varints | 3.843 / 11,877 | 4.603 / 14,262 | 6.418 / 19,736 | 4.467 / 13,849 | 5.158 / 15,884 | -16.5% |
| Heapsort | 13.741 / 41,754 | 13.735 / 41,648 | 13.725 / 41,560 | 15.382 / 47,102 | 16.532 / 50,645 | +0.0% |
| Decimal | 5.716 / 18,589 | 5.702 / 18,534 | 5.756 / 18,533 | 7.016 / 22,652 | 7.648 / 24,670 | +0.3% |
| Histogram | 3.248 / 10,196 | 3.259 / 10,238 | 3.888 / 12,203 | 3.596 / 11,313 | 3.688 / 11,593 | -0.3% |
| FIR | 1.915 / 5,720 | 1.911 / 5,731 | 12.073 / 36,113 | 2.371 / 7,109 | 9.771 / 29,105 | +0.2% |
| Gzip | 68.884 / 222,904 | 69.058 / 223,291 | 187.084 / 606,599 | 165.748 / 539,375 | 155.746 / 505,252 | -0.3% |
| Composite | 0.922 / 2,906 | 0.928 / 2,918 | 3.720 / 11,694 | 1.210 / 3,821 | 3.638 / 11,439 | -0.7% |
| JSON scan | 13.144 / 42,222 | 13.231 / 42,492 | 14.027 / 44,988 | 13.399 / 42,998 | 16.009 / 51,386 | -0.7% |
| Lookup | 4.493 / 14,132 | 4.535 / 14,313 | 4.552 / 14,344 | 4.328 / 13,644 | 5.250 / 16,521 | -0.9% |

### Dynamic instructions per task

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Fluid | 310,211 | 415,630 | 415,600 | 341,426 | 337,314 |
| Varints | 54,557 | 80,928 | 102,772 | 103,822 | 108,041 |
| Heapsort | 176,344 | 176,354 | 176,364 | 169,480 | 206,976 |
| Decimal | 92,684 | 92,682 | 92,671 | 145,915 | 147,971 |
| Histogram | 69,555 | 69,560 | 82,197 | 82,129 | 90,328 |
| FIR | 26,870 | 26,876 | 249,191 | 37,845 | 232,803 |
| Gzip | 687,332 | 687,206 | 1,544,464 | 1,770,102 | 1,662,799 |
| Composite | 14,911 | 14,912 | 67,670 | 19,004 | 67,664 |
| JSON scan | 154,753 | 154,762 | 184,280 | 247,412 | 212,137 |
| Lookup | 67,086 | 67,102 | 67,098 | 64,867 | 73,801 |

### Input sensitivity

Separate [diagnostic runs](apple-extra.json) using the same executables. Values are median CPU µs per call.

| Input | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| varints-shuffled | 5.987 | 6.343 | 7.551 | 6.001 | 6.211 |
| varints-grouped | 3.296 | 3.986 | 4.790 | 3.905 | 4.527 |

## Ryzen 9 9950X3D

![Ryzen 9 9950X3D CPU time and Windows process cycle units](./windows.svg)

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC | CPU change |
|---|---:|---:|---:|---:|---:|---:|
| Fluid | 18.541 / 79,655 | 18.594 / 79,820 | 18.636 / 80,037 | 20.680 / 89,028 | 19.229 / 82,537 | -0.3% |
| Varints | 2.129 / 9,143 | 2.209 / 9,481 | 4.117 / 17,637 | 3.328 / 14,268 | 5.190 / 22,229 | -3.6% |
| Heapsort | 11.264 / 48,451 | 15.631 / 67,085 | 15.680 / 67,178 | 11.063 / 47,412 | 4.807 / 20,609 | -27.9% |
| Decimal | 2.964 / 12,745 | 2.975 / 12,758 | 6.233 / 26,721 | 4.962 / 21,271 | 5.683 / 24,392 | -0.4% |
| Histogram | 3.057 / 13,138 | 3.058 / 13,158 | 3.069 / 13,179 | 2.580 / 11,085 | 2.588 / 11,091 | -0.0% |
| FIR | 8.988 / 38,559 | 9.022 / 38,562 | 9.002 / 38,636 | 6.338 / 27,239 | 11.071 / 47,518 | -0.4% |
| Gzip | 116.425 / 499,180 | 116.489 / 499,005 | 129.993 / 558,728 | 119.578 / 512,934 | 106.307 / 456,159 | -0.1% |
| Composite | 0.686 / 2,947 | 0.685 / 2,949 | 3.892 / 16,708 | 1.476 / 6,338 | 3.719 / 15,944 | +0.1% |
| JSON scan | 7.996 / 34,355 | 8.141 / 34,951 | 9.759 / 41,883 | 7.329 / 31,481 | 7.135 / 30,535 | -1.8% |
| Lookup | 2.596 / 11,133 | 2.604 / 11,141 | 2.590 / 11,129 | 2.362 / 10,134 | 2.531 / 10,859 | -0.3% |

### Dynamic instructions per task

| Workload | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| Fluid | 420,269 | 420,273 | 420,272 | 513,665 | 439,029 |
| Varints | 73,137 | 92,221 | 135,795 | 154,525 | 151,456 |
| Heapsort | 192,714 | 192,702 | 192,707 | 199,113 | 197,439 |
| Decimal | 92,574 | 92,568 | 172,020 | 187,981 | 169,978 |
| Histogram | 69,686 | 69,688 | 69,687 | 57,460 | 57,463 |
| FIR | 285,618 | 285,621 | 285,620 | 174,541 | 383,549 |
| Gzip | 1,718,677 | 1,718,676 | 2,372,642 | 2,154,773 | 2,148,494 |
| Composite | 16,446 | 16,449 | 100,377 | 34,889 | 94,245 |
| JSON scan | 180,030 | 180,026 | 301,196 | 309,227 | 266,234 |
| Lookup | 81,979 | 81,984 | 81,984 | 72,270 | 81,127 |

### Input sensitivity

Separate [diagnostic runs](windows-extra.json) using the same executables. Values are median CPU µs per call.

| Input | FTFTLC | Prior FTFTLC | FTLC | Clang | GCC |
|---|---:|---:|---:|---:|---:|
| varints-shuffled | 1.982 | 2.058 | 4.070 | 3.221 | 5.051 |
| varints-grouped | 1.983 | 2.263 | 4.027 | 3.246 | 4.751 |
| heap-1024 | 11.272 | 15.682 | 15.645 | 11.192 | 4.831 |
| heap-4096 | 58.058 | 73.224 | 72.841 | 53.970 | 115.798 |
