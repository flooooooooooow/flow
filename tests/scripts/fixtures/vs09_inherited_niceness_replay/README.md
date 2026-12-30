# Inherited niceness replay

This finite VS-09 fixture observes the niceness a process inherits across
exec. The observer measures its own baseline with `getpriority` and changes
nothing. A witness calls `getpriority` after exec.

The model checks all 64 ordered public and secret pairs. The late subject
raises its niceness by one at `(7,7)` only, with the same stdout, stderr and
status. Every other launch keeps the measured baseline. The selective mutant
ignores the value at `(7,7)` and accepts the late subject.

Run `./flow test-scripts vs09_inherited_niceness_replay` on Linux x86-64. The check builds the
current-source compiler and a Stage-A compiler from the checked-in bootstrap
C, and runs every control under both. Set `FLOW_VS09_INHERITED_NICENESS_KEEP_EVIDENCE=1` to retain
the evidence. The compiled checker accepts `replay DIR FLOWC CC [mutant]`
with absolute paths. Status 0 means agreement, 1 means a checked difference,
and 2 means invalid or missing evidence.

The profile covers these launches on Linux x86-64 through the C backend. It
trusts the compiler, C compiler, loader, process runtime, libc, kernel,
observer, checker, model and private scratch directory. It does not cover
scheduling or timing behavior, executable bounds, or whole-language correctness.
