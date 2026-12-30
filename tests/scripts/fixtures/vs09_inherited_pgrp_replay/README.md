# Inherited process-group replay

This finite VS-09 fixture observes process-group membership across exec.
The observer spawns each subject without a timeout, so the child starts in
the observer's group. A witness reports `getpgrp` and `getpid` after exec.
The observer compares them with its own group and with the child PID that
spawn returned.

The model checks all 64 ordered public and secret pairs. The late subject
calls `setpgid(0, 0)` at `(7,7)` only, with the same stdout, stderr and
status. The selective mutant ignores the group at `(7,7)` and accepts the
late subject. No signal is sent.

Run `./flow test-scripts vs09_inherited_pgrp_replay` on Linux x86-64. The check builds the
current-source compiler and a Stage-A compiler from the checked-in bootstrap
C, and runs every control under both. Set `FLOW_VS09_INHERITED_PGRP_KEEP_EVIDENCE=1` to retain
the evidence. The compiled checker accepts `replay DIR FLOWC CC [mutant]`
with absolute paths. Status 0 means agreement, 1 means a checked difference,
and 2 means invalid or missing evidence.

The profile covers these launches on Linux x86-64 through the C backend. It
trusts the compiler, C compiler, loader, process runtime, libc, kernel,
observer, checker, model and private scratch directory. It does not cover signals,\nterminals, scheduling, executable bounds, or whole-language correctness.
