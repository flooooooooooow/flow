# Inherited RLIMIT_FSIZE replay

This finite VS-09 fixture observes the file-size limit a process inherits
across exec. The observer sets a soft RLIMIT_FSIZE of 8192 before each
launch, keeps the hard limit, and restores its own limit after the spawn. A
witness calls `getrlimit` after exec and reports the soft and hard limits.

The model checks all 64 ordered public and secret pairs. The late subject
lowers the soft limit to 4096 at `(7,7)` only, with the same stdout, stderr
and status. A third subject lowers it and resets it to 8192 before the exec,
and passes. The selective mutant ignores the limits at `(7,7)` and accepts
the late subject.

Run `./flow test-scripts vs09_inherited_fsize_replay` on Linux x86-64. The check builds the
current-source compiler and a Stage-A compiler from the checked-in bootstrap
C, and runs every control under both. Set `FLOW_VS09_INHERITED_FSIZE_KEEP_EVIDENCE=1` to retain
the evidence. The compiled checker accepts `replay DIR FLOWC CC [mutant]`
with absolute paths. Status 0 means agreement, 1 means a checked difference,
and 2 means invalid or missing evidence.

The profile covers these launches on Linux x86-64 through the C backend. It
trusts the compiler, C compiler, loader, process runtime, libc, kernel,
observer, checker, model and private scratch directory. It does not cover resource limits
in general, executable bounds, or whole-language correctness.
