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
