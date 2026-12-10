# Stage-A bootstrap regeneration

`compiler/bootstrap/flowc_seed.c` is the pinned offline seed. Its checksum and
source revision are recorded beside it. `compiler/bootstrap/flowc_stage_a.c`
is the generated snapshot for the current `compiler/src` tree.

Regeneration compiles the seed with the system C compiler, asks it to bundle
`compiler/src/main.flow`, then repeats the build until two consecutive C
outputs match. The seed remains stable while the generated snapshot changes.
The normal build uses the checked-in snapshot and needs only a C compiler.

The seed derives from Flow commit `85bc44466`, with its trailing blank line
normalized. Its SHA-256 is
`be4d6ee6f7f50c6e24832f886b726510118489f528ab979889a346ea22fd4693`.
The seed can be rotated when it can no longer compile the current compiler
sources. A rotation changes the seed, its checksum and this revision record in
one reviewed change. It must pass the same offline and fixed-point proofs as
the current seed.

Compiler source changes follow this sequence:

1. CI builds the current compiler host, self-tests the edited sources, and
   regenerates the snapshot in its checkout from the pinned seed.
2. The merge queue runs the compiler gates against that regenerated snapshot.
   Before it merges another compiler-source change, CI verifies that the
   queue base already has a snapshot matching its compiler sources.
3. After a compiler-source merge, a trusted macOS arm64 workflow regenerates
   the snapshot and opens a pull request containing only the generated C and
   the macOS arm64 executable. A pull request opened with the workflow token
   starts no workflows, so the same job starts CI on the snapshot branch with
   `workflow_dispatch`. When that run is green, the workflow checks that the
   pull request holds exactly those two files, was opened by the workflow,
   and still has the commit CI tested. It then enqueues the snapshot pull
   request at the front of the merge queue, or at the back when the token
   may not jump. No review is requested (#1854). The main queue is
   configured to merge one pull request per group, so the generated snapshot
   passes its checks and merges by itself.
4. The base check then allows the next compiler-source change to merge.

This keeps generated files out of compiler-source pull requests while keeping
the checked-in snapshot current on `main`. Merge-group checks remain required.
The workflow does not push directly to `main`.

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

## macOS check on a local Mac

GitHub Actions no longer runs macOS jobs for pull requests or the merge queue.
Linux CI regenerates the Stage-A C from the pinned seed and uploads its
checksum as the `bootstrap-sha-ubuntu-24.04` artifact. The macOS check runs on
a Mac that belongs to the maintainers:

```bash
./compiler/scripts/bootstrap_from_c.sh
env -u FLOWC_IN -u FLOWC_OUT "$(./flow tool compiler/scripts/flowc_host.flow)"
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
- [ ] Gate compiler-source merge groups on the base snapshot being current.
- [ ] Open a generated-snapshot pull request after each compiler-source merge.
- [ ] Configure the main merge queue to merge one pull request per group.
- [ ] Prove two independent compiler-source pull requests can pass through the
      queue without generated-file edits or hand conflict resolution.
- [ ] Compare regenerated output on Linux and macOS.
- [ ] Update contributor and release instructions after the workflow is green.
