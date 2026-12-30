# Symlink-target byte replay

This finite VS-09 fixture observes the raw bytes of a symbolic link target
when following the link gives the same file. `base-a` and `base-b` are hard
links to one regular file and have names of equal length. The writer creates
`link` pointing at `base-a`. A fresh witness process reports the `readlink`
bytes and length, both device and inode identities, the file bytes and mode.

The model checks all 64 ordered public and secret pairs. The late writer
points at `base-b` at `(7,7)` only. Further writers leave a dangling link, a
regular file, a longer spelling of the same target, no link, or a link to a
different file with equal bytes, and each is rejected. The selective mutant
ignores the observation at `(7,7)` and accepts the late writer.

Run `./flow test-scripts vs09_symlink_target_replay` on Linux x86-64. The check builds the
current-source compiler and a Stage-A compiler from the checked-in bootstrap
C, and runs every control under both. Set `FLOW_VS09_SYMLINK_TARGET_KEEP_EVIDENCE=1` to retain
the evidence. The compiled checker accepts `replay DIR FLOWC CC [mutant]`
with absolute paths. Status 0 means agreement, 1 means a checked difference,
and 2 means invalid or missing evidence.

The profile covers these launches on Linux x86-64 through the C backend. It
trusts the compiler, C compiler, loader, process runtime, libc, kernel,
observer, checker, model and private scratch directory. It does not cover link\ntraversal, races, timestamps, other metadata, other platforms, or\nwhole-language correctness.
