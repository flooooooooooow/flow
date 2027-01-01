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

## Build time trials, second round (#2593)

Raw rows are in `performance-data/2027-01-01-second-round.csv`. The harness
is `tools/build_trials` at `448ac805c4095959819eef61490de47904d5dbb4`.

* before: `4d497d0c5` with `e8ab211ac` applied. It predates both rounds of
  #2593 and also other work merged since, so a before/after difference is not
  all #2593.
* after: `c308d4c507fa586da785a9a7f3548c093c79cc38`, and
  `f121904dc6392bb6e474cf651f2e1370e59fcabc` for the last run.
* Linux: ubuntu-24.04, 4 cpus, cc 13.3.0. macOS: macos-15, Apple M1 virtual
  machine, 3 cpus, Apple clang 17.
* No rival compiler was timed.

Milliseconds, median / 95th percentile.

| Workload | State | Trials | before | after |
|---|---|---|---|---|
| Linux hello | cold | 20 | 3291 / 3388 | 1582 / 1618 |
| Linux hello | warm | 20 | 447 / 458 | 458 / 487 |
| Linux hello | leaf | 20 | 423 / 439 | 435 / 447 |
| Linux hello | signature | 20 | 427 / 456 | 442 / 472 |
| Linux audio | cold | 20 | 3746 / 3825 | 2064 / 2117 |
| Linux audio | warm | 20 | 937 / 968 | 932 / 960 |
| Linux audio | leaf | 20 | 924 / 974 | 922 / 945 |
| Linux audio | signature | 20 | 928 / 952 | 930 / 967 |
| Linux compiler | cold | 20 | 20091 / 20181 | 17556 / 17695 |
| Linux compiler | warm | 20 | 19133 / 19212 | 11235 / 11273 |
| Linux compiler | leaf | 5 | 19108 / 19130 | 11274 / 11322 |
| macOS hello | cold | 20 | 5002 / 6668 | 2601 / 3070 |
| macOS hello | warm | 20 | 315 / 373 | 343 / 392 |
| macOS hello | leaf | 20 | 312 / 343 | 334 / 377 |
| macOS hello | signature | 20 | 305 / 333 | 330 / 426 |
| macOS audio | cold | 20 | 4497 / 5067 | 2546 / 3030 |
| macOS audio | warm | 20 | 648 / 776 | 652 / 778 |
| macOS audio | leaf | 20 | 633 / 695 | 646 / 746 |
| macOS audio | signature | 20 | 652 / 730 | 651 / 771 |
| macOS compiler | cold | 20 | 17775 / 21189 | 15544 / 17840 |
| macOS compiler | warm | 6 | 15403 / 18258 | 10108 / 11164 |

`compiler` compiles a copy of `compiler/src` to C with `flowc` and does not
include the C compiler. The others time `./flow compile`.

The 5% p95 gate passes for the compiler and for cold builds. It fails for
small warm, leaf and signature builds: macOS hello is 20 to 40 ms slower, and
Linux hello warm p95 is 6% higher. A direct A/B of the second round alone on
Linux hello gave 410 / 425 on both sides, and the first round was faster than
its own base above. The difference is not attributed.

### Parallel emission

One job against the default, same compiler, equal output:

| Machine | State | Trials | one job | default |
|---|---|---|---|---|
| Linux | cold | 20 | 20739 / 20840 | 17638 / 17729 |
| Linux | signature | 13 | 20065 / 20159 | 16177 / 16590 |
| macOS | cold | 16 | 15971 / 17205 | 13784 / 16020 |

It is on by default. The `sig-compiler` rows in the raw file are not used:
the new side reused modules that the run before it had stored.

### Split build

`FLOW_SPLIT_BUILD=1` against a whole build, Linux:

| Workload | State | Trials | whole | split |
|---|---|---|---|---|
| compiler | leaf | 10 | 60803 / 65119 | 14696 / 15035 |
| compiler | warm | 5 | 58607 / 62590 | 8561 / 8751 |
| `benchmarks/aosoa.flow` | run time of the program | 20 | 15717 / 17323 | 17781 / 18809 |

The split program ran 13% slower at the median, above the 2% limit of #2593.
The split build stays opt-in.

The link now uses ThinLTO, which inlines across the groups. macOS arm64, M4 Max,
1 January 2027, load average 10 to 110, so compare the rows and not the
seconds. Rebuild is `flow compile` of the compiler after a one-line edit, one
trial. Run time is median CPU time: the compiler compiling itself, 7 runs, and
`benchmarks/aosoa.flow`, 9 runs with `ulimit -s 65520`.

| Build | Rebuild, wall s | Compiler run time | AoSoA run time |
|---|---|---|---|
| whole | 35.8 | 1.00 | 1.00 |
| split, `FLOW_SPLIT_LTO=0` | 10.6 | 1.18 | 1.33 |
| split | 13.1 | 1.02 | 0.75 |

The split build compiles with the LLVM tree's clang, 23 here, and the whole
build with Apple's clang 17, which is part of the AoSoA difference. The compiler
row comes from the same groups linked by hand at the same import limit. Linux
has not been measured with ThinLTO.

### The C compiler's share, and native emission

Median time a C compiler was running, as a share of the whole `./flow
compile`, after the changes:

| Workload | cold | leaf | warm |
|---|---|---|---|
| Linux hello | 79% | 56% | 57% |
| Linux audio | 79% | 70% | 70% |
| macOS hello | 81% | 27% | 27% |
| macOS audio | 80% | 51% | 52% |

A whole build of the compiler spent 86% of a leaf build in the C compiler.
Native compilation does dominate, except for a tiny program on macOS.
`tools/native_emit` stays a small opt-in slice. The split build removes most
of that cost today without a second backend.

## Build time trials, third round (#2593)

Taken on 2027-01-01. Before is `4d497d0c5` with `e8ab211ac` applied. After is
`a0df89e2b` unless a line names another commit. The harness is at the same
commit as the after side. Milliseconds, median then p95. Raw rows are in
`performance-data/2027-01-01-third-round-linux.csv`,
`2027-01-01-third-round-mac.csv` and `2027-01-01-mac-switches.csv`.

Linux is an x86_64 runner with 4 cpus and gcc 13.3.0. macOS is an Apple M1
virtual machine with 3 cpus and Apple clang 17.

| Build | Trials | Before | After |
|---|---|---|---|
| Linux hello, install | 3 | 90443 / 90704 | 92708 / 93546 |
| Linux hello, cold | 10 | 3105 / 3250 | 1490 / 1513 |
| Linux hello, warm | 60 | 402 / 408 | 418 / 425 |
| Linux hello, leaf | 60 | 403 / 412 | 420 / 429 |
| Linux hello, signature | 60 | 396 / 405 | 411 / 425 |
| Linux compiler to C, cold | 5 | 20724 / 20840 | 21928 / 21945 |
| Linux compiler to C, warm | 1 | 19825 | 13660 |
| Linux flow command to C, cold | 10 | 1216 / 1221 | 1489 / 1505 |
| Linux flow command to C, warm | 10 | 1158 / 1165 | 1292 / 1295 |
| Linux flow command to C, leaf | 10 | 1160 / 1164 | 1305 / 1314 |
| macOS hello, cold | 10 | 4448 / 4850 | 2241 / 2437 |
| macOS hello, warm | 60 | 278 / 311 | 293 / 353 |
| macOS hello, leaf | 60 | 322 / 409 | 335 / 461 |
| macOS hello, signature | 60 | 301 / 368 | 318 / 378 |
| macOS audio example, warm | 40 | 905 / 1183 | 916 / 1158 |
| macOS audio example, leaf | 40 | 808 / 962 | 800 / 1013 |

The compiler and the `flow` command rows build each side's own sources, which
differ. `compiler/src` gained 8154 lines and `tools/flow_cli` 1098 between the
two commits. The slower `flow` command and cold compiler rows are not split
between the larger input and the compiler. The compiler state, which edits a
compiler source, did not run: the install state used the time limit.

Install removes everything built in the tree. Almost all of its 90 seconds is
building the compiler and the command.

### The macOS slowdown on small builds

One warm hello build on `f79fc5d20`, with one part switched off at a time, 30
trials each:

| Switched off | Median with it | Median without |
|---|---|---|
| `cc --version` | 372 | 346 |
| cache sweep | 379 | 378 |
| hashing the runtime headers | 352 | 357 |
| check reuse | 311 | 309 |
| emitted C reuse | 335 | 344 |

Apple's `/usr/bin/cc` is a stub, and `cc --version` through it takes 21 ms.
The answer is now remembered with the size and time of the compiler behind the
stub. The median gap to the before side on warm hello went from 27 ms
(`f79fc5d20`) to 15 ms (`a0df89e2b`). These are two runs on different virtual
machines. The remaining 13 to 17 ms has no known cause.

### The 5% p95 gate

Linux passes on hello warm, leaf and signature. macOS fails on hello warm
(+13%) and leaf (+13%), and passes on signature (+3%). The audio example passes
warm and is at +5.3% on leaf.

### Peak memory

Linux, each build in its own cgroup with no swap, `a0df89e2b`.

| Build | Peak | Smallest limit that built |
|---|---|---|
| hello, cold | 113 MB | 128 MB. Killed at 96 MB |
| compiler to C, 1 job | 1144 MB | 1280 MB. Killed at 1 GB |
| compiler to C, 4 or 8 jobs | 1186 MB | 1536 MB |

The budget is 128 MB for a small program and 1.5 GB for the compiler itself.
At a 1280 MB limit the default run peaked at 1145 MB, the same as one job.

A CPU quota on the same runner (`250eef66d`) gave these job counts of 8 asked:
50% gave 1, 150% gave 2, 200% gave 2, 300% gave 3, no quota gave 4.

### Lowering

The before side emits in one process, so its profile counts all of it.
Lowering took 2.9 ms of a 17.0 s cold compiler build, and 0.3 ms of a 1.2 s
cold build of the `flow` command. That is under 0.1%, far below the 10% that
would justify lowering by strongly connected component. It is not built. Here
"lowering" is the profile's phase: proof erasure, refusal of unsupported nodes
and plan selection.

### Split build

It stays opt-in (`FLOW_SPLIT_BUILD=1`). The 13% slowdown of the second round was
without ThinLTO. With it, macOS is within 2% on the compiler. See
[Split build](#split-build).
