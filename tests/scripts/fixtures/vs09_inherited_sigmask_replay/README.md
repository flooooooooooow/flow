# Inherited signal-mask replay

This finite VS-09 fixture observes the signal mask a process inherits
across exec. The observer sets an empty mask before each launch and restores
its own mask after the spawn. A witness queries the mask after exec with
`sigprocmask` and `sigismember`. No signal is ever sent.

The model checks all 64 ordered public and secret pairs. The late subject
blocks SIGUSR1 at `(7,7)` only, with the same stdout, stderr and status. A
third subject blocks it and clears it before the exec, and passes. The
selective mutant ignores the mask at `(7,7)` and accepts the late subject.

Run `./flow test-scripts vs09_inherited_sigmask_replay` on Linux x86-64. The check builds the
current-source compiler and a Stage-A compiler from the checked-in bootstrap
C, and runs every control under both. Set `FLOW_VS09_INHERITED_SIGMASK_KEEP_EVIDENCE=1` to retain
the evidence. The compiled checker accepts `replay DIR FLOWC CC [mutant]`
with absolute paths. Status 0 means agreement, 1 means a checked difference,
and 2 means invalid or missing evidence.

The profile covers these launches on Linux x86-64 through the C backend. It
trusts the compiler, C compiler, loader, process runtime, libc, kernel,
observer, checker, model and private scratch directory. It does not cover signal
delivery or disposition, executable bounds, or whole-language correctness.
