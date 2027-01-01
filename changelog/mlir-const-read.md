- MLIR: a function that only reads a const array is given the constant, so
  pointers into it are equal from call to call, as in C (#2729).
