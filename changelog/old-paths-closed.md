- Compiler: three spellings that still passed are now refused (#2184). A call after `|>` such as
  `4 |> Dial_new()`, written `4 |> Dial.new()`. A variant of an enum that carries values or has
  type parameters, `Shape_Disc(3)` and `Shape_Dot`. Build a value with `Shape.Disc(3)` and test it
  with `match` or `is`, in place of a `Shape { tag: ... }` literal. A spelling in a file that binds a variable
  under the type's name, where the error asks for the variable to be renamed. `x |> Type.fn()`
  now compiles, and `flow tool path_migrate --functions` rewrites piped calls.
- Compiler: a function marked `@flow_api` keeps its C name at every call, so the text a `flow`
  block expands to compiles again.
- The browser interpreter reads `Enum.Variant` and `Type.fn(args)`.
- `flow tool ecosystem propagate` without `--write` reports a package in the old spelling as
  pending and does not build it.
