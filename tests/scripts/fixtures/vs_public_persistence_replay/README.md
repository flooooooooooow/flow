# VS-09 bounded public persistence replay

Run `./flow test-scripts vs_public_persistence_replay` from the repository
root on a Linux or Darwin host with a native C compiler. The test builds the
writer, separate reader and a source mutant with the current Flow compiler
and the existing `std.io` implementation.

The writer accepts public inputs 0 through 7 and secret inputs 0 and 1. Each
of the 16 combinations runs in a fresh writer process with absent state. The
runner waits for the writer to exit, then independently checks the exact five
file bytes and EOF against a literal model. A fresh reader gets only the
state path. The runner checks both process exits, raw stdout and empty stderr,
then checks the reader left the state bytes intact. The clean writer gives
the same observations across all eight unequal-secret pairs.

The mutation adds one conditional assignment immediately before the write.
The test repeats the entire grid with the separately compiled mutant. Both
writers acknowledge every successful write with `stored` followed by LF.
The only differing unequal-secret pair is public 7. Secret 0 persists
`P7:V` followed by LF. Secret 1 persists `P7:W` followed by LF. The change is
one byte at zero-based offset 3 and reappears in the reader's stdout.

The scratch traces bind the runner, compiler, writer and reader sources,
transitive import closure, source mutant, emitted C, native executables,
model, build configuration and ordered observations by SHA-256. The runner
compares the entire stored trace against the canonical record from the
literal model. It checks short, extra, NUL, duplicate, reordered, stale and
crossed state or trace controls. The duplicate, reordered and crossed trace
controls refresh the trace digest. The stale model control changes the
snapshot and checks that restoring the model restores the trace binding.

The result covers sequential process termination and visibility after close
on the test host, for these fixtures and this grid. The runner, compiler,
C toolchain, OS and filesystem are trusted. Timing, other sinks, concurrent
actors, filesystem failures and durability across a crash are outside the
model. All generated files live in the test's scratch directory.
