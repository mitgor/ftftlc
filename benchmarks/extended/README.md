# Consumer and server CPU work

## Current Apple Silicon results

The [15-workload M4 Max run](../../study/apple_extended/results.md) measures these four kernels alongside eleven others. The [assembly study](../../study/apple_extended/README.md) covers the NEON blend and guarded lookup changes. The chart uses the standard suite’s concurrent workers and performance-core samples.

![Apple M4 Max median CPU time for the four extended workloads](../../study/apple_extended/cpu.svg)

## Original nine-workload study

[All nine workloads](results/summary.md) · [Interactive dashboard](https://github.com/mitgor/ftftlc/raw/refs/heads/main/benchmarks/extended/results/dashboard.html) · [396 comparisons](results/suite.csv) · [CPU time by run order](results/timings.csv)

Which operation is worth optimizing depends on how often it runs and whether it sits on a latency-sensitive path. The most useful consumer measurement is often time spent during an interaction or frame. For a service, start with CPU seconds per successful request at a specified load, then check throughput and high-percentile latency. A high-throughput implementation can still miss a response deadline.

These four additions fill gaps in the [original five](../README.md). Each is a small C operation that fits on the same eleven targets. The choices draw on application benchmarks and fleet studies. They establish no universal ranking of CPU usage.

[Original Apple M4 Max chart](results/cpu.svg)

### Where CPU time went in the original run

**Consumer workloads.** Compositing shows the clearest optimization opportunity. On the M4 Max, Clang used 0.945 µs per 2,048 pixels against 2.769 µs for FTFTLC. The linked Clang loop used four-lane `mul.4s` and `mla.4s` instructions, while the FTFTLC loop used scalar `mul` and `madd`. That difference is consistent with the [hardware counters](results/suite.csv), about 18,991 versus 67,616 instructions per block. JSON scanning took 10.549 µs for Clang and 11.259 µs for FTFTLC.

**Server workloads.** Varint decoding took 4.371 µs for Clang and 6.355 µs for FTFTLC. In the first pass, the median cycles per CPU nanosecond ranged from 3.14 to 3.96 across compilers. Rotating the order reduced that spread to 2.95–2.99. For key-value probes, FTFTLC, FTLC and Clang had medians within 2% of one another and substantially overlapping middle ranges. The lookup data do not establish a clear winner on this busy machine.

**Embedded targets.** GCC used the fewest dynamic instructions for all four additions on both Xtensa cores. The closest contest was key-value lookup at 60,379 instructions for GCC and 62,910 for FTFTLC. This contrasts with the [original five operations](../../study/lx_words/tables.md), where FTFTLC led on both cores.

## Why these operations

### Consumer applications

**Rendering and image processing.** At 60 frames per second, each frame gets roughly 16.7 ms for the whole rendering pipeline. Even short CPU delays can matter when a frame is close to its deadline. Android describes the impact on interaction smoothness in its [rendering guidance](https://developer.android.com/topic/performance/issues/render). Chromium describes both software and hardware paths for [image filtering](https://www.chromium.org/developers/design-documents/image-filters/). We test one operation on the software path, alpha blending, using the [W3C source-over equation](https://www.w3.org/TR/compositing-1/). This workload exercises independent pixel arithmetic, packed channels, rounding and vectorization opportunities. A device using GPU compositing can have a very different CPU profile.

**Parsing structured text.** [Speedometer](https://browserbench.org/Speedometer3.0/about.html) models interactions with sites and applications. [JetStream](https://browserbench.org/announcements/jetstream3/) focuses on computation including parsing and data conversion. Our JSON scan measures byte classification with quote and escape state. A basic decimal parser already exists in the core suite. The new scan adds UTF-8 data and punctuation that changes meaning inside strings. It measures one stage of a parser, excluding object creation and browser layout.

### Server applications

**Serialization.** Google's [production profiling of Protocol Buffers](https://research.google/pubs/a-hardware-accelerator-for-protocol-buffers/) identifies serialization as a repeated cost in distributed services. The [wire format](https://protobuf.dev/programming-guides/encoding/) uses base-128 integers whose lengths depend on their values. We measure the decoder on mixed lengths to exercise variable shifts and unpredictable termination. This covers the integer operation alone. Complete RPC processing also includes framing, validation, allocation and data movement.

**Data lookup.** EPFL's [CloudSuite 4.0](https://ic-services.epfl.ch/posters/appdemosposters_get/%7B726ecc52-fb08-43e3-8c4d-cc647883f8ef%7D/cloudsuite4_OH%20%281%29.pdf) includes a Memcached workload. Google's [warehouse-scale profiling](https://research.google/pubs/profiling-a-warehouse-scale-computer/) found diverse workloads and sensitivity to memory latency. The new lookup operation combines integer hashing, collision chains, hits and misses. Its 8 KiB table intentionally fits the embedded memory budget. Expect different behavior for databases larger than cache, concurrent writers, network requests and cache eviction.

## Exact units of work

| Workload | Runtime input | Output checked | Rate in timings.csv |
|---|---|---|---|
| Alpha compositing | 2,048 straight RGBA pixels and 2,048 opaque backgrounds | All 2,048 opaque results, nearest integer rounding | Pixels per CPU second |
| JSON structure | 13,474 bytes of valid JSON, 160 records | All 2,081 byte offsets of structural punctuation outside strings | Input bytes per CPU second |
| Varint decoding | 7,264 bytes of valid unsigned 32-bit integers | All 3,072 original values | Integers per CPU second |
| Key-value lookup | 1,024 slots, 768 occupied, 2,048 probes with 1,536 hits, including repeated hot keys | All 2,048 returned values, zero on a miss | Probes per CPU second |

[Inputs](cases.py) use a fixed seed and reach the [compiled code](operations.c) at runtime. Reference results use per-channel arithmetic, a regular expression checked against generated JSON, the original integers before encoding and a Python dictionary. All compilers receive identical payloads. The fixtures are valid by construction. The decoding kernels assume valid bounded input and are unsuitable for untrusted data.

## Interpreting the measurements

- [Native samples](results/sustained.json) come from an Apple M4 Max using the same process counters as the core suite. Each compiler and task receives a three-CPU-second warm-up plus ten samples of at least two CPU seconds each. Input preparation and independent checks occur outside the measurement. The loop includes indirect call and batch overhead. The first run measures one compiler to completion at a time.
- The host became busy during the server portion. In the first varint run, the median cycles per CPU nanosecond differed substantially across compilers. Both server rows therefore use the [second run](results/rotating.json), which rotates compiler order after each sample with one active worker at a time. Both schedules and CPU versus elapsed time remain in [timings.csv](results/timings.csv). These are loaded-host measurements. Small differences can arise from scheduling, CPU frequency or core placement. Hardware instruction totals provide a separate comparison.
- [Guest builds](results/guests.json) use the original compiler profiles, input hashes and ISA tracing rules. The two Xtensa machines use Espressif QEMU. IA-32, ARM and RV32IMC use Unicorn. For the new Thumb tests the linker also has the matching libgcc logical right-shift helper available. Thumb-1 can use it for the JSON punctuation test. Execution inside helpers counts toward the total. Stock FTLC has no direct embedded output, so its guest control uses the common exporter with target passes disabled.
- The combined dashboard retains the original five native measurements. It uses a separate scale for each workload. Only compare compilers on the same task and target. The server kernels ran on the Apple host and guest machines. They do not measure a production server CPU, application throughput, queueing or p99 request latency.

## Choosing an optimization for a real deployment

Profile the actual application first. Multiply CPU seconds per operation by observed operations per second to estimate the demand in busy cores. For example, saving 2 µs on an operation called 50,000 times per second saves about 0.1 core. Use the same input distribution and working-set size when validating a change. For client software, measure frame misses and interaction latency on the target device. For services, fix the offered load and compare completed requests per CPU second together with p95 and p99 latency. [The Tail at Scale](https://research.google/pubs/the-tail-at-scale/) explains why long responses can dominate a larger service.

For future coverage, the most informative additions would be cache-sized and larger-than-cache variants, allocator and copy traffic, and full applications that include concurrency and I/O. Their costs depend on the machine, operating system and runtime. Combining them with these freestanding kernels into one score would conceal those differences.

## Reproduction

Follow the [core setup](../README.md) from the repository root. Activate the study Python environment. For a controlled run use a quiet host, keep power settings fixed and run the native tests separately from cross compilation and emulation.

```sh
python3 benchmarks/extended/native.py --smoke
python3 benchmarks/extended/native.py
python3 benchmarks/extended/rotate.py
python3 benchmarks/extended/guest.py
python3 benchmarks/extended/summary.py --write
python3 benchmarks/extended/summary.py
```

The smoke pass checks output and writes temporary files under `build/extended`. The two sustained commands save raw counters. The rotating pass verifies it is using the same four binaries. A guest run with a target key such as `esp32s3` writes temporary data for that target only. The unfiltered run updates all guest results. The summary check alone uses only Python's standard library and the committed data.
