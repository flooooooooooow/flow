- The runtime library is compiled in parallel (`FLOW_RUNTIME_JOBS`, 4 by default), and a change to
  it emits and compiles only what it reaches. A change to a header of `runtime/` or to the C
  compiler's binary rebuilds the archive.
- The caches of emitted C, runtime objects and split build objects each stay under 512 MB.
- A split build (`FLOW_SPLIT_BUILD=1`) keeps an executable whose inputs did not change.
