# Inherited umask replay

This finite VS-09 fixture observes the file mode that a process creates
after it inherits a umask across exec. The observer sets umask 022 before
each launch and restores its own mask right after the spawn. The subject
execs a witness that creates one file with a 0666 request, writes `fixed`,
and prints `ok`.

The model checks all 64 ordered public and secret pairs. The clean subject
leaves the mask alone and every file has mode 0644. The late subject sets
077 at `(7,7)` only, which gives mode 0600 with the same bytes, stdout,
stderr and status. A third subject sets 077 and restores 022 before the
exec, and passes. The selective mutant ignores the mode at `(7,7)` and
accepts the late subject.

Run `./flow test-scripts vs09_inherited_umask_replay` on Linux x86-64. The
check builds the current-source compiler and a Stage-A compiler from the
checked-in bootstrap C, and runs every control under both. Set
`FLOW_VS09_INHERITED_UMASK_KEEP_EVIDENCE=1` to retain the evidence. The
compiled checker accepts `replay DIR FLOWC CC [mutant]` with absolute
paths. Status 0 means agreement, 1 means a checked difference, and 2 means
invalid or missing evidence.

The profile covers these launches on Linux x86-64 through the C backend. It
trusts the compiler, C compiler, loader, process runtime, libc, kernel,
observer, checker, model and private scratch directory. It does not cover
filesystem semantics in general, default ACLs, or whole-language
correctness.
