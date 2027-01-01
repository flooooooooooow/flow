- A fixed array, a whole `const` array and `null` become a `span<T>` in a
  `let`, a `return`, a struct literal field and an assignment, on both
  backends, as they already did for a parameter.
- A span where a `ptr<T>` is expected is a type error that names `&s[0]`.
