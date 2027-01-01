- Generics: a function type can be a type argument, as in `Box<(i32) -> i32>` and
  `keep<(i32) -> i32>(twice)` (#2517). It did not parse. A field declared as `(T) -> T` in a generic
  struct now takes a function by name.
