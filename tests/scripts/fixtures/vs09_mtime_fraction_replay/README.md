# Modification-time fraction replay

This finite VS-09 fixture observes the fraction of a file modification time.
The writer sets 1700000000 seconds and 123456789 nanoseconds with
`futimens`. A fresh witness process takes the complete time with `lstat`
before it reads any byte, and reports it with the inode identity, size, mode
and bytes.

The model checks all 64 ordered public and secret pairs. The late writer
sets 987654321 nanoseconds at `(7,7)` only. Further writers change the
seconds, substitute a symbolic link, replace the inode or remove the file,
and each is rejected. A writer that changes the fraction and restores it
passes. The selective mutant is a seconds-only observer at `(7,7)` and
accepts the late writer. The check first stores both fractions in the scratch
directory and skips when either does not read back exactly.

Run `./flow test-scripts vs09_mtime_fraction_replay` on Linux x86-64. The check builds the
current-source compiler and a Stage-A compiler from the checked-in bootstrap
C, and runs every control under both. Set `FLOW_VS09_MTIME_FRACTION_KEEP_EVIDENCE=1` to retain
the evidence. The compiled checker accepts `replay DIR FLOWC CC [mutant]`
with absolute paths. Status 0 means agreement, 1 means a checked difference,
and 2 means invalid or missing evidence.

The profile covers these launches on Linux x86-64 through the C backend. It
trusts the compiler, C compiler, loader, process runtime, libc, kernel,
observer, checker, model and private scratch directory. It covers one time field\non one mount. It does not cover elapsed time, timing channels, other\nmetadata, other filesystems, or whole-language correctness.
