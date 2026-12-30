# Inherited regular-file cursor replay

This finite VS-09 fixture checks the observable position of a regular file
when a child inherits the parent's open file description through stdin. The
observer opens a fresh read-only descriptor at offset 2 for every launch,
binds it to fd 0 before `proc_spawn`, and restores its own fd 0 immediately
after spawn. It checks the retained descriptor after the child terminates.
Both child output channels must be empty as raw bytes and the child must
exit normally with status 0.

The model checks all 64 ordered public and secret pairs. The clean subject
consumes `public + 1` bytes. The control subject consumes one additional
byte at `(7,7)`, moving the parent-visible cursor from offset 10, with
continuation byte 71, to offset 11 at EOF. At public 6 the continuation is
a real NUL byte. Reopening the unchanged input starts at offset 0 and reads
byte 202 for every run in both lanes. An observer limited to a new open
therefore misses the extra read.

Run `./flow test-scripts vs09_inherited_cursor_replay` on Linux x86-64.
Set `FLOW_VS09_INHERITED_CURSOR_KEEP_EVIDENCE=1` to retain evidence and its
`tools.txt` paths. The compiled checker accepts `replay DIR FLOWC CC` with
absolute paths. It rechecks artifact identities, launches the bound
executable for all rows, and compares the fresh trace with persisted
evidence before reporting the model result. Status 0 means agreement,
1 means a checked difference, and 2 means invalid or missing evidence.

The profile covers these read-only regular-file launches on Linux x86-64
through the C backend. It trusts the compiler, C compiler, loader, process
runtime, libc, kernel, observer, checker, model, and private scratch
directory. Digests check artifact identity and freshly observed behavior
checks the enumerated runs. General translation correctness, descriptor
authority, non-regular inputs, concurrent file access, resource budgets,
and external provenance are outside the profile.
