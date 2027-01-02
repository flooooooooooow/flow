- MLIR builds: `flow run` and `flow build` with `--backend=mlir` run the two vector passes only for a
  module that has vectors (#2593). On the compiler's driver this took `mlir-opt` from 4.2 s to 3.1 s.
