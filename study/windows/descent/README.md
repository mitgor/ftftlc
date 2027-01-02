# Windows x64 heapsort and block SAD

[All 15 results](results.md) · [Chart](comparison.svg) · [CSV](windows.csv) · [Disassembly](loops.asm) · [Compiler changes](https://github.com/mitgor/ftftlc/commit/5d17718cb35082535e8e742aaff1870697eb357e)

The [0.5.0 measurements](../../release05/results.md#closest-comparisons) put heapsort within 1% of GCC and block SAD within 1% of FTLC. We tested two changes to the x64 backend on the same Ryzen 9 9950X3D. The benchmark directory retains Git tree ID `26985dff10e831e7be479c8afe9be6542c40f0ae`.

In the [direct comparison with 0.5.0](results.md#changes-from-050), median CPU time fell **16.57% for heapsort** and **48.76% for block SAD**. The instruction estimates fell 9.19% and 41.70% respectively. With a different set of 1,024 keys and then 4,096 keys, CPU time fell [19.17% and 25.97%](results.md#additional-heap-inputs). These results describe repeated inputs on this machine.

## Keep both child loads together

In the [old loop](loops.asm#L3-L20), a compare and conditional jump between two adjacent loads tested for a missing right child on every level. The [tree pass](../../../src/arch/selected_load.h) now specializes the bounded path when the entry and loop-back tests prove the same unsigned bound. The entry check proves the bound is positive. Let `last = bound - 1`.

* If `left < last`, both children exist. Generate the right index early and read adjacent 32-bit keys. Carry the winning index and value forward.
* If `left == last`, reuse the original guarded code for a single child.
* If `left > last`, leave the loop without another load.

The [new loop](loops.asm#L22-L66) keeps the comparison with the parent and one shared store. The branch at `40a9ec` checks the next pair of children. These are excerpts in AT&T order.

```asm
leal  0x1(%rcx), %r11d
movl  (%rdx,%rcx,4), %ebx
movl  0x4(%rdx,%rcx,4), %r12d
cmpl  %r12d, %ebx
jb    0x40a9dc
# ... select the larger child and compare with the parent ...
movl  %r12d, (%rdx,%r9,4)
leal  0x1(%r11,%r11), %ecx
cmpl  %eax, %ecx
jb    0x40a9c2
```

[GCC 16.2.0](loops.asm#L234-L258) also carries the selected key in a register. In its descent loop, the left load at `1400018e5` precedes a bounds test and a branch to the right load at `1400018b6`. FTFTLC's paired loop moves that test out of the gap between the loads. Across the complete sort the trace estimates were 143,590 instructions for FTFTLC and 197,439 for GCC.

The existing threshold applies to the **current** bound. Above 2,304 nodes the compiler retains prefetch and conditional moves. A larger heap can use both strategies as it shrinks. The standard test sorts the same 1,024 keys repeatedly. Branch prediction can behave differently with fresh data on every call.

## Reduce four sums of absolute differences together

The standard SAD input has 32 pairs of 256-byte blocks. The [matcher](../../../src/arch/x64/batch.h) accepts contiguous byte reductions of 64, 128 or 256 bytes with a fixed offset between the two inputs. The existing capacity, range and overlap checks protect the vector loop. The new path also checks the largest displacement and reserves the high vector registers.

The [AVX2 loop](loops.asm#L68-L171) executed 32 YMM `vpsadbw` operations per four results. The [new loop](loops.asm#L173-L232) executes 16 ZMM operations and reduces the four results in parallel. Its body shrinks from 102 to 58 instructions including the loop branch.

1. Each `vpsadbw` produces eight sums of eight unsigned byte differences. Each sum occupies the low part of a 64-bit lane. Even a complete block sums to at most 65,280, so `vpaddd` is exact. A balanced tree adds four chunks in two dependent steps.
2. Within each 128-bit lane, `vshufps` with masks `0x88` and `0xdd` gathers the partial sums for four outputs. The shuffles move integer bits without floating-point arithmetic.
3. Two extracts and adds fold the halves from 512 to 256 to 128 bits. One unaligned store writes the four results in order.

The [emitter](../../../src/arch/x64/codegen.cpp) uses the existing runtime check for AVX-VNNI, AVX-512F/BW/VL/VNNI and OS support for the full ZMM state. This conservative check also serves other kernels. AVX2 remains available when the check fails. The original loop handles tails and unsafe overlap. The added paths cost code space, although the two Windows executable sizes stayed at 91,648 bytes for the native worker and 65,024 for the C worker.

### Why the SAD instruction counts differ

All four workers used the x86 byte SAD instruction. The input width and loop structure differed substantially. The table counts only the SAD operations for 8,192 byte pairs. The [full traces](results.md#estimated-dynamic-instructions-per-call) also count loads, reductions, control flow and worker overhead.

| Compiler | Useful byte pairs per SAD | SAD operations per call | Loop structure |
|---|---:|---:|---|
| [FTFTLC](loops.asm#L173-L232) | 64 | 128 | Four blocks per iteration, memory operand for the second input |
| [FTLC 0.6.2](loops.asm#L351-L397) | 32 | 256 | Eight YMM comparisons per block, one accumulator |
| [Clang 23.1.8](loops.asm#L260-L272) | 4 | 2,048 | Two pairs of 32-bit loads per inner iteration |
| [GCC 16.2.0](loops.asm#L274-L349) | 16 | 512 | Sixteen XMM comparisons per unrolled block |

Clang uses XMM registers, but each `movd` fills only the low four bytes and zeros the rest. The inner loop advances eight bytes in 11 instructions. That accounts for 11,264 instructions across the 32 blocks, close to the estimated 11,731 for the entire call. Different target flags could change these choices.

## Measurement

The [timing manifest](run.json) records compiler, source, fixture and worker hashes. Windows 11 used FTFTLC from the linked commit, upstream FTLC 0.6.2, LLVM MinGW Clang 23.1.8 and GCC 16.2.0. All used plain `-O3`. FTFTLC can select AVX-512 at runtime while Clang and GCC use their default targets. This measures the default compiler settings on this host. ISA choices contribute to the differences.

Each task ran four single-threaded workers concurrently with rotating launch order. Each worker warmed up for three seconds of process CPU time and collected ten samples of at least two CPU seconds each. The runner verified output before and after timing. We report the median of process time divided by calls in each sample. `GetProcessTimes` counts user and kernel time. Other work can still change frequency and cache availability. The CSV includes wall time, dispersion and Windows `QueryProcessCycleTime` units, which can differ from physical core cycles.

[DynamoRIO traces](trace.json) used the same worker hashes in a separate pass. Each estimate is the median of three differences in dynamic instructions between 288 and 32 calls, divided by 256. The [release comparison](control.json) reran both FTFTLC versions together on the standard inputs. Compare those times within that two-worker run. The two additional heap inputs use four workers and stay outside the 15-task aggregate.

## Correctness checks

The [tree tests](../verify.c) compared 126 heaps against a reference sort, including 2,303, 2,304 and 2,305 elements, ordered data, duplicates and extreme keys. They passed at `-O2`, `-O3`, `-Os` and `-O3 -mno-avx512f` with IR verification enabled.

The [new SAD test](../sad_bounds.c) ends both input planes and the output at inaccessible pages. It covers zero blocks, all remainders and maximal differences in both directions. The [Windows checks](../check_bytes.py) run 345 cases per build with default dispatch and with each of five required features disabled individually. They check the generated instructions for all three widths and compare the existing [overlap and alignment tests](../../../benchmarks/compute/edges.c) with Clang. Fallback tests ran on the same Ryzen processor.

## Reproduce

Use the [Windows tool layout](../README.md#reproduce) and [fixture setup](../../release05/README.md#windows) from the repository root with Python 3.10 or later. Put upstream FTLC 0.6.2 at `./ftlc.exe`. Build tag `v0.5.0` in a separate checkout with that bootstrap and copy its driver here as `./before.exe`. The control checks the resulting executable hashes against the archived build.

```powershell
$env:FTLC_NOCACHE='1'
./build-windows.ps1 -Bootstrap ./ftlc.exe
$env:FTLC_VERIFY_IR='1'
./benchmarks/native10/count.ps1
python benchmarks/standard.py --smoke
python benchmarks/standard.py
python study/windows/trace_compute.py
python study/windows/descent/control.py
python study/windows/check_bytes.py
./build/ftftlc.exe -O3 study/windows/verify.c -o build/verify.exe
./build/verify.exe
```

The fresh files are `run.json`, `compute-trace.json` and `control.json` under `build/standard`. The archived trace is named `trace.json`. To verify the checked-in data on any host, run `python3 study/windows/descent/publish.py`. Add `--write` to regenerate the tables, CSV and chart from the archived files. Use `llvm-objdump -d --no-show-raw-insn` on each worker to inspect the loops.
