- Compiler (C backend): `-x` of an `i8` or `i16` value has the type of `x`. `-x` of
  an `i8` that holds -128 was 128, and is now -128.
