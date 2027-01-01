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

Separate repositories also add no runners. GitHub sets the number of jobs that
run at once by plan: 20 on Free and 60 on Team
([limits](https://docs.github.com/en/actions/reference/limits)). Every
repository of the organisation draws on the same 20.

## What can move out

A part can move when it rarely changes with the compiler. In 714 commits since
2026-11-01, up to `main` at `01cb09b92`:

| Part | Commits | With `compiler/src` |
|---|---|---|
| `site/`, 1,002 files | 16 | 0 |
| Biology examples, 81 programs | 12 | 1 |
| `registry/` | 5 | 0 |
| `lib/stdlib` | 80 | 16 |
| `tests/scripts` | 268 | 87 |

The first three can move. The library and the tests stay.

A repository that moved is named in one pinned list: its address and a commit.
A scheduled job on `main` builds each pinned commit with the newest compiler
and opens an issue when one breaks. Updating a pin is an ordinary pull request.

A pinned list does the work of a submodule with less for an agent to handle. A
submodule has to be fetched in every worktree, starts on no branch, and needs
a second commit here for each change there.

## Many agents at once

Agents lose more time to shared files than to the repository's size. In the
same 714 commits:

| File | Commits that changed it |
|---|---|
| `docs/project/Questions.md` | 77 |
| `docs/project/CHANGELOG.md` | 73 |
| `docs/library/stdlib-api.md` | 63 |
| `docs/nav.json` | 45 |
| `tests/tools/lsp/completion.expected` | 32 |

Two agents that touch the same lines of one of these conflict, whatever else
they worked on. The cure is one file per entry, as the MLIR digests already
have. A tool joins the entries into the page. Generated pages are then written
after a merge, as the compiler snapshot is, and left out of pull requests.
