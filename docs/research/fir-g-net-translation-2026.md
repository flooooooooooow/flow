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

## Measurements, 2026-12-08

Issue #1796 asks for graph construction, reduction, allocations, peak memory
and a critical-path proxy against equivalent work. The tool already prints
every quantity, so no counter was added and the tool is unchanged.

Setup: commit d9c77ea36 (main), Apple M4 Max, 14 cores, macOS 26.2,
single-threaded run of the prebuilt tool binary
(`./flow tool --path fir_net`) with the default `--capacity 200000`. The load
average at the start was 4.0 (1 minute), and 3.7 at the end, below the limit
of 20 set for these runs. Each wall time is the median of 5 runs. The
fixtures are `tests/scripts/fixtures/fir_net/measure.flow`; the C side is the
same fixture with a `main` that prints the result, built by `./flow compile`
and run as a native binary.

| Case | value | built | allocated | rewrites | rounds | max width | peak live | final live | direct binops | unary increments |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| chain4 100,200,300,400 | 1000 | 2032 | 12022 | 5010 | 403 | 20 | 2032 | 2002 | 3 | 900 |
| nested a*(b+c) 50,20,30 | 2500 | 5800 | 30790 | 12894 | 82 | 250 | 5800 | 5002 | 2 | 2530 |
| square 64 | 4096 | 8704 | 49654 | 20730 | 129 | 318 | 8704 | 8194 | 1 | 4096 |
| mid_leaf a*1000, a=7 | 7000 | 22000 | 91990 | 38994 | 1008 | 2000 | 22000 | 14002 | 1 | 7000 |
| big_leaf a*4096, a=3 | 12288 | 57344 | 180214 | 77818 | 4100 | 8192 | 57344 | 24578 | 1 | 12288 |
| prod2 4096,4096 | none | 200000 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 16777216 |

The last row is the capacity limit. The tool exits 4 with status
`build_capacity` and prints no value, as designed. The C backend returns
16777216 for the same call.

Time and memory for the same runs. Peak memory is `peak_live_nodes` times
20 bytes, the size of one `InetNode` (five i32 fields), and the allocation
bound is `allocated_nodes` times 20 bytes. The tool preallocates the full
capacity (200000 nodes, 4 MB) regardless of the case.

| Case | build ms | reduce ms | tool process s | peak live bytes | allocated bytes | C compile s | C run s |
| --- | --- | --- | --- | --- | --- | --- | --- |
| chain4 | 0.018 | 107.7 | 0.29 | 40640 | 240440 | 0.226 | 0.121 |
| nested | 0.052 | 740.7 | 1.87 | 116000 | 615800 | 0.231 | 0.123 |
| square 64 | 0.066 | 1897.2 | 4.74 | 174080 | 993080 | 0.229 | 0.122 |
| mid_leaf | 0.225 | 5912.6 | 15.44 | 440000 | 1839800 | 0.229 | 0.124 |
| big_leaf | 0.648 | 23672.1 | 61.58 | 1146880 | 3604280 | 0.230 | 0.188 |
| prod2 (limit) | 1.410 | 0 | 0.004 | 4000000 | 0 | 0.229 | 0.123 |

The prod2 peak is the 200000 nodes built when the limit fired.

Reading the table:

- Construction is cheap. Building takes under 1.5 ms in every row. Built
  nodes per unit of the result run from 2.0 (chain4) to 4.7 (big_leaf).
- Reduction dominates. `reduce_ms` exceeds `build_ms` by a factor of at least
  3000 in every completed row, and it grows faster than the rewrite count:
  77818 rewrites take 23.7 s while 5010 rewrites take 0.108 s, so 15.5 times
  the rewrites cost 220 times the time. The reference reducer re-validates
  the whole net on every rewrite, so the growth belongs to the reducer. The
  tool process time is longer than `reduce_ms` because the tool also builds
  the chain and re-reduces in serial order to check the normal form.
- Rewrites per unary increment run between 5.1 (square, nested) and 6.3
  (big_leaf). Allocated nodes per increment run between 12.1 (square) and
  14.7 (big_leaf). The encoding costs about 5 to 6 interactions and 12 to 15
  node allocations for every unit of the result.
- Critical path proxy. The reducer reports `rounds`, the number of rounds
  when every active pair present at the start of a round fires. Pairs in a
  round are node disjoint, so `rounds` is the length of the dependency chain
  of this schedule, and `max_round_width` is the available parallelism. For
  `big_leaf` that is 4100 rounds against 77818 rewrites, an average width of
  19. For `nested` it is 82 rounds and an average width of 157. A
  round-based schedule is one proxy. It is not a measured parallel run, and
  no parallel reducer exists here, so no parallel speedup is measured. A
  measured critical path would need a parallel or work-stealing reducer in
  `tools/interaction_nets/`.
- C backend. `flow compile` takes about 0.23 s for the fixture and does not
  depend on the case. The native binary takes about 0.12 s per run for
  every case, which is process start and the first execution of a freshly
  linked binary on this machine. The function itself is one or three
  machine instructions, below what this timing can resolve. The only
  statement the data supports is that the C run time shows no dependence on
  the argument values, while the net time grows with them.

Conclusion. For a large leaf factor the Church encoding costs about two
orders of magnitude more wall time than the C binary run measured here (23.7
s of reduction for `a * 4096` against 0.19 s of process time that is almost
all start up, so the real ratio against the multiplication itself is larger
and not measured). It also costs about 6 net interactions and 14 node
allocations for each unit of the result, against one machine multiplication.
Peak live memory is 1.1 MB for `a * 4096` with a=3, against a stack word for
the native result. The table gives no speedup for any case and no basis for
a claim that the translation is useful for execution. Its value in this
slice remains the differential check and the structure of the net, as stated
above.

Not measured: heap bytes from the system allocator (the tool allocates one
fixed block), cache behaviour, and any reducer other than the reference
serial one. The numbers apply to this machine and commit only.

## Limits

The translation covers positive integers and `+`, with `*` only when a factor
is a leaf. It does not cover zero, subtraction, division, comparisons,
locals, calls, control flow or effects. The evidence is differential over the
cases listed, so it shows agreement on those inputs and proves nothing about
others. The tool stays out of `flowc` until a maintainer decides otherwise.
