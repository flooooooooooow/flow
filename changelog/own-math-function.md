- C backend: a program's own `f32` or `f64` function named like a maths function, such as
  `exp(x: f32)`, is emitted and called. Its body was dropped and the C function ran in its place.
  A declaration marked `@libm` still stands for the C function.
