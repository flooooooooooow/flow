# DSP lowering inventory

An audit of the plan in issue #1993. FIR-G is the Flow IR graph. FIR below
means finite impulse response.

Status words: done, partial, experimental, missing.

## What existed before `@fir`

| Capability | Status | Where |
| --- | --- | --- |
| FIR-G store, call graph, effects, reachability | done, analysis only | `tools/fir/graph.flow`, `tools/fir/lower.flow`, `compiler/src/fir_analysis.flow` |
| Inline and dead code candidate scores | experimental, rewrites nothing | `compiler/src/fir_opts.flow`, `compiler/src/recognition_ssa_gate.flow` |
| CPU or bulk routing for graph analysis | done, unrelated to DSP | `compiler/src/fir_route.flow` |
| Recurrence candidate selection | experimental, not production | `tools/fir/representation_experiment.flow` |
| Pipeline fusion | done, general | `flowc_fuse_pipelines` in `compiler/src/pipeline_fusion.flow` |
| Loop vector hints, ordered reductions kept | done, C | `flowc_cgen_emit_simd_pragmas`, `flowc_cgen_body_has_ordered_reduction` in `compiler/src/cgen.flow` |
| Copy loop to `memcpy` with disjoint proof | done, C | `flowc_cgen_try_emit_contiguous_copy`, `compiler/src/region.flow` |
| Multiply add contraction | done, C and MLIR | `mlg_try_fma` in `compiler/src/mlirgen.flow` |
| `noalias` on proven parameters | done | `compiler/src/cgen.flow` |
| Biquad, delay lines | library code, no compiler support | `lib/stdlib/audio/filters.flow`, `lib/stdlib/audio/delay_line.flow` |
| FFT in audio | stub | `lib/stdlib/audio/gpu.flow` |
| DSP recognition, representation choice | missing | |

Targets: the C backend (host C compiler) and the MLIR backend (LLVM).

Relation to #1668: that work is a recurrence experiment. Its legality before
cost rule is followed here. No code is shared.

## Plan items

"`@fir`" means `compiler/src/fir_lower.flow`, a source expansion run from
`flowc_expand_stages_in_place` in `compiler/src/resolve.flow`. Tests are
`tests/lang/test_fir_lower.flow` and `tests/scripts/fir_lower.flow`.

### 0. Inventory and baseline

| Item | Status |
| --- | --- |
| Audit with source locations | done, this page |
| Classify and reconcile with #1668 | partial: no subissues filed |
| C/C++ and Flow baselines, assembly dumps, harness | missing |
| Which FIR-G analyses can be reused | done: none is needed by `@fir` |

### 1. Semantic contracts and domain IR

| Item | Status |
| --- | --- |
| Typed semantics | partial: FIR blocks and state only |
| State, reset, continuity, coefficients, aliasing, latency | done for FIR (`docs/language/fir.md`). Alignment needs no assumption. Latency is zero samples |
| Floating point contracts | partial: strict and `relaxed`. No fixed point, no error budget |
| Domain operations through production IR | missing: `@fir` lowers before parse |
| Recognition from primitives or loops | partial: the `@fir` declaration only. No loop recognition |
| Verifier, dumps, source mapping, tests | partial: signature checks, remarks, line numbers kept. No dump of the generated text |

### 2. Representation catalogue and legality

| Item | Status |
| --- | --- |
| Direct, ring, split, mirrored, block linear | done |
| Reversed coefficients, duplicated coefficients, power of two mask | missing: the newest first delay line needs no reversal |
| Symmetric, antisymmetric, zero taps, constant taps | done under `relaxed` for constant taps up to 64 |
| Half band plans, transposed form, SIMD across taps or channels, FFT | missing |
| IIR | missing |
| Multirate | missing |
| FFT plans | missing |
| Oscillators | missing |
| Graph fusion and channel elimination | missing for DSP |
| Preconditions and equivalence of each candidate | done for the forms above |
| Rejection of unsafe rewrites | done: overlap is tested at run time, strict taps are never folded. `z` overlap is a stated precondition |
| Mirroring kept apart from reversal | done: only mirroring is used |

### 3. Automatic selection

| Item | Status |
| --- | --- |
| Selection in production compiler | done for `@fir` |
| Bounded, deterministic | done: a fixed table over tap count and options |
| Cost model over instructions, registers, cache and the rest | partial: counts of state moves, wrap tests, buffers and independent sums |
| Real time constraints | partial: no allocation or locks, stack at most 2 x 4096 elements. No WCET |
| Target features | missing |
| Short and long filters, static and dynamic taps, channels, block size | partial: tap count and static or dynamic only |
| Calibration | missing. Static defaults only |
| Opt out, forced form, remarks, reasons | done |
| Conservative fallback | done |

### 4. Production lowering and machine code

| Item | Status |
| --- | --- |
| Real state, packing and loops in C and MLIR | done for `@fir`: both compile the same expanded source |
| No modulo or wrap in `split`, `mirror`, `block` tap loops | done |
| Hoisted indexing and bounds checks | missing |
| Vector loads, reductions, tails | partial: four output unrolling and a scalar tail. No vector types |
| Alias and alignment metadata | missing |
| Custom backend work | not started, no evidence asks for it |
| Odd tap counts, short blocks, unaligned buffers | odd and short tested. Alignment is not assumed |
| ABI, reset, coefficient updates, partition invariance | done, tested |
| Source to assembly fixtures | partial: the test checks the emitted C. Assembly was read once by hand, not in a test |

### 5. Correctness and verification

| Item | Status |
| --- | --- |
| Reference and differential tests | done for FIR |
| Impulse, extremes, NaN, Inf, wrap, partitions, reset, updates | partial: NaN, Inf, -0, wrap, partitions, updates. No subnormal or huge amplitude case |
| Exact strict results, budget for relaxed | partial: relaxed is checked to 1e-4 on small data, not a derived bound |
| Fixed point | missing |
| Property tests, proofs | missing |
| Negative tests | done for refused declarations |
| Sanitizers | missing |
| C and MLIR parity gate | missing as a CI gate. The language test passed once with each backend on x86-64 Linux |

### 6. Performance evidence

All missing. No timing has been measured. No speed claim is made.

### 7. Delivery and documentation

| Item | Status |
| --- | --- |
| Semantics, forms, contracts, flags, cost model | done, `docs/language/fir.md` |
| Example from ordinary source | done, same page. It needs the `@fir` annotation |
| How to add a form | done. Adding a new domain operation is not described |
| CI | partial: the two tests run with the suites. No assembly or performance job |
| Obsolete prototypes | kept |
| Capability matrix | done, this page |

## First vertical slice

Done: declaration, ring, split and mirrored candidates, deterministic choice,
C and MLIR lowering, equivalence tests.

Assembly from gcc 13.3 `-O2` on x86-64 was read once for a 24 tap filter. The
`mirror` tap loop reads one contiguous run, and neither `mirror` nor `block`
contains a division.

Open: the choice ignores target and memory budget, equality has not been run
on AArch64, and there is no measured benefit over the plain loop.
