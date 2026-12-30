# Inherited FD_CLOEXEC replay

This finite VS-09 fixture observes whether a descriptor survives exec. The
subject duplicates `/dev/null` to descriptor 9 and execs a witness. The
witness calls `fcntl(9, F_GETFD)`, separates `EBADF` from presence, and
compares the identity of an open descriptor with `/dev/null`.

The model checks all 64 ordered public and secret pairs. The late subject
sets FD_CLOEXEC at `(7,7)` only, with the same stdout, stderr and status. A
subject that sets it in every launch is the both-closed control and differs
64 times. A subject that sets and clears it before the exec passes. The
selective mutant ignores the descriptor at `(7,7)` and accepts the late
subject.

Run `./flow test-scripts vs09_inherited_cloexec_replay` on Linux x86-64. The check builds the
current-source compiler and a Stage-A compiler from the checked-in bootstrap
C, and runs every control under both. Set `FLOW_VS09_INHERITED_CLOEXEC_KEEP_EVIDENCE=1` to retain
the evidence. The compiled checker accepts `replay DIR FLOWC CC [mutant]`
with absolute paths. Status 0 means agreement, 1 means a checked difference,
and 2 means invalid or missing evidence.

The profile covers these launches on Linux x86-64 through the C backend. It
trusts the compiler, C compiler, loader, process runtime, libc, kernel,
observer, checker, model and private scratch directory. It does not cover descriptor\nsemantics in general, executable bounds, or whole-language correctness.
