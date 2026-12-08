# FIR-G to interaction-net translation, first slice

This continues [fir-g-eligibility-2026.md](fir-g-eligibility-2026.md) for
issue #1796, acceptance items 3 to 5. The design decision is recorded in
`docs/project/Questions.md` under 2026-12-08. The translation is opt-in and
read-only. It is not connected to production `flowc`, adds no syntax and
leaves `@rt_safe` regions excluded.

## Tool

```
./flow tool fir_net [--json] [--args A,B] [--capacity N] [--max-steps N] PROGRAM.flow FUNCTION
```

Without `--args` the tool reports whether FUNCTION is inside the subset. With
`--args` it builds the net, normalizes it with the reducer in
`tools/interaction_nets/core.flow`, decodes the result and prints a cost
record. Exit codes: 0 translated, 1 error, 2 usage, 3 refused, 4 a limit was
reached and no value is reported.

The source files are `tools/fir_net/expr.flow` (FIR-G region to expression
tree), `tools/fir_net/net.flow` (gadgets, normalizer, decoder, canonical
form) and `tools/fir_net/translate.flow` (tree and arguments to net).

## Representation and decoding

A positive integer n is the Church numeral `\f.\x. f^n x` built from gamma
(lambda and application), delta and epsilon. Addition is a four application
gadget. The root numeral is applied to a successor gadget S and a terminator
Z. The normal form is a chain of n cells on an inert boundary, and the
decoder counts them. Any other shape decodes to a failure, never to a number.

A product is unrolled into repeated addition when one factor is a literal or
a parameter. A parameter read instantiates a fresh numeral. The only net that
a delta copies is S, which holds no delta. Zero is outside the subset because
Church zero is an internally looped auxiliary that the reducer rejects.

## Differential evidence

`tests/scripts/fir_net.flow` runs every case through the tool and through the
C backend, and through the MLIR backend where `./flow mlir-lower --tools`
works. The 36 cases cover sums, a parameter used three times, products of two
parameters, products with a literal, nested sums and products, and a function
with no parameters. For every case the decoded net value equals the C value,
the canonical form of the normal form equals a chain of that length built
directly, and the reducer's serial order reaches the same canonical form as
the round order. A node capacity that is too small to build the net, one that
is too small to reduce it, and a rewrite limit that is too small each report a
status and no value. `tests/lang/test_fir_net.flow` holds the unit checks and
the refusal reasons.

`tests/scripts/fir_net_differential.flow` adds a generated comparison. A fixed
seed produces 40 expressions over + and * on up to three parameters and
literals 1 to 6, with at most 1500 as the expected value. Each product has one
leaf factor. The test writes the functions to a scratch file and compares four
values per case: the generator's own evaluation, the decoded net value, the C
backend value and, where `./flow mlir-lower --tools` works, the MLIR value. All
40 agree, so this run found no disagreement. The same test checks that a
literal of 4097, a product by zero and two products of computed factors exit 3
with the reasons `literal_too_large`, `zero_not_representable` and
`mul_without_leaf_factor`. The input 4096 times 4096 builds more than the
default 200000 nodes, so the tool exits 4 with status `build_capacity` and no
value, while the direct computation is 16777216.

Replacing the product unrolling bound `j < k` with `j < k - 1` in
`tools/fir_net/translate.flow` turned the generated test red. The edit was
reverted.

The checks can fail. Changing the decoder to count two per cell turned both
test programs red. Changing the gamma-gamma rule in the reducer from crossed to
straight turned `test_fir_net.flow`, `test_interaction_nets.flow` and the
differential test red. Both edits were reverted.

## Cost record

Each run prints these counters.

| Field | Meaning |
| --- | --- |
| `built_nodes` | nodes after graph construction, readback gadget included |
| `allocated_nodes` | nodes ever allocated, since the reducer never reuses tombstones |
| `rewrites` | interactions fired |
| `rounds` | rounds when every active pair present at the start of a round fires. The pairs are node disjoint, so this is a critical-path proxy |
| `max_round_width` | the largest round |
| `peak_live_nodes` | most live nodes after any rewrite |
| `final_live_nodes`, `reachable_nodes` | live nodes at the end, and those reachable from the result boundary |
| `build_ms`, `reduce_ms` | wall time on this machine |
| `direct.binops` | arithmetic ops in the FIR-G region, which is what the C backend executes |
| `direct.unary_increments` | the work of the same tree on a unary counter: an addition costs its right operand and a product costs the product of the two factors |

Measured on macOS arm64 with the commands above:

| Case | value | built | allocated | rewrites | rounds | max width | peak live | final live | direct binops | unary increments |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| add2 3,4 | 7 | 30 | 90 | 37 | 7 | 10 | 30 | 16 | 1 | 4 |
| add2 30,25 | 55 | 126 | 666 | 277 | 33 | 10 | 126 | 112 | 1 | 25 |
| mul_param 9,9 | 81 | 234 | 1034 | 435 | 19 | 43 | 234 | 164 | 1 | 81 |
| square 11 | 121 | 330 | 1530 | 643 | 23 | 53 | 330 | 244 | 1 | 121 |
| square 20 | 400 | 960 | 4950 | 2074 | 41 | 98 | 960 | 802 | 1 | 400 |
| mixed 6,2 | 20 | 72 | 262 | 110 | 11 | 15 | 72 | 42 | 3 | 20 |

## What the numbers do and do not say

The equivalent direct computation is the C backend's arithmetic, one machine
instruction per operation, and the unary counter column. The net has no
numeric agents, so it pays for the unary representation. For `square 20` the
net fires 2074 rewrites and allocates 4950 nodes where the counter does 400
increments and the machine does one multiplication. The net is slower than
both, and nothing here supports a speedup claim.

The rewrite count is not compared with any other system's rewrite count.
Rewrites here are single combinator interactions in one reducer, and they are
compared only with the unary increments of the same expression.

Rounds grow with the size of the arguments (7 for 3 and 4, 41 for 20 squared),
which shows the available parallelism is shallow relative to the work. The
`max_round_width` column is the most interactions that could fire together.

`reduce_ms` mostly measures the reference reducer, which re-validates the whole
net on every rewrite. It is quadratic in net size and is not a statement about
a production runtime. The reducer allocates but never frees, so
`allocated_nodes` is an upper bound on memory.

## Limits

The translation covers positive integers and `+`, with `*` only when a factor
is a leaf. It does not cover zero, subtraction, division, comparisons,
locals, calls, control flow or effects. The evidence is differential over the
cases listed, so it shows agreement on those inputs and proves nothing about
others. The tool stays out of `flowc` until a maintainer decides otherwise.
