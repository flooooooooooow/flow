# The CI pipeline

How checks are split, stored and shared when many changes arrive together.
The runners and the queue are described in [CI runners](ci-runners.md).

Numbers on this page come from 1,000 workflow runs between 2026-12-31 13:31
and 2027-01-01 00:45 UTC, with `main` at `99eecf45da34`, and from the history
of `main` between 2026-11-01 and `663e27b1c`.

## Where the time goes

Every full run builds and runs every program again. Most of that work repeats
an earlier run exactly.

Each recorded program has a digest of the MLIR that flowc emits for it. In
229 commits that changed `compiler/src`:

| Programs whose MLIR changed | |
|---|---|
| Median commit | 0 of 2,823 |
| Mean commit | 5.5 of 2,823 |
| Commits that changed none | 178 of 229 |

The compiler changes often. Its output for a given program rarely does. So a
result should be kept under the program's own inputs, where a new compiler
alone does not discard it.

## The four parts

**1. Build the compiler once.** The `changes` job builds flowc for a commit
and every other job restores it. See "The build cache" in
[CI runners](ci-runners.md).

**2. Ask before running.** Emitting the C and the MLIR for a program is quick.
Compiling and running them is slow. A check emits first, hashes the text with
everything else that could change the result, and looks the hash up. When the
hash is known, the recorded result is used.

**3. Share results through `main`.** Runs on `main` store results. Pull
requests and queue batches read them. GitHub keeps a cache saved by a pull
request inside that pull request, so a branch cannot hand `main` a result.

**4. Test batches beside each other.** The merge queue tests up to three
batches at once, each on top of the ones before it.

## What keeps reuse honest

- The key holds the program, its emitted C and MLIR, the files beside it, the
  runtime, the tool versions and the machine image.
- Only a pass is reused. A failure always runs again.
- One program in ten runs again whatever its key says. The run number picks
  which, so every program runs at least once in ten numbered runs. A result
  that moved is reported as a warning on the run.
- A new runner image changes every key, so the whole corpus runs again.
- The seed job builds the compiler from the pinned seed with no cache.

## State

| Check | Reuse |
|---|---|
| MLIR against C, six shards | yes, `--reuse` in `compiler/scripts/mlir_vs_c.flow` |
| Biology corpus | no. Runs in parts beside each other |
| Corpus parity | no |
| Language tests | no |
| Script tests | no. Each drives tools, so its inputs are harder to name |

The next step is to move the key and lookup into one shared module and use it
for corpus parity, the biology corpus and the language tests, in that order.

## One repository or several

The compiler, the standard library and the tests stay in one repository.

Of 707 commits on `main` that changed files, 315 changed `compiler/`. Of
those, 248 also changed another part of the tree:

| Changed together with `compiler/` | Commits |
|---|---|
| `tests/` | 224 |
| `docs/` | 169 |
| `tools/` and `scripts/` | 38 |
| `lib/` and `runtime/` | 37 |
| `examples/`, `benchmarks/` and `demos/` | 32 |

With submodules each of those 248 changes would need a pull request in every
repository it touches and another to move the pin. Between them, `main` would
hold a compiler and tests that do not match. The queue could not test the
pieces as one change. A submodule also gives no speed of its own: the same
programs still have to be checked against the new compiler.

A part can move out when it changes alone and has its own release. The
packages in `registry/` meet that test: 5 commits, none with the compiler.
They should be consumed by version, through the package manager. Flow then
checks a pinned set of them on `main`.
