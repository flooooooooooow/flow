# Local performance scorecards (#727)

The performance epic is a collection of separately audited comparisons. It reports no
aggregate speedup. The existing `bench_harness` measures comparable Flow,
CPython and native C subjects on the same host. The `perf_scorecard` tool
classifies **one** such result file without running any benchmark or comparing
old runs from a different CPU or operating system.

Run the tools locally from the repository root:

```sh
flow tool bench_harness --smoke --out build/perf-measurements.json
flow tool perf_scorecard build/perf-measurements.json --out build/perf-scorecard.json
flow tool perf_scorecard build/perf-measurements.json --strict
flow tool tests/scripts/perf_scorecard.flow
```

For stable results, use the normal (non-`--smoke`) benchmark harness and
repeat on a quiet system. These commands are **not** a hosted CI gate.

The output schema `flow-perf-scorecard/1` preserves `source_sha`, `os` and
`cpu`, then emits an individual classification for every workload, its timing
scope, a measured Flow/Python median ratio and any available Flow/native
ratio. Summary counts do not average unrelated workloads.

A `win` means that Flow takes at most Python's time divided by 1.05. A
`loss` means Flow takes more than 1.05 times Python's time. Between these
bounds, the performance is a `tie`, or a separate `memory_win` if observed
peak RSS is at least 5% lower for Flow. Speed comparisons require verified
semantic parity, known timing scope, at least three repetitions, positive
medians and recorded per-subject dispersion at most 10% of the median.
Missing Python subjects, unresolved parity and noisy observations remain
**unscored**; they are never quietly converted to wins.

Native tax is a second, independent dimension: a Flow/native ratio above
1.05 is marked `tax`. It is not hidden by a good Python comparison.
`--strict` fails on losses, native taxes or unscored rows. Empty input and
missing source or machine metadata are input errors. These are deterministic
classification rules; they do **not** establish statistical significance.
Threshold-adjacent observations should be re-measured.

The scorecard does not implement compiler caching, MLIR passes, memory
safety or the RT callable contracts. The respective epics remain open.
Before making any headline performance claim, inspect correctness,
measurement settings, hardware identity, and the raw per-workload result
file. Run and validate all performance data locally as required by #727.

## Build time trials, 2027-01-01 (#2593)

Raw rows are in `performance-data/2027-01-01-build-trials.csv`.

* base: Flow `e13ed33f9` (`mega/open-issues-2`), compiler and CLI built
  from that commit.
* new: Flow `35b022fc077c2730a83ac5c4c7ceb4046b223bde`, compiler and CLI
  built from that commit.
* Each side had its own tree and caches. Trials alternated base and new.
* Harness: an uncommitted probe on a temporary CI branch, described below.
  It has no commit of its own, so treat these rows as branch evidence and
  measure again with a committed harness before quoting them.
* No rival compiler was timed. There are no Apple Silicon trials.

| Workload | Host (ubuntu-24.04, 4 cpus, cc 13.3.0) | Time |
|---|---|---|
| hello | AMD EPYC 7763 | 05:29:31Z |
| audio | Intel Xeon 6975P-C | 05:44:32Z |
| compiler | Intel Xeon Platinum 8573C | 05:42:40Z |

`hello` is a print in `main`. `audio` is `examples/audio/evening_piece.flow`.
Both time `./flow compile`. `compiler` is a copy of the new commit's
`compiler/src`, compiled to C by each side's `flowc` with
`FLOWC_BUILD_ID` set. It does not include the C compiler.

Cold removes the caches and the built runtime first. Warm rebuilds with no
change. Leaf appends a function and changes its body on each trial.
Signature appends an exported function with a new name on each trial.

Milliseconds, median and 95th percentile:

| Workload | State | Trials per side | base | new |
|---|---|---|---|---|
| hello | cold | 20 | 4746 / 4787 | 2338 / 2368 |
| hello | warm | 20 | 589 / 591 | 483 / 494 |
| hello | leaf | 20 | 588 / 593 | 482 / 487 |
| hello | signature | 20 | 587 / 591 | 481 / 487 |
| audio | cold | 20 | 3733 / 3771 | 2017 / 2035 |
| audio | warm | 20 | 992 / 1004 | 916 / 925 |
| audio | leaf | 20 | 997 / 1005 | 926 / 936 |
| audio | signature | 20 | 1006 / 1020 | 934 / 947 |
| compiler | warm | 20 | 15604 / 16056 | 9936 / 10021 |
| compiler | leaf | 14 | 15760 / 16209 | 9987 / 18696 |

The compiler cold and signature states were not run: the job's time limit
was reached. The one slow `new` leaf row is the first trial, which adds a
function. That changes the signature table, so every module is emitted
again, and it took 18696 ms against a base median of 15760 ms. It is one
observation of the cost of a signature change.
