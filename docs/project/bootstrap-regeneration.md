# Stage-A bootstrap regeneration

`compiler/bootstrap/flowc_seed.c` is the pinned offline seed. Its checksum and
source revision are recorded beside it. `compiler/bootstrap/flowc_stage_a.c`
is the generated snapshot for the current `compiler/src` tree.

Regeneration compiles the seed with the system C compiler, asks it to bundle
`compiler/src/main.flow`, then repeats the build until two consecutive C
outputs match. The seed remains stable while the generated snapshot changes.
The normal build uses the checked-in snapshot and needs only a C compiler.

The seed derives from Flow commit `30698a195`, with its trailing blank lines
normalized. Its SHA-256 is
`4a712e1993558ff99d9819b8c41ba2193664a2e94410a96c8fadf7a2790a7674`.
It replaced the seed from `85bc44466` on 2026-12-31. That one could write at
most 4 MiB of C, and the compiler had reached 4,187,732 bytes. This one can
write 64 MiB. The old seed built it.
The seed can be rotated when it can no longer compile the current compiler
sources. A rotation changes the seed, its checksum and this revision record in
one reviewed change. It must pass the same offline and fixed-point proofs as
the current seed.

Compiler source changes follow this sequence:

1. CI builds the current compiler host, self-tests the edited sources, and
   regenerates the snapshot in its checkout from the pinned seed.
2. The merge queue runs the compiler gates against that regenerated snapshot.
   The snapshot checked in on `main` plays no part, so compiler-source
   changes merge one after another, or several in one group.
3. After a compiler-source merge, a trusted Linux workflow regenerates the
   snapshot and opens a pull request containing only the generated C and its
   source stamp. A newer merge cancels a run still in progress, and the
   workflow closes any older snapshot pull request before it opens a new one:
   the latest sources win. GitHub holds the workflow runs of a pull request
   opened with the workflow token until someone with write access approves
   them, so the same job approves the runs of the pull request it has just
   opened. The queue keeper requests a place in the queue when checks are
   green. That request needs the
   [`QUEUE_KEEPER_TOKEN` secret](queue-keeper.md#the-token), which only the
   owner can create. Until it exists, a person queues the snapshot. The keeper
   only asks for a pull request that the workflow opened from a snapshot
   branch and that holds only those files. No review is requested (#1854).
   If GitHub refuses it, a maintainer can
   [queue the snapshot manually](queue-keeper.md#manual-snapshot-recovery).
4. CI fails any other pull request that changes the snapshot or its stamp.
   The label `changes-snapshot`, set by the owner, lifts that check for a
   snapshot made by hand while the workflow is broken.

Between steps 2 and 3 the snapshot on `main` is older than `compiler/src`.
The source hash stamp below makes that safe. Lean 4 keeps its `stage0`
sources the same way: checked in, refreshed by CI on the main branch, and
closed to ordinary pull requests.

Until December 2026 the merge queue held every compiler-source change until
the snapshot on its base was current, and merged one pull request per group.
A stale snapshot then ejected compiler and workflow changes alike. On
2026-12-09, 13 of 21 merge-queue runs failed, most of them for that reason.
The decision to drop that gate is recorded in `Questions.md`.

Merge-group checks remain required. The workflow does not push directly to
`main`.

## The source hash stamp

Between a compiler-source merge and its snapshot pull request, the snapshot
on `main` is older than `compiler/src`. The stamp
`compiler/bootstrap/flowc_stage_a.srchash` lets the `flow` command see that.
It holds the hash of the `compiler/src` tree the snapshot was generated from.

The hash is the output of this pipeline, run from the repository root:

```bash
(cd compiler/src && LC_ALL=C && cksum *.flow) | cksum
```

The inner `cksum` prints one line for each `compiler/src/*.flow`, in byte
order of the file names: the POSIX CRC, the length in bytes and the name. The
outer `cksum` prints the CRC and length of those lines, and that pair is the
stamp. The hash reads file content and names only. It is the same on macOS
and Linux, in a clone, a tarball or a copied tree. `flowc_src_hash` in
`tools/flow_cli/flowc_build.flow` computes the same value in Flow.

`bootstrap_from_c.sh --regen` writes the stamp when it rewrites the snapshot.
`--verify` fails when the stamp is not the hash of the current `compiler/src`.
The snapshot pull request carries the stamp with the generated C. The
executable `compiler/bootstrap/flowc_stage_a` is no longer tracked. Nothing
read it, and it changed in 66 of 300 merges.

The `flow` command compares the hash of `compiler/src` with the stamp each
time it needs a compiler:

- When they are equal, it uses `compiler/build/flowc_bootstrap`, built with
  `cc` from the snapshot.
- When they differ, it prints
  `ensure_flowc: compiler/src differs from the Stage-A snapshot; building flowc from it`,
  builds a compiler from the current `compiler/src` with the snapshot
  compiler, and uses that. The build is cached in
  `compiler/build/flowc_host/<key>/flowc`, so it runs once for each state of
  the sources.

This applies to `flow run`, `flow compile`, `flow test-lang`, `flow tool`
and the other commands that compile a program. A local edit under
`compiler/src` and a lagging snapshot on `main` are handled the same way.
`flow tool` falls back to the snapshot compiler when the current sources do
not build, so the tools that repair the tree still run.

The `flow` command itself is always built with the snapshot compiler. The
compiler gates under `compiler/scripts` (`parity_*.flow`, `self_host_full.flow`
and the others that call `pl_flowc` or `gl_flowc_cached`) test the snapshot
and keep using `compiler/build/flowc_bootstrap`. A checkout that has no stamp
uses the earlier rule: uncommitted changes under `compiler/src` in a git work
tree, or file times outside one.

The stamp detects drift. The proof that the snapshot matches `compiler/src`
is still the byte comparison in `--verify`.

## The source hash stamp

Between a compiler-source merge and its snapshot pull request, the snapshot
on `main` is older than `compiler/src`. The stamp
`compiler/bootstrap/flowc_stage_a.srchash` lets the `flow` command see that.
It holds the hash of the `compiler/src` tree the snapshot was generated from.

The hash is the output of this pipeline, run from the repository root:

```bash
(cd compiler/src && LC_ALL=C && cksum *.flow) | cksum
```

The inner `cksum` prints one line for each `compiler/src/*.flow`, in byte
order of the file names: the POSIX CRC, the length in bytes and the name. The
outer `cksum` prints the CRC and length of those lines, and that pair is the
stamp. The hash reads file content and names only. It is the same on macOS
and Linux, in a clone, a tarball or a copied tree. `flowc_src_hash` in
`tools/flow_cli/flowc_build.flow` computes the same value in Flow.

`bootstrap_from_c.sh --regen` writes the stamp when it rewrites the snapshot.
`--verify` fails when the stamp is not the hash of the current `compiler/src`.
The snapshot pull request carries the stamp with the generated C and the
executable.

The `flow` command compares the hash of `compiler/src` with the stamp each
time it needs a compiler:

- When they are equal, it uses `compiler/build/flowc_bootstrap`, built with
  `cc` from the snapshot.
- When they differ, it builds a compiler from the current `compiler/src` with the snapshot
  compiler, and uses that. The build is cached in
  `compiler/build/flowc_host/<key>/flowc`, so it runs once for each state of
  the sources.

This applies to `flow run`, `flow compile`, `flow test-lang`, `flow tool`
and the other commands that compile a program. A local edit under
`compiler/src` and a lagging snapshot on `main` are handled the same way.
`flow tool` falls back to the snapshot compiler when the current sources do
not build, so the tools that repair the tree still run.

The `flow` command itself is always built with the snapshot compiler. The
compiler gates under `compiler/scripts` (`parity_*.flow`, `self_host_full.flow`
and the others that call `pl_flowc` or `gl_flowc_cached`) test the snapshot
and keep using `compiler/build/flowc_bootstrap`. A checkout that has no stamp
uses the earlier rule: uncommitted changes under `compiler/src` in a git work
tree, or file times outside one.

The stamp detects drift. The proof that the snapshot matches `compiler/src`
is still the byte comparison in `--verify`.

## macOS check on a local Mac

GitHub Actions no longer runs macOS jobs for pull requests or the merge queue.
Linux CI regenerates the Stage-A C from the pinned seed and uploads its
checksum as the `bootstrap-sha-ubuntu-24.04` artifact. The macOS check runs on
a Mac that belongs to the maintainers:

```bash
./compiler/scripts/bootstrap_from_c.sh
env -u FLOWC_IN -u FLOWC_OUT "$(flow tool compiler/scripts/flowc_host.flow)"
./compiler/scripts/bootstrap_from_c.sh --regen
shasum -a 256 compiler/bootstrap/flowc_stage_a.c
```

The checksum must equal the one in the Linux artifact for the same commit. The
tag-only release workflows still build on macOS.

## Work plan for issue #1576

- [x] Pin a local seed and record its revision and checksum.
- [ ] Regenerate from the seed and prove seed-to-stage1 and stage1-to-stage2
      byte convergence.
- [ ] Regenerate the snapshot in compiler-source CI before building cached
      compiler tools.
- [x] Record the compiler sources a snapshot was built from, and build the
      current compiler when the snapshot lags.
- [ ] Open a generated-snapshot pull request after each compiler-source merge.
- [ ] Prove two independent compiler-source pull requests can pass through the
      queue without generated-file edits or hand conflict resolution.
- [ ] Compare regenerated output on Linux and macOS.
- [ ] Update contributor and release instructions after the workflow is green.
