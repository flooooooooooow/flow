# Bounded VS-09 shared stdout/stderr replay

Run with `CC=gcc ./flow test-scripts vs09_merged_stream_replay` on Linux
x86-64. The subject reads two ASCII digits in 0–7 from stdin and checks EOF.
It makes four checked, unbuffered two-byte writes through the POSIX C ABI.
The private model requires both separate streams, the normal exit status,
and the shared-descriptor transcript for every ordered input pair.

On each pair the separate captures are A[p]C[p] and B[p]D[p], with status
p. The shared-descriptor transcript is A[p]B[p]C[p]D[p]. A second build
changes only the fixture's swap switch. At (7,7) it writes A7C7B7D7 on the
shared descriptor while preserving both separate streams and status.
Concatenating separate captures gives the wrong order on all 64 pairs.
Selecting the merge on the command after spawn leaves the child's
already-inherited descriptors separate.

Set `FLOW_VS09_MERGED_STREAM_KEEP_EVIDENCE=1` to retain the private records.
The printed evidence directory contains a three-line tools file with the
checker, Flow compiler and C compiler paths. The independent invocation is
`CHECKER replay DIRECTORY FLOWC CC`, where DIRECTORY is one of the clean
or late subdirectories. It returns 0 for agreement, 1 for a shared
transcript mismatch, or 2 for invalid evidence. It checks fresh execution
against canonical recorded bytes and binds the subject source, emitted C,
executable, observer, model, checker source and image, both compiler images,
and recorded trace. Controls cover missing or substituted artifacts, stale
and crossed records, and a differing executable with updated digests.

This is evidence for the two fixed native executables and their 64 input
pairs. The trusted base includes the toolchain, loader, Linux descriptor
inheritance and write ordering for this single writer, libc, the observer,
the model, the checker, and a private stable evidence directory. The recorded
bindings supply byte identity under those assumptions. They leave general
source-to-executable derivation, other outputs or processes, buffering,
concurrent interleavings, timing, and hostile artifact provenance open.
