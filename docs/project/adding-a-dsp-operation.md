# Adding a DSP operation

Filters lower as a source expansion that runs before parse, so one piece of
text serves the C and MLIR backends. `compiler/src/fir_lower.flow` is the
example and `compiler/src/biquad_lower.flow` the shorter one.

## The pass pipeline

1. `flowc_expand_stages_in_place` in `compiler/src/resolve.flow` runs each
   expansion over the source of every module.
2. `fir_run` finds each `@name(` outside comments and strings, calls the
   declaration function, and appends the helper functions it wrote. A source
   without the attribute is not rewritten.
3. The declaration function reads the attribute and `fir_header`, then writes
   the new body on one line, which keeps line numbers.
4. The ordinary parser, checker and emitters do the rest.

## A new operation

1. State its meaning as a scalar loop: what each output is, the order of
   additions, what the state holds, and which buffers may overlap.
2. Add `compiler/src/NAME_lower.flow` with a declaration function, and call it
   from `flowc_expand_stages_in_place` and `expand_dsls` in
   `tools/lsp/analyze.flow`.
3. Write the plain form first. It is the reference and the fallback.
4. Refuse a declaration you cannot lower, with the line and the reason.

## A new rewrite or form

1. Say why it adds the same operations in the same order. If it does not, it
   runs only under `relaxed`.
2. Write one product in each statement. Both backends then fuse the same
   ones.
3. Test every buffer the form needs apart, when the function runs, and fall
   back to plain.
4. Claim `restrict` only for a helper whose every pointer was tested
   (`__fir_blk_` in `compiler/src/noalias.flow`). Claim no alignment.
5. A vector sum that must fuse like scalar code is named `__fir_a...`
   (`mlg_is_fir_sum` in `compiler/src/mlirgen.flow`).
6. No allocation or locks in a processing call. Bound stack arrays.

## The cost model

The choice is a table over facts known at compile time, in `fir_choose` and
`bq_declaration`. Add the fact, the constant and the reason in the remarks.
Set constants from `./flow tool fir_bench` and record the commit, compiler,
machine and flags beside the numbers.

## Tests

- A language test that compares bits with the plain loop over random
  coefficients, lengths and blocks, as `tests/lang/test_fir_property.flow`.
- In `tests/scripts/fir_lower.flow`: refused declarations, the text in the
  emitted C, the assembly, and a sanitizer run.
- For a `relaxed` form, an error bound against the plain loop.
