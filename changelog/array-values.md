- C backend: `x in a` looks at every item of an array parameter. It looked at the first two of five `i32`
  (#2517). `in` on strings compares their text, and takes spans, slices and literal lists.
- C backend: `for n in [3, 42]`, `let c = s.v` of an array field, `let e = ys` of a span, and an array field
  read through `let q = &s` compile.
