- Language: `@fir(...)` and `@biquad(...)` on a function with an empty body
  write streaming filters, with decimation, interpolation and, under
  `relaxed`, FFT convolution. `@fir(auto)` lowers a hand written filter loop
  of one exact shape. The C and MLIR backends compile the same loops. Results
  are those of the plain loop unless the attribute says `relaxed`. See
  `docs/language/fir.md`.
