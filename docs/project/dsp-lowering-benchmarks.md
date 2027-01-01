# DSP lowering benchmarks

One run of `./flow tool fir_bench`. Nanoseconds per input sample, best of five,
single thread, `f32`, mono. Lower is faster.

| | |
| --- | --- |
| Flow compiler and harness | built from this checkout, the tree of `7862adc85` (run as probe commit `55130f634`) |
| C compiler | cc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0, `-O3` |
| Machine | Linux x86_64, GitHub hosted runner, CPU model not recorded |
| Time | 2027-01-01T05:47:08Z |
| Run | https://github.com/flooooooooooow/flow/actions/runs/53096104392 |

`c` is a scalar C filter: history copied ahead of the block, one loop over
taps, `restrict`. The C compiler may vectorize it without reordering sums.
`auto` is what `@fir` chose. `fft` is `relaxed`; its times at 64 and 1024
samples are the direct fallback when the call is short. One run on a shared
machine: compare within it. Absolute times differed between runners.

## FIR, 64 samples a call

| taps | c | block1 | block2 | block4 | auto | fft |
| --- | --- | --- | --- | --- | --- | --- |
| 8 | 0.80 | 1.01 | 0.97 | 1.03 | 0.98 |  |
| 16 | 1.77 | 2.25 | 2.35 | 2.70 | 2.70 |  |
| 31 | 5.08 | 5.89 | 4.46 | 5.60 | 5.59 |  |
| 64 | 11.84 | 13.41 | 10.12 | 13.60 | 13.61 | 13.65 |
| 128 | 28.64 | 30.05 | 17.63 | 11.04 | 11.03 | 11.01 |
| 256 | 62.07 | 65.93 | 36.66 | 21.73 | 21.59 | 21.69 |
| 512 | 131.52 | 136.30 | 74.91 | 42.40 | 42.46 | 43.20 |
| 1024 | 268.49 | 277.18 | 147.11 | 84.23 | 84.35 | 84.39 |

## FIR, 1024 samples a call

| taps | c | block1 | block2 | block4 | auto | fft |
| --- | --- | --- | --- | --- | --- | --- |
| 8 | 0.62 | 0.56 | 0.55 | 0.55 | 0.55 |  |
| 16 | 1.46 | 1.57 | 1.39 | 1.27 | 1.27 |  |
| 31 | 4.76 | 5.50 | 3.29 | 2.37 | 2.37 |  |
| 64 | 11.33 | 11.69 | 7.47 | 5.05 | 5.06 | 31.48 |
| 128 | 27.11 | 27.56 | 16.30 | 10.41 | 10.25 | 38.89 |
| 256 | 60.86 | 62.08 | 34.33 | 21.27 | 21.28 | 61.86 |
| 512 | 130.18 | 131.54 | 70.64 | 43.43 | 43.30 | 84.77 |
| 1024 | 264.53 | 268.23 | 141.95 | 87.10 | 86.89 | 87.15 |

## FIR, 8192 samples a call

| taps | c | block1 | block2 | block4 | auto | fft |
| --- | --- | --- | --- | --- | --- | --- |
| 8 | 0.64 | 0.54 | 0.52 | 0.52 | 0.52 |  |
| 16 | 1.48 | 1.52 | 1.33 | 1.19 | 1.19 |  |
| 31 | 4.77 | 4.95 | 3.19 | 2.17 | 2.18 |  |
| 64 | 11.33 | 11.52 | 7.16 | 4.52 | 4.53 | 25.09 |
| 128 | 27.08 | 27.23 | 15.65 | 9.24 | 9.06 | 28.80 |
| 256 | 60.81 | 61.10 | 32.64 | 18.17 | 18.15 | 32.51 |
| 512 | 129.40 | 130.24 | 67.20 | 36.78 | 36.78 | 40.09 |
| 1024 | 264.45 | 264.89 | 135.07 | 73.16 | 73.21 | 49.02 |

## Biquad cascades, 1024 samples a call, df2t

| sections | c | sample | section |
| --- | --- | --- | --- |
| 1 | 3.40 | 3.17 | 3.17 |
| 4 | 4.76 | 4.80 | 12.56 |
| 8 | 10.79 | 11.61 | 26.85 |
| 16 | 26.13 | 30.65 | 53.75 |

## Where C wins

- FIR at 64 samples a call with 8 to 64 taps. At 16 taps, 1.77 against 2.70.
- Biquad cascades of 4 sections and more. At 16 sections, 26.13 against 30.65.

## What the run changed

- `fft` is now automatic only at 1024 taps. At 512 and below `block` was equal
  or faster. Between 512 and 1024 nothing was measured.
- Four vectors a step from 16 taps was already in this run. At 64 samples a
  call with 16 to 64 taps, two vectors were faster (`block2`). The tap count
  alone cannot choose both.
- Biquads default to `order=sample`.

## Not measured

AArch64, AVX, `-march=native`, latency distributions, code size, cache and
branch counters, more than one channel, decimators and interpolators, and the
unroll limit of 16 taps.
