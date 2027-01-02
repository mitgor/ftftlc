# Calibration measurements

Calibration ran separately after the standard suite. [Raw files](raw) include the full profiles and samples. The profile flags in the standard suite use automatic detection only.

## Cache sensitivity

Each row describes a different working set. Random access follows a single dependent chain with one link per cache line. Sequential access sums all 32-bit words. Each figure is the median of three wall-clock measurements. The scan rate counts logical bytes read, including cache hits. Processor placement, address translation and prefetching also affect these measurements.

| KiB | Apple ns/hop | Windows ns/hop | Apple scan GB/s | Windows scan GB/s |
|---:|---:|---:|---:|---:|
| 4 | 1.53 | 0.89 | 103.24 | 238.14 |
| 8 | 1.53 | 0.89 | 95.06 | 242.10 |
| 16 | 1.53 | 0.89 | 89.00 | 207.25 |
| 32 | 1.53 | 0.89 | 86.26 | 191.41 |
| 64 | 1.53 | 2.69 | 85.16 | 184.77 |
| 128 | 1.59 | 2.66 | 84.10 | 183.16 |
| 256 | 10.09 | 2.68 | 74.57 | 181.77 |
| 512 | 9.53 | 2.66 | 78.95 | 180.79 |
| 1,024 | 9.65 | 2.80 | 79.14 | 179.63 |
| 2,048 | 9.66 | 7.91 | 79.14 | 166.28 |
| 4,096 | 11.49 | 8.95 | 77.14 | 154.42 |
| 8,192 | 23.57 | 9.51 | 76.09 | 153.99 |
| 16,384 | 36.65 | 9.83 | 67.51 | 151.28 |
| 32,768 | 95.46 | 37.73 | 40.28 | 78.03 |
| 65,536 | 109.58 | 83.59 | 56.49 | 60.75 |
| 131,072 | 117.43 | 95.59 | 63.49 | 58.20 |
| 262,144 | 119.28 | 101.90 | 71.15 | 55.12 |

## Candidate selection

Relative time is the geometric mean across three input lengths of each candidate’s median time divided by the automatic median. Each length has five measurements. A candidate must lower the geometric mean by more than 3% to replace the automatic setting. The tree search runs with the selected probe setting.

| CPU | Setting | Candidate | Relative time | Decision |
|---|---|---:|---:|---|
| Apple M4 Max | `probe_group` | Automatic | 1.0000 |  |
| Apple M4 Max | `probe_group` | 64 | 0.9878 |  |
| Apple M4 Max | `probe_group` | 128 | 0.9308 |  |
| Apple M4 Max | `probe_group` | 256 | 0.9063 | Selected |
| Ryzen 9 9950X3D | `probe_group` | Automatic | 1.0000 | Selected |
| Ryzen 9 9950X3D | `probe_group` | 16 | 1.0185 |  |
| Ryzen 9 9950X3D | `probe_group` | 64 | 0.9994 |  |
| Ryzen 9 9950X3D | `tree_nodes` | Automatic | 1.0000 | Selected |
| Ryzen 9 9950X3D | `tree_nodes` | 1024 | 1.6232 |  |
| Ryzen 9 9950X3D | `tree_nodes` | 1536 | 1.1649 |  |
| Ryzen 9 9950X3D | `tree_nodes` | 2048 | 0.9793 |  |
