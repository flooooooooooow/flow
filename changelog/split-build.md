- `FLOW_SPLIT_BUILD=1` compiles the generated C in groups, several at a time, and caches each object
  under `build/flowc_split`. It is for development builds, since calls between groups are not
  inlined. `FLOW_SPLIT_GROUPS` (32) and `FLOW_SPLIT_JOBS` (8) set the sizes. It needs `clang`,
  `llvm-split` and `opt`, and builds the file whole when a step fails.
