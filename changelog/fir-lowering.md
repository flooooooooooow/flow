- Language: `@fir(...)` and `@biquad(...)` on a function with an empty body
  write streaming filters, with decimation, interpolation and, under
  `relaxed`, FFT convolution. `@fir(auto)` lowers a hand written filter loop
  of one exact shape. The C and MLIR backends compile the same loops. Results
  are those of the plain loop unless the attribute says `relaxed`. See
  `docs/language/fir.md`.
- Language: `@fir_bank`, `@biquad_bank`, `@fir_fixed`, `@oscillator` and
  `@chain`, the `transposed` and `ola` forms, and the `block=` and `memory=`
  options. Strict filters round every product, so x86-64 and AArch64 give the
  same bits. A literal biquad section that is unstable needs `unstable`.
- Language: `span<f32>` signatures on `@fir` and `@biquad`, `@oscillator(table)`,
  `hz=`, `target=` and the `mask` form. Short calls stay in vector lanes.
