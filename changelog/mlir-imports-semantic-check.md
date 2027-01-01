- MLIR: a program with imports gets the same semantic check as on C, so an
  assignment to an imported constant, a missing import name and unknown types
  are refused there too.
