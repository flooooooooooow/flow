- Language: `dyn Trait` works across files. Declare the trait as `export trait`, and the types that
  implement it and the code that uses it can be anywhere (#2517).
- C backend: two files can each implement the same trait, and a trait method with no result can be
  called from another file. The C for both did not compile.
