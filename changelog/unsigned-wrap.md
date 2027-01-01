- Compiler (C and MLIR backends): arithmetic on unsigned values stays in the unsigned type and
  wraps (#2541). With `let z: u16 = 0`, `z - 1` is 65535 wherever it is used. Before, C widened
  `u8` and `u16` to `int` and MLIR gave other values again.
- These programs compute something else now (#2541). A `u8` or `u16` result of `+`, `-`, `*`,
  `<<`, unary `-` or `~` that is compared, shifted right, divided, printed, returned or passed on
  as a wider type before it is stored: `a + b > 250` with `a: u8 = 200` and `b: u8 = 100` is now
  false. Joining bytes as `(hi << 8) | lo` on a `u8` now gives `lo`: cast first,
  `(hi as u32) << 8`. The MLIR backend also changes the same operations on `u32` and `u64`, to
  match C. In this repository two UTF-8 lines of `compiler/src/proof_doc.flow` relied on the old
  result and are fixed. Covered by `tests/lang/test_unsigned_wrap.flow`.
- Compiler (MLIR backend): `n + p`, an integer plus a pointer, compiles. It is `p + n` (#2541).
