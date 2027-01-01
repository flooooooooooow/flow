# Which short forms of #2517 does the language take?

**Status:** decided

**Context:** #2517 lists new forms. None of the ones below built before, so a
program that built keeps its meaning.

**Options:**
1. Take `for x in xs`, `xs[..b]`, the bit assignments, `'a'`, `0b1010` and
   `1_000_000`.
2. Leave them out.

Keywords as names, `using` and statements split at a capital letter are left
out. They change how existing text reads.

**Answer:** option 1. The owner asked for the whole of #2517 on 2027-01-01.

A module's own `type` alias of an array or function type is written out where
it is used. An exported one is left as before. An array or function type as a
type argument of a generic (`B<array<i32, 2>>`) is still refused.

`for x in xs[a..b]` needs the element type of `xs` to be written, as in
`let xs: array<T, N>`. Else it is refused, and the slice takes a name and type.
