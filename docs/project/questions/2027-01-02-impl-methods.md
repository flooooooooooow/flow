# What does `x.m()` call when `x` has an `impl` block? (#2517)

**Status:** open

**Context:** `x.m()` has long meant `m(x)`. A method of `impl Type` is now also
reached this way, on plain and generic types. A `T: Trait` parameter calls the
trait's method of the type it stands for.

**Options:**
1. A function named `m` wins, and the method is the fallback. No program that
   built changes.
2. The method wins, as a trait method does. A program with both changes.

**Recommendation:** option 1.

Not built: a method on a receiver whose type is not written (a call result in
a chain, an untyped `let` of a generic static call), a method with its own
type parameters, and a static call that leaves out the type arguments of a
generic type. `dyn Trait`, `std.list`, `std.map` and `examples/database` are
not built.

A method of a plain `impl Type` is called as `x.m()` only in the module that
declares it. The C emitter names methods from its own module, so another
module is refused. A generic `impl<T>` works across modules.
