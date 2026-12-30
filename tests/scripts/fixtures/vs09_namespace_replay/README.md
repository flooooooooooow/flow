# Bounded transient namespace replay

Run `./flow test-scripts vs09_namespace_replay` on Linux x86-64 with a native
C compiler, `cat`, and writable tmpfs at `/tmp` or `/dev/shm`. The test
strictly emits two Flow subjects through a current-source compiler and links
them as native executables. Each row uses a fresh private directory. The
observer installs a nonblocking inotify watch before launch, drains its
queue after exit, and checks the exact move names, order, framing and
cookie pairing. Records number each validated rename pair in event order.

Each subject uses 64 ordered inputs with public and secret values from 0
through 7. Replay compares the 56 nonzero-secret rows with the measured
secret-zero row for the corresponding public value. The clean subject
agrees throughout. The changed subject moves `published` through
`route-odd-B` instead of `route-odd-A` only at `(7,7)`. Both end with the
same filename, original inode, mode 0600, exact binary contents, empty
stdout and stderr, and exit 0. A freshly launched `cat` reads the exact file
bytes and exits 0 with empty stderr. No-move, extra-round-trip and
late-watch controls preserve those settled-state observations and differ
from the four-event oracle.

The test saves traces and bindings, then invokes its replay mode as a new
process. Replay checks the binding against the current source, emitted C,
subject executable, checker and embedded observer, model, compiler, C
compiler, reader and trace identities. It re-executes the grid and
exact-compares the full persisted trace, including its end. Exit 0 is a
clean replay, exit 1 reports an observed disagreement, and exit 2 rejects
invalid evidence.

Set `FLOW_VS09_KEEP_EVIDENCE=1` to keep the test-private directory. Its
`replay-paths.txt` records the checker, Flow compiler, C compiler, reader
and watch-root paths in order. Invoke the recorded checker with
`replay DIR FLOWC CC READER WATCH_ROOT LANE TRACE RECORD`, substituting the
saved directory and paths and choosing `clean` or `late` for the lane.

This evidence covers two fixed subjects, bounded ordered rename events
on Linux tmpfs, and stable directories owned exclusively by the runner.
The toolchain, observer, model, libc, Linux VFS and inotify, process capture,
host, and scratch paths are trusted. Digests bind consistency within
that setup. Other filesystems and platforms, concurrent actors, arbitrary
event rates and queue overflow, timing, crash durability, authority,
declassification and production enforcement remain outside this scope.
