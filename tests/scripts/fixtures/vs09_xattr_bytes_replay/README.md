# Extended-attribute byte replay

This finite VS-09 fixture observes the bytes of one user extended attribute
after its writer exits. The writer creates a private file and sets
`user.vs09` to `41 00 42 43`. A fresh witness process reads it with
`getxattr` and reports the exact length and bytes, the file bytes, mode and
inode identity.

The model checks all 64 ordered public and secret pairs. The late writer
changes one attribute byte at `(7,7)` only. Further writers leave the
attribute absent, set it empty, move the NUL, add one byte, or substitute a
symbolic link for the path, and each is rejected. The selective mutant
ignores the observation at `(7,7)` and accepts the late writer. The check
skips when the scratch filesystem has no `user.*` attributes.

Run `./flow test-scripts vs09_xattr_bytes_replay` on Linux x86-64. The check builds the
current-source compiler and a Stage-A compiler from the checked-in bootstrap
C, and runs every control under both. Set `FLOW_VS09_XATTR_BYTES_KEEP_EVIDENCE=1` to retain
the evidence. The compiled checker accepts `replay DIR FLOWC CC [mutant]`
with absolute paths. Status 0 means agreement, 1 means a checked difference,
and 2 means invalid or missing evidence.

The profile covers these launches on Linux x86-64 through the C backend. It
trusts the compiler, C compiler, loader, process runtime, libc, kernel,
observer, checker, model and private scratch directory. It does not cover timestamps,\nACLs, security labels, other metadata, or whole-language correctness.
