# Inherited O_NONBLOCK replay

This finite VS-09 fixture observes a file status flag on an inherited open
file description. The subject creates a private pipe, keeps the read end at
descriptor 9, records its device and inode, and execs a witness. The witness
queries `F_GETFL` and `fstat` without reading or writing the pipe.

The model checks all 64 ordered public and secret pairs. The late subject
sets O_NONBLOCK at `(7,7)` only, with the same stdout, stderr and status. A
third subject sets and clears it before the exec, and passes. The selective
mutant ignores the flag at `(7,7)` and accepts the late subject.

Run `./flow test-scripts vs09_inherited_nonblock_replay` on Linux x86-64. The check builds the
current-source compiler and a Stage-A compiler from the checked-in bootstrap
C, and runs every control under both. Set `FLOW_VS09_INHERITED_NONBLOCK_KEEP_EVIDENCE=1` to retain
the evidence. The compiled checker accepts `replay DIR FLOWC CC [mutant]`
with absolute paths. Status 0 means agreement, 1 means a checked difference,
and 2 means invalid or missing evidence.

The profile covers these launches on Linux x86-64 through the C backend. It
trusts the compiler, C compiler, loader, process runtime, libc, kernel,
observer, checker, model and private scratch directory. It does not cover pipe I/O,\ndescriptor semantics in general, executable bounds, or whole-language correctness.
