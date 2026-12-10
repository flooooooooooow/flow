# GPU report

`flow gpu-report` says what a program's `@gpu` dispatches cost on a GPU.
It runs the kernel module that [`flow gpu-lower`](lowering-pipeline.md)
builds in a SIMT interpreter, counts what every warp issues, and turns the
counts into a time on a chosen chip. With `--measure` it also times the
kernels through Metal on this Mac and puts both numbers side by side.

The command is `tools/flow_cli/gpu_report.flow`. The interpreter is
`tools/flow_cli/gpu_sim.flow`, the chip model `tools/flow_cli/gpu_model.flow`
and the outputs `tools/flow_cli/gpu_report_out.flow`.

## Command

```text
./flow gpu-report PROGRAM.flow [--chip NAME | --chip-file FILE]
                  [--sample N] [--ulp N] [--measure] [--repeat N] [-o DIR]
./flow gpu-report --calibrate [--repeat N]
```

PROGRAM is written as for `flow gpu-lower --run`: its `main()` is the CPU
build, and writes the launch spec, the inputs and the CPU result to
`$FLOW_GPU_LOWER_DATA`. Every program in `tests/gpu_lower/kernels/` works.

| Option | Meaning |
|---|---|
| `--chip NAME` | `t4`, `a100`, `h100`, `rtx4090` or `local`. The default is `local` on Apple silicon and `t4` elsewhere. |
| `--chip-file FILE` | a chip as `key value` lines, the format `gm_text` writes |
| `--sample N` | soft-run at most N workgroups of each dispatch, spread evenly, and scale the counts |
| `--ulp N` | f32 tolerance against the CPU build, default 0 (bit for bit) |
| `--measure` | build the `metal` target, run it, check it against the CPU build, then replay the launch `--repeat` times (default 20) and keep each dispatch's fastest GPU time |
| `--calibrate` | fit this Mac's chip to three timed kernels (below) |
| `-o DIR` | where the report goes, default `build/gpu-report/STEM` |

Status 0; 1 when a step fails or a run disagrees with the CPU build; 2
for usage; 3 when `--measure` or `--calibrate` finds no Metal.

## What it writes

- `report.json`, schema `flow.gpu-report/1`. The fields are listed at the
  top of `gpu_report_out.flow`.
- `trace.json` in the Chrome trace event format. Perfetto
  (ui.perfetto.dev) and `chrome://tracing` open it. One track holds the
  predicted dispatches back to back, a second the measured ones.
- `report.html`, one page with no outside requests: predicted against
  measured time per dispatch, the share of issue time by instruction
  group, a roofline, and a table of every figure.

## The soft run

The interpreter reads the kernel module as text, the same text the GPU
targets are built from, and runs every dispatch of `launch.txt` on the
CPU build's inputs. A workgroup runs as one SIMT group. Each instruction
executes for the lanes of its active mask. An `scf.if` narrows the mask
for each side, and an `scf.for` keeps each lane until its own bound. A
program that keeps its barriers under uniform control flow, as `@gpu`
requires, gets the same result from this schedule as from a GPU, so the
run's buffers are compared with the CPU build's `out_IDX.bin`. A mismatch
fails the command.

For each warp of 32 lanes with an active lane it counts:

| Count | Rule |
|---|---|
| warp instructions and active lanes | per class: fp32, fma32, fp64, fma64, sfu (divide, `powf`, `remf`, transcendentals), int, idiv, conv, load and store global, load and store shared, barrier |
| loop overhead | each `scf.for` trip adds two int instructions, the increment and the compare |
| free | constants, `index_cast`, id reads, and the branches of `scf.if` and `scf.for` |
| FLOPs | an add, subtract, multiply or divide is 1, an fma 2 |
| global sectors | the distinct 32-byte sectors a warp's loads or stores touch |
| shared wavefronts | the most distinct 4-byte words any one of 32 banks serves; 1 without a conflict |
| footprint | the distinct bytes each dispatch reads and writes |

It stops on an index outside a buffer or a workgroup array, and notes a
workgroup read of an element no lane wrote and a barrier under divergent
control flow.

## The model

For each dispatch, with the counts scaled to every workgroup when
`--sample` ran fewer:

- compute: each class's warp instructions times 32 over the lanes the chip
  retires a clock for that class, or the issue limit if that is higher;
  per workgroup, times the workgroups the busiest unit runs, over the clock
- memory: DRAM bytes over bandwidth. The bytes are the footprint when it
  fits in L2, else every sector touched
- shared: wavefronts per workgroup, times the busiest unit's workgroups,
  one a clock
- latency: the average warp's instructions at one per `latency` clocks
  (default 4), times the waves of resident workgroups the busiest unit
  runs. A dispatch with too few warps to hide latency cannot beat it
- predicted time: the chip's launch cost plus the largest of the four,
  which names the bound

Occupancy is workgroups resident on a unit, from its thread, workgroup
and workgroup-memory limits. Registers do not enter it, because the MLIR
does not fix them.

NVIDIA chips come from each part's datasheet and the CUDA C Programming
Guide's per-SM instruction throughput. Apple publishes core counts and
bandwidth but no clock or per-core rates, so `local` starts from
approximations and `--calibrate` replaces them.

## Calibration

`--calibrate` runs the three programs in `tools/gpu_report/` with
`--measure`:

| Program | What it fixes |
|---|---|
| `banks.flow`, one workgroup of 64 | `launch_us`, the fastest time of a dispatch that does almost nothing |
| `fma_loop.flow`, 2^28 FLOPs on 512 KiB | the per-clock rates (fp32, fp64, int, sfu, ldst, issue), scaled together so the modelled compute time matches at the nominal clock |
| `stream.flow`, 32 MiB in and out | `dram_gbs`, so the modelled memory time matches |

It writes `build/gpu-report/chip-local.txt`, which `--chip local` reads
from then on. The clock stays at its nominal value so the latency bound
counts real clocks; the scaled rates absorb what fma_loop could not reach,
from loops that do not unroll to a GPU other programs are using.
Calibrate on an idle GPU; a busy machine gives a slower chip.

## Counts derived by hand

`tests/gpu_report/run.flow` checks these to the digit.

saxpy (`tests/gpu_lower/kernels/saxpy.flow`): 1000 elements, 16 workgroups
of 64, so 32 warps, the last with 8 of 32 lanes in bounds.

| Count | Value | Why |
|---|---|---|
| fma32 warp instructions | 32 | one a warp |
| fma32 lanes | 1000 | one an element |
| int warp instructions | 96 | `muli`, `addi`, `cmpi` for the index and the bound, all 32 warps |
| global loads | 64 instructions, 8000 bytes, 250 sectors | two loads a warp; 125 sectors each, all full |
| global stores | 32 instructions, 4000 bytes, 125 sectors | |
| FLOPs | 2000 | an fma is 2 |
| SIMT efficiency | 0.986607 | 7072 active lanes over 224 x 32 |
| t4 compute | 10.06 ns | 256 unit clocks over 16 workgroups at 1.59 GHz |
| t4 memory | 37.5 ns | 12000 distinct bytes at 320 GB/s |
| t4 latency | 17.6 ns | 7 warp instructions a warp at 4 clocks, one wave |
| t4 predicted | 3.0375 us, launch bound | 3 us launch plus 37.5 ns |

banks (`tools/gpu_report/banks.flow`): one workgroup of 64, two warps.

| Count | Value | Why |
|---|---|---|
| shared stores | 4 instructions, 4 wavefronts | two stores a warp, 32 contiguous words each |
| shared loads | 4 instructions, 6 wavefronts | `s[2l]` touches two words in each even bank: 2 each; `s[l]` on the even lanes: 1 each |
| global sectors | 16 loaded, 8 stored | 128 bytes a warp access |
| FLOPs | 64 | one add a lane |

## Limits

- The model is first order. It has no caches beyond the L2 footprint
  test, one latency for every instruction (a global load waits far
  longer), and no overlap between the bounds beyond taking the largest.
- Loop overhead assumes the GPU compiler does not unroll.
- The soft run interprets every lane, about a second per million lane
  instructions; use `--sample` on large grids.
- `--measure` needs Metal. A CUDA or ROCm runner is future work, so the
  NVIDIA chips are predictions only.
- `arith.bitcast` and ops outside the lists in `gpu_sim.flow` stop the
  soft run with a message naming the op.
