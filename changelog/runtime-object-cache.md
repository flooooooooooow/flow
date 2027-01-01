- The runtime library is compiled in parallel (`FLOW_RUNTIME_JOBS`, 4 by default), and a change to
  it compiles only the objects it reaches. A change to a header of `runtime/` now rebuilds the
  archive.
