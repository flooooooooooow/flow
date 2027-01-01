- C backend: `let a = [0.5, 1.5]` with no written type keeps the type of its values. `let y = a[1]` gave 1
  where 1.5 is right. Looping over such an array, copying it and passing it as a span now compile (#2517).
- C backend: `%` of two floats is `fmod`, as on MLIR. `let q = &b` with no written type is a pointer.
- Checker: `?` in a `defer` is an error. It crashed the compiler. A generic call whose type parameter
  appears in no parameter and no result has to write it, and the error says so.
