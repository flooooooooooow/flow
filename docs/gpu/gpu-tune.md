# GPU tuner

`flow gpu-tune` tries every combination of a kernel's parameters. Each
variant is checked against its own CPU build, the passing ones are ranked
by the [`flow gpu-report`](gpu-report.md) model, and with `--measure` the
best few are timed through Metal on this Mac.

The command is `tools/flow_cli/gpu_tune.flow`. The example is
`tools/gpu_tune/scale.spec`.

## Command

```text
./flow gpu-tune SPEC [--chip NAME | --chip-file FILE] [--measure]
                [--top K|all] [--repeat N] [--sample N] [--fresh] [-o DIR]
```

| Option | Meaning |
|---|---|
| `--chip`, `--chip-file` | the chip to model, as for `flow gpu-report` |
| `--measure` | time the K best by prediction through Metal and rank by that |
| `--top K` or `all` | how many to time, default 3 |
| `--repeat N` | each timed dispatch's fastest of N + 1 runs, default 20 |
| `--sample N` | soft-run at most N workgroups a dispatch; skips the parity check |
| `--fresh` | ignore the cache |
| `-o DIR` | default `build/gpu-tune/STEM` |

Status 0; 1 when no variant passes; 2 for usage; 3 when `--measure` finds
no Metal.

## The spec

```text
template scale.flow.in
param WG 64 128 256
param ITEMS 1 4 16
param STRIDED 0 1
ulp 0
```

The template is a Flow program with `${NAME}` wherever a parameter goes. A
relative path is from the spec's directory. Name it `.flow.in`: it is not
valid Flow until substituted, so nothing else should compile it. Its
`main()` is the CPU build, as for `flow gpu-lower --run`, so a variant
that changes the workgroup size or the grid writes its own launch spec
and checks itself.

## What it does

For each combination, the first `param` varying slowest:

1. substitute the values into the template
2. run `flow gpu-report` on the variant in its own process, with the chip
   as a file. A variant that fails to build, stops the soft run or
   disagrees with its CPU build is listed with the reason and left out
3. rank the rest by predicted time, the sum over their dispatches; ties
   keep the spec's order
4. with `--measure`, run the K best again with `--measure` and rank those
   by measured time

The result is cached in `build/gpu-tune/cache/` under a hash of the
variant's source, the chip and the mode, so a second run, or a spec that
adds one value, only evaluates what is new.

DIR gets `tune.json` (schema `flow.gpu-tune/1`: the spec, the chip, what
the ranking used, the best variant, and every variant's params with its
predicted and measured time or the reason it failed), `best.flow`, the
chip file, and a directory per variant with its report and log.

## The example

`scale.flow.in` computes `out[i] = x[i] * a + b` over 2^20 floats. `WG` is
the workgroup size, `ITEMS` the elements a thread does, and `STRIDED`
whether thread t's k-th element is `k * threads + t` (a warp's accesses
contiguous) or `t * ITEMS + k`.

On `--chip t4` the 8 MiB the kernel moves exceeds the 4 MiB L2, so the
model counts sectors. With `STRIDED 0` and `ITEMS 4` a warp's 32 loads
touch 16 sectors instead of 4, and with `ITEMS 16` they touch 32:

| Variant | Predicted on t4 |
|---|---|
| any `STRIDED 1`, or `ITEMS 1` | 29.21 us, memory bound |
| `STRIDED 0 ITEMS 4` | 107.86 us |
| `STRIDED 0 ITEMS 16` | 212.72 us |

On an M4 Max, with `--measure --top 4`, the four variants the model
ties at the top measured 38.71 us (`WG 64 ITEMS 4 STRIDED 0`), 41.00 us,
75.83 us and 99.12 us. The model does not price a thread's fixed cost or
how many loads a warp keeps in flight, so it cannot separate them; the
measurement can.

## Limits

- Parameters are text. Nothing type-checks the template until a variant
  is built. `@tune` syntax is an open question in
  `docs/project/Questions.md`.
- At most 4096 variants. Each one runs the CPU build, the MLIR emission
  and the soft run, a few seconds for the example.
- `--measure` needs Metal, as for `flow gpu-report`.
