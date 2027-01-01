# Independent Stream1090 replay on Raspberry Pi 5

The optimized build used **15.2% less median process CPU** than the installed
library across 100 windows (100.050 seconds of unique RF). Every
one of the **2,466 ordered events** matched exactly. There were no missing,
extra, reordered, changed or retimed records.

| Capture period in 2026 | Windows | Empty | Events | Installed, ms | Optimized, ms | CPU saved |
|---|---:|---:|---:|---:|---:|---:|
| November–December | 68 | 19 | 197 | 104.758 | 88.834 | 15.2% |
| October 25–26 | 32 | 0 | 2,269 | 105.353 | 89.389 | 15.2% |
| Combined | 100 | 19 | 2,466 | 105.043 | 89.121 | 15.2% |

Each timing column is the median CPU cost per 1.0005-second window. Across
300 measured calls per build, the middle 50% was 104.417–105.760 ms for
the installed library and 88.514–89.780 ms for FTFTLC. The difference
between medians was 15.922 ms. FTFTLC was faster on 100 of 100
per-window comparisons. The [aggregate data](independent.json) also includes
the paired savings distribution and peak memory use.

All 400 processes in the completed batches exited successfully. In the
separate all-pass check, all 9,864 record comparisons matched across
warmups and measured calls. That count includes repeated events.

## How the windows were selected

The executable was frozen before selection. No compiler or decoder parameters
changed during validation. Each file contained 2,401,200 complex UC8 samples at
2.4 MS/s. All 100 files had distinct SHA-256 digests, with no matches against
the [six tuning clips](dispatch.md). Sample intervals were also checked for
overlap within each receiver epoch.

* **November and December.** I checked the RF and segment-index digests in 121
  offload archives. A continuous run required the same epoch and burst,
  contiguous sample numbers and contiguous file offsets. All 68 complete
  windows from these runs were used, spanning 45 UTC dates. No window crossed
  a gap, and short tails were skipped.
* **October 25–26.** Some of the later captures were quiet. To exercise more
  decoded records, I added a separate sample of 32 pre-existing evaluation
  windows from two earlier dates. The archive had 495 uniform-time and 120
  far-traffic windows. Within each group, I sorted by capture time and took
  the midpoint of each of 16 equal-sized index intervals, rounding down.
  Both compressed and uncompressed hashes were verified. Selection used
  archive labels and time, with no filtering on decoder output.

The combined result weights each window equally. Neither cohort is a random
sample of all receiver traffic. The comparison tests agreement with the
installed decoder. It cannot establish absolute decoding accuracy, coverage,
live latency or whole-receiver CPU use.

## Benchmark and output checks

The reference harness linked a temporary copy of the Pi's installed
incremental library. The candidate was the exact executable from the
[dispatch trial](dispatch.md), built with `-O3 -mcpu=rpi5 -flane-masks`.
The harness reset state between windows and fed 48,000 samples at a time,
then the 1,200-sample remainder and the finish call. Each build ran first
on 50 windows. Each process made a warmup call followed by three measured
calls using the process CPU clock. Quartiles use inclusive interpolation.
Per-window comparisons use the median of those three calls.

The timed executables emitted only the final call's records. Separate
instrumented builds emitted counts and records on all four calls, including
warmup, in the opposite build order. Their times are excluded from the
benchmark. The Pi compared the complete byte streams. A second check on the
Mac verified file hashes, exit status, counts, record order, signed 64-bit
12 MHz timestamps and all 14 payload bytes. Empty outputs had to agree, too.
Event totals count each reference window once.

| Artifact | SHA-256 |
|---|---|
| Installed library | `487f86bd99bda19b4434b82ab12866af5d8ef64cd3556f1b19a618f9310db981` |
| Optimized executable | `e88926009f46f8a7823f759288e0f7a79761a39b13737f4d99b8fe0294b1b6bb` |
| Optimized all-pass executable | `0e4fa3f58a407a4550b78d144cc278130260677d59aefa6795035d410bd0a4d6` |

## Receiver isolation

Replays ran one process at a time in temporary RAM storage with private
devices and networking, pinned to core 3 at nice 19 with a 35% quota,
a 1 GiB memory limit and a 240-second deadline per batch. The replay paused
when other compiler benchmarks appeared.
I discarded the first interrupted batch and, on subsequent interruptions,
kept only fully completed windows. The replay restarted each incomplete
window from the beginning. All 35 discarded output files matched the reruns.
The table excludes the discarded measurements.

All five monitored services kept their original PIDs, processing counters
advanced and the receiver and relay guards stayed clear. The installed library
hash was unchanged. All 580 local files matched the SHA-256 manifest
generated on the Pi. The temporary directory was already absent at cleanup,
so a second on-device checksum pass was unavailable. The inputs, decoder
outputs and per-process logs remain private.
