- An untyped `let` of `e?` or of an `if` value keeps the wide type.
- The ends of a `for` range are read once, and calls in operands, arguments,
  fields and compound targets run once, from left to right.
- A product or shift of plain numbers is worked out in the wanted 64-bit type.
- `f32` and `f64` arguments pick the matching math function.
- `let x = x + 1` reads the outer `x`.
- A number, bool, string or pointer declared without a value starts at zero.
- A module static may name constants. A function or constant of the program
  wins over a builtin or C name of the same spelling.
- These hold on C. The first six also hold on MLIR.
