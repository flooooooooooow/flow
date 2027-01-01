- Language: `@fir(...)` on a function with an empty body writes a streaming
  FIR filter. The compiler picks the storage and loop form, the same for the
  C and MLIR backends. Results are those of the plain loop unless the
  attribute says `relaxed`. See `docs/language/fir.md`.
