# NGINX on Windows · measured rates

[Method and reproduction](README.md) · [Raw histograms and executable hashes](run.json)

| File | Clients | Server | Requests/s | Rate MAD | CPU µs/request | p95 µs | Verified requests |
|---|---:|---|---:|---:|---:|---:|---:|
| 1 KiB | 1 | FTFTLC x64 | 19,994 | 0.17% | 49.02 | 69.5 | 474,940 |
| 1 KiB | 1 | FTLC x64 | 19,978 | 2.79% | 48.99 | 69.5 | 468,380 |
| 1 KiB | 1 | Stock x86 | 8,980 | 0.55% | 109.51 | 141.0 | 211,674 |
| 1 KiB | 8 | FTFTLC x64 | 14,503 | 7.84% | 62.46 | 764.5 | 361,435 |
| 1 KiB | 8 | FTLC x64 | 13,837 | 11.73% | 67.00 | 871.5 | 329,992 |
| 1 KiB | 8 | Stock x86 | 5,871 | 4.18% | 160.30 | 2280.0 | 158,112 |
| 64 KiB | 8 | FTFTLC x64 | 10,560 | 21.12% | 88.70 | 1197.5 | 278,055 |
| 64 KiB | 8 | FTLC x64 | 11,602 | 25.05% | 82.44 | 1041.5 | 288,855 |
| 64 KiB | 8 | Stock x86 | 5,185 | 16.51% | 180.13 | 2710.0 | 142,192 |

Rates, server CPU costs and p95 latencies are medians of six four-second trials. MAD is the median absolute deviation of the six rates divided by their median. Counts exclude warmup.
