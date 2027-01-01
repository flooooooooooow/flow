# What does `x.m()` call when `x` has an `impl` block? (#2517)

**Status:** open

**Context:** `x.m()` has long meant `m(x)`. A method of `impl Type` is now also
reached this way.

**Options:**
1. A function named `m` wins, and the method is the fallback. No program that
   built changes.
2. The method wins, as a trait method does. A program with both changes.

**Recommendation:** option 1.

Generic `impl<T>` blocks, `dyn Trait`, `std.list`, `std.map`, `std.strings` and
`examples/database` are not built. Method calls on a generic type need the type
of the receiver before monomorphization, which the compiler does not have
there. The three modules and the example rest on that.
