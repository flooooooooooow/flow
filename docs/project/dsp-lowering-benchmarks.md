# DSP lowering benchmarks

One run of `./flow tool fir_bench` on each architecture. Nanoseconds per input
sample, best of five, single thread, `f32`, mono. Lower is faster.

| | |
| --- | --- |
| Flow compiler, harness and project | `f1ba3a2ac` |
| C compiler | cc (Ubuntu 13.3.0) `-O3` |
| Machines | x86-64: Intel Xeon Platinum 8573C. AArch64: Neoverse-N2. Both GitHub hosted runners |
| Time | 2027-01-01T06:35Z |
| Rival | the scalar C in the harness, same commit and compiler |
| Run | https://github.com/flooooooooooow/flow/actions/runs/53100852523 |

`c` is a scalar C filter: history copied ahead of the block, one loop over
taps, `restrict`. The C compiler may vectorize it without reordering sums.
`auto` is what `@fir` chose with no `block=` or `memory=`. `transposed`, `fft`
and `ola` are `relaxed`; on calls too short for a transform `fft` takes the
direct form. `regret` is how far `auto` was above the lowest strict form
measured. The strict forms `plain`, `ring`, `split`, `mirror` and `block1`
count towards it and have no column here.
One run on shared machines: compare within a table.

## x86-64, FIR, 64 samples a call

| taps | c | block2 | block4 | auto | transposed | fft | ola | regret |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 8 | 0.86 | 0.70 | 0.81 | 0.69 | 1.95 |  |  | 0.0% |
| 16 | 1.38 | 1.51 | 2.01 | 2.01 | 4.23 |  |  | 43.8% |
| 31 | 4.70 | 3.29 | 4.48 | 4.39 | 10.21 |  |  | 33.4% |
| 64 | 7.46 | 7.05 | 9.55 | 9.56 | 20.04 | 8.85 | 104.54 | 35.7% |
| 128 | 16.04 | 11.09 | 9.44 | 9.23 | 65.57 | 9.46 | 252.51 | 0.0% |
| 256 | 36.99 | 24.88 | 20.67 | 18.36 | 245.45 | 20.26 | 621.98 | 0.0% |
| 512 | 79.56 | 44.24 | 36.42 | 40.03 | 1049.83 | 36.56 | 1823.29 | 9.9% |
| 1024 | 143.68 | 85.09 | 72.10 | 66.38 | 4662.17 | 78.50 | 6319.30 | 0.0% |

## x86-64, FIR, 1024 samples a call

| taps | c | block2 | block4 | auto | transposed | fft | ola | regret |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 8 | 0.55 | 0.43 | 0.45 | 0.40 | 1.74 |  |  | 0.0% |
| 16 | 1.05 | 0.92 | 1.05 | 1.05 | 3.43 |  |  | 16.5% |
| 31 | 3.95 | 2.32 | 1.99 | 2.06 | 7.85 |  |  | 3.4% |
| 64 | 8.86 | 4.76 | 3.88 | 4.46 | 8.53 | 14.71 | 26.72 | 14.9% |
| 128 | 15.98 | 9.72 | 8.42 | 8.91 | 15.89 | 20.36 | 31.13 | 5.8% |
| 256 | 36.31 | 20.40 | 17.53 | 16.13 | 39.72 | 24.49 | 53.99 | 0.0% |
| 512 | 77.82 | 41.32 | 37.39 | 32.24 | 114.99 | 54.30 | 114.12 | 0.0% |
| 1024 | 141.67 | 87.00 | 64.78 | 64.46 | 393.30 | 71.70 | 363.25 | 0.0% |

## x86-64, FIR, 8192 samples a call

| taps | c | block2 | block4 | auto | transposed | fft | ola | regret |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 8 | 0.52 | 0.45 | 0.41 | 0.40 | 1.47 |  |  | 0.0% |
| 16 | 1.05 | 0.96 | 1.01 | 1.00 | 3.40 |  |  | 15.2% |
| 31 | 4.18 | 2.20 | 1.81 | 1.77 | 7.42 |  |  | 0.0% |
| 64 | 8.09 | 4.99 | 3.53 | 4.03 | 8.49 | 12.07 | 23.24 | 14.0% |
| 128 | 16.68 | 9.50 | 7.04 | 6.93 | 13.26 | 13.00 | 24.24 | 0.0% |
| 256 | 35.29 | 20.28 | 15.41 | 14.18 | 28.57 | 12.82 | 24.72 | 0.0% |
| 512 | 72.33 | 38.14 | 30.54 | 32.12 | 56.17 | 16.58 | 33.71 | 5.2% |
| 1024 | 147.80 | 80.40 | 55.74 | 61.71 | 148.48 | 22.01 | 62.90 | 10.7% |

## x86-64, biquad cascades, 1024 samples a call, df2t

| sections | c | sample | section |
| --- | --- | --- | --- |
| 1 | 2.77 | 2.65 | 2.79 |
| 4 | 4.06 | 4.29 | 10.32 |
| 8 | 9.21 | 9.35 | 22.96 |
| 16 | 21.72 | 22.75 | 46.80 |

## AArch64, FIR, 64 samples a call

| taps | c | block2 | block4 | auto | transposed | fft | ola | regret |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 8 | 0.55 | 0.76 | 0.81 | 0.76 | 1.60 |  |  | 13.2% |
| 16 | 1.43 | 1.72 | 2.16 | 2.16 | 3.50 |  |  | 25.9% |
| 31 | 2.92 | 3.36 | 5.13 | 5.12 | 9.23 |  |  | 59.6% |
| 64 | 7.02 | 9.00 | 11.00 | 11.01 | 26.07 | 10.98 | 88.29 | 36.8% |
| 128 | 15.45 | 19.02 | 12.92 | 12.91 | 82.42 | 12.92 | 223.27 | 0.0% |
| 256 | 35.08 | 21.43 | 17.78 | 17.80 | 308.21 | 17.63 | 616.22 | 0.1% |
| 512 | 76.96 | 43.43 | 35.51 | 35.56 | 1235.98 | 35.30 | 1896.24 | 0.1% |
| 1024 | 159.02 | 87.26 | 71.06 | 70.97 | 5012.84 | 69.91 | 6432.47 | 0.0% |

## AArch64, FIR, 1024 samples a call

| taps | c | block2 | block4 | auto | transposed | fft | ola | regret |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 8 | 0.46 | 0.44 | 0.45 | 0.44 | 1.47 |  |  | 0.0% |
| 16 | 1.24 | 0.98 | 0.87 | 0.87 | 2.86 |  |  | 0.0% |
| 31 | 2.68 | 1.99 | 1.98 | 1.98 | 6.57 |  |  | 0.0% |
| 64 | 6.71 | 4.29 | 4.24 | 4.24 | 9.73 | 10.62 | 20.70 | 0.1% |
| 128 | 14.87 | 9.49 | 9.04 | 9.04 | 15.89 | 16.32 | 27.10 | 0.0% |
| 256 | 34.06 | 20.13 | 17.73 | 17.70 | 40.35 | 20.91 | 52.52 | 0.0% |
| 512 | 75.05 | 41.52 | 36.12 | 36.12 | 124.81 | 43.86 | 118.44 | 0.0% |
| 1024 | 155.44 | 84.07 | 73.23 | 73.17 | 428.21 | 73.06 | 400.96 | 0.0% |

## AArch64, FIR, 8192 samples a call

| taps | c | block2 | block4 | auto | transposed | fft | ola | regret |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 8 | 0.46 | 0.42 | 0.43 | 0.42 | 1.47 |  |  | 0.0% |
| 16 | 1.23 | 0.93 | 0.80 | 0.80 | 2.82 |  |  | 0.0% |
| 31 | 2.69 | 1.89 | 1.80 | 1.80 | 6.42 |  |  | 0.0% |
| 64 | 6.73 | 4.07 | 3.84 | 3.84 | 8.87 | 8.54 | 16.62 | 0.1% |
| 128 | 14.85 | 9.02 | 7.88 | 7.87 | 12.23 | 9.45 | 19.00 | 0.0% |
| 256 | 33.99 | 19.11 | 15.81 | 15.80 | 25.01 | 11.38 | 22.39 | 0.0% |
| 512 | 75.05 | 39.34 | 31.74 | 32.11 | 59.83 | 12.92 | 33.35 | 1.2% |
| 1024 | 155.15 | 79.73 | 63.96 | 63.57 | 161.18 | 19.51 | 66.01 | 0.0% |

## AArch64, biquad cascades, 1024 samples a call, df2t

| sections | c | sample | section |
| --- | --- | --- | --- |
| 1 | 2.20 | 2.22 | 2.22 |
| 4 | 3.99 | 3.99 | 8.09 |
| 8 | 7.40 | 7.60 | 15.96 |
| 16 | 18.81 | 17.25 | 31.70 |

## What the runs show

- Strict `@fir` was well under the scalar C from 128 taps on both machines.
- At 64 samples a call the C was faster with 8 to 64 taps on AArch64, and with
  16 and 64 taps on x86-64.
- `auto` was the fastest strict form, or within 1.5%, for 128 taps and more on
  AArch64. On x86-64 it was up to 11% above.
- Short calls are the weak case: at 64 samples a call `auto` was up to 60%
  above the best form, with four vectors a step where two were faster.
  `block=64` asks for two.
- `fft` on 8192 sample calls was ahead of `auto` from 256 taps on both
  machines, which is why `block=` of 4096 or more selects it there. On 1024
  sample calls it was never clearly ahead, so the default waits for 1024 taps.
- `transposed` and `ola` were never the fastest form. They are never chosen.
- Both machines favoured the same forms. There is one set of constants.

## Not measured

AVX, `-march=native`, the Flow MLIR backend's speed, latency distributions,
code size, memory, cache and branch counters, banks, fixed point, the
oscillator, decimators, interpolators, and the unroll limit of 16 taps. The
cost of rounding each product on a machine that can fuse was not measured.
