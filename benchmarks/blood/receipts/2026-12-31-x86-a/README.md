# Paired runs on x86-64, 31 December 2026

Two runs of [the comparison workflow](https://github.com/flooooooooooow/flow/blob/main/.github/workflows/blood-comparison.yml)
on GitHub's hosted runners. Both landed on an AMD EPYC 9V74. The second run is
in [2026-12-31-x86-b](../2026-12-31-x86-b).

Each cell is the median of Flow's time over Blood's in 20 alternating pairs.
Under 1, Flow is ahead. The 95% interval left out 1 in every cell, and the two
runs name the same leader in every row.

| Workload | C, run a | C, run b | MLIR, run a | MLIR, run b |
| --- | ---: | ---: | ---: | ---: |
| Regex, 50 MB log | 0.920 | 0.913 | 0.566 | 0.569 |
| `-c ERROR`, 50 MB log | 1.328 | 1.263 | 1.151 | 1.101 |
| `select`, 14 MB of NDJSON | 1.101 | 1.070 | 0.898 | 0.871 |
| `select`, 15 MB array | 1.119 | 1.078 | 0.939 | 0.899 |
| Walk of the 3.3 MB document | 1.049 | 1.045 | 1.037 | 1.040 |
| 2,000,000 decimals | 0.763 | 0.750 | 0.714 | 0.709 |
| The decimals, 20 passes | 1.163 | 1.163 | 1.082 | 1.083 |

Times include starting the program and loading the file. In the decimals row
Flow maps the file and Blood reads it into a buffer. Over 20 passes the loading
is a small part, so that row compares the parsers.

The Flow JSON walk program has changed since these runs. It now hashes with the
same byte loop as Blood and decodes escaped strings into a buffer first. The
"Walk of the 3.3 MB document" row predates that change and needs a new run.

The runner is a shared machine. Contention can correlate successive pairs, so
the intervals are descriptive.

## Reproduction

- Flow 7a71a0d158a62abfb9ba97294a6cabeab804e230, compiler, programs and
  harness. C through GCC 15.2.0, MLIR through LLVM 22.1.8.
- Blood 0.0.28, the released linux x86_64 build. Its `bgrep` and `bjq` are from
  anomalyco/blood c3b7430d145ebedb7248e0b92a86780d14c8c211, and its drivers from
  anomalyco/blood-benchmarks 063b003.
- Both sides are built for x86-64-v3.
- Run a: 19:59 UTC, [log](https://github.com/flooooooooooow/flow/actions/runs/53029115377).
  Run b: 20:05 UTC, [log](https://github.com/flooooooooooow/flow/actions/runs/53030237800).

To repeat it, start the workflow by hand.
