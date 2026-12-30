# Sparse-layout replay

This finite VS-09 fixture observes the difference between allocated zeros
and a hole in a file whose bytes are equal. The writer creates a private
three-page file with fixed nonzero pages 0 and 2. A clean writer writes page
1 as zeros. A fresh witness process reports `SEEK_DATA(P)` and
`SEEK_HOLE(P)` in pages, then the size, mode and bytes.

The model checks all 64 ordered public and secret pairs. The late writer
leaves page 1 out at `(7,7)` only, which moves `SEEK_DATA(P)` from P to 2P.
Further writers change the bytes, the size or the mode, or substitute a
symbolic link for the path, and each is rejected. The selective mutant
ignores the observation at `(7,7)` and accepts the late writer. The check
first writes both layouts in the scratch directory and skips when the
filesystem does not tell them apart.

Run `./flow test-scripts vs09_sparse_layout_replay` on Linux x86-64. The check builds the
current-source compiler and a Stage-A compiler from the checked-in bootstrap
C, and runs every control under both. Set `FLOW_VS09_SPARSE_LAYOUT_KEEP_EVIDENCE=1` to retain
the evidence. The compiled checker accepts `replay DIR FLOWC CC [mutant]`
with absolute paths. Status 0 means agreement, 1 means a checked difference,
and 2 means invalid or missing evidence.

The profile covers these launches on Linux x86-64 through the C backend. It
trusts the compiler, C compiler, loader, process runtime, libc, kernel,
observer, checker, model and private scratch directory. It covers one private\nfilesystem and this three-page layout. It does not cover disk usage, other\nfilesystems, timing, or whole-language correctness.
