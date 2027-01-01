- Language: `vec_shuffle(table, index)` shuffles the bytes of a `vec16<u8>`.
  An index of 16 or more gives 0 on every target. `vec_shuffle_fast()` says
  whether it is one instruction or two. See
  `docs/language/vectors.md`.
- CLI: `flow flow-to-llvm --wasm32 --simd128` lets the MLIR backend use
  `i8x16.swizzle`. Compile the result with `-msimd128`.
