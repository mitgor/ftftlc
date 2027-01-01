# Stream1090 on Raspberry Pi 5 · 1 January 2027

## Independent archive validation

The [independent archive replay](independent.md) covered **100 windows on 47
capture days**. All **2,466 ordered payloads and timestamps** matched the installed
decoder. Optimized FTFTLC used **89.121 ms** of median process CPU per
window versus **105.043 ms** for the installed library, a **15.2% reduction**.
The production receiver stayed on its installed binaries.

## Incremental dispatch and register pressure

The [dispatch results and AArch64 comparison](dispatch.md) show **89.395 ms**
of process CPU per 1.0005 seconds of RF with `-O3 -mcpu=rpi5 -flane-masks`.
The previous opt-in binary used 126.481 ms and the installed library used
105.316 ms in the same trial. All 247 ordered payloads and timestamps
matched on every pass. The receiver stayed on its installed binaries.

## Incremental replay with I/Q conversion and narrower bit extraction

The [updated Cortex-A76 results](incremental.md) show **125.67 ms** per RF window
with `-O3 -mcpu=rpi5 -flane-masks`, down from **146.39 ms** by default.
All 247 ordered payloads and timestamps matched. Keep the installed decoder,
which used **104.55 ms** in the same trial.

## Earlier lane-mask trial

The following measurements and [summary](summary.json) predate the I/Q and
field extraction changes. The batch figures refer to that earlier build.

**Keep the installed libraries.** The opt-in FTFTLC pass reduced CPU on every replay window. It closed about 19% of the incremental gap and 25% of the batch gap. The incremental gap in that trial was 34.02 ms per window.

| Decoder | Production | FTFTLC default | FTFTLC with -flane-masks | CPU saved vs default | CPU above production |
|---|---:|---:|---:|---:|---:|
| Incremental | 105.80 | 147.94 | 139.82 | 5.49% | 32.15% |
| Batch | 104.21 | 153.09 | 140.99 | 7.90% | 35.29% |

Values are median process CPU milliseconds per 1.0005 seconds of RF. Each mode processes the same six archived windows independently. Do not add the two rows. Neither wall latency nor whole-receiver CPU was measured.

## What changed

The [AArch64 pass](../../../src/arch/a64/lane_mask.h) recognizes eight independent integer updates with a mask reduction. It checks memory ranges, lowers groups of four lanes to NEON and combines the one-bit decisions. A second transform folds bounded bitset tests into shifted constants. The [pipeline](../../../src/ir/pipeline.cpp) gates the pass on Cortex-A76 and the explicit [driver option](../../../src/driver/main.cpp) at -O3. Default builds retain the original behavior. No Stream1090 source changes were necessary.

A newer concurrent compiler snapshot rebuilt both sides byte for byte. Compiling with the new option omitted also reproduced the original default binaries. The [synthetic test](check.c) matched GCC and default FTFTLC byte for byte on 4,096 iterations, including an overlapping update and all 64 top-bit indices. Disassembly confirmed vector shifts and lane packing. These checks cover the tested cases only.

## Replay evidence

The private replay harness (`.work/input/experiments/ftftlc-pi5/stream.c`) ran each binary four times per window, rotating binary order. The first call warmed up the decoder. Each table cell combines 18 timed calls. Only the last call emitted records for comparison. All six final outputs per mode matched installed and previously archived production output in order, timestamps and payloads. Counts were 60, 41, 40, 27, 44 and 35, totaling 247 events per mode with zero additions or losses. The same RF informed pilot selection, so this is a regression benchmark, not independent validation on new traffic.

[Window results](summary.json) · Raw timings (`.work/final.jsonl`) · Build and RF checksums (`.work/binaries.sha256`) · Stream1090 source (`.work/input/readsb/contrib/stream1090-native/incremental.cpp`)

## Reproduction on the private test host

Use a fresh study directory with no .work subdirectory, the local Mac bootstrap and the existing archived RF. Set ADSB_PI_HOST to the established SSH alias. Check the receiver guards before starting. The Pi scripts use isolated temporary storage, core 3, nice 19, 35% of one core, 1 GiB and finite runtime. They copy the installed libraries and run offline with private devices and network. Leave receiver services alone.

```bash
set -eo pipefail
bash prepare.sh "$READSB_DSP"
bash check.sh .work/dev/build/ftftlc-rpi5 | tee .work/check.log
bash bench.sh 6 incremental,native base candidate >.work/final.jsonl 2>.work/final.log
python3 summarize.py
# After all owned jobs finish, review the temporary paths in the logs.
bash cleanup.sh
```

Cleanup copies and verifies owned temporary trees before removing them from the Pi. Keep .work private. The archived reference is readsb-dsp revision 96fddb39f35ae1de228dfc2cef8b7477541fb290. If installed output changes, investigate any reference mismatch before interpreting timings.
