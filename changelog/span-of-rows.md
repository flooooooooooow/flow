- C backend: a span of rows, `&[array<f64, 2>]`, reads and writes the rows. It read them as pointers and
  crashed (#2517).
- C backend: `let es = m.items()` of a generic method that returns a span can be indexed, and a slice
  compiles in a file that names no span type.
