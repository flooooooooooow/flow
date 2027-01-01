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

Not built: a method on a chain or an untyped static call of a generic type, a
method with its own type parameters, and a static call that leaves out the type
arguments of a generic type.
