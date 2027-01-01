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

"`@fir`" means `compiler/src/fir_lower.flow`, "`@biquad`" means
`compiler/src/biquad_lower.flow`, and banks, fixed point, the oscillator and
chains are `compiler/src/dsp_forms.flow`. All are source expansions run from
`flowc_expand_stages_in_place` in `compiler/src/resolve.flow`. Tests are
`tests/lang/test_fir_lower.flow`, `test_fir_property.flow`,
`test_fir_rates.flow`, `test_biquad.flow`, `test_dsp_forms.flow` and
`tests/scripts/fir_lower.flow`. `.github/workflows/dsp.yml` runs them on
x86-64 and AArch64.

### 0. Inventory and baseline

| Item | Status |
| --- | --- |
| Audit with source locations | done, this page |
| Classify and reconcile with #1668 | partial: no subissues filed |
| C and Flow baselines, flags, fixtures, harness | done: `tools/fir_bench/main.flow` |
| CPU features and assembly dumps with the baselines | missing |
| Which FIR-G analyses can be reused | done: none is needed |

### 1. Semantic contracts and domain IR

| Item | Status |
| --- | --- |
| Streams, state, delays, convolution, recurrence, resampling, blocks | done for FIR, biquad, decimation, interpolation, banks, oscillator and chains (`docs/language/fir.md`) |
| Sample rates, channels, reductions as typed notions | missing: rates and channels are options of a declaration |
| One record of each filter that the forms come from | done: `FirGen` in `compiler/src/fir_lower.flow`. It also holds emitter state |
| State, reset, continuity, coefficients, aliasing, latency | done. No alignment is assumed. `fft` adds no output delay |
| Floating point contracts | done: strict rounds every product and sum, `relaxed` may fuse and reorder, with budgets measured at 33 taps |
| Fixed point | done: `q=15` and `q=31` FIR, with a stated bound |
| Domain operations through production IR | missing: lowering happens before parse |
| Recognition from primitives and loops | partial: the declarations, and one exact loop shape under `@fir(auto)` |
| Verifier, dumps, source mapping, tests | partial: declaration checks, remarks, line numbers kept, `FLOW_DSP_DUMP` prints the generated Flow |

### 2. Representation catalogue and legality

| Item | Status |
| --- | --- |
| Direct, ring, split, mirrored, block linear | done |
| Reversed or duplicated coefficients, power of two mask | missing |
| Symmetric, antisymmetric, zero taps, constant taps | done under `relaxed`, constant taps up to 64. Half band literal taps get both from this, with no plan of their own |
| SIMD across output lanes | done: `vec4` kernels |
| SIMD across channels | done: `@fir_bank`, `@biquad_bank` |
| Transposed FIR | done under `relaxed`, forced only |
| Half band plans | missing beyond the row above |
| Overlap-save and overlap-add FFT | done under `relaxed`, up to 1024 taps. Overlap-add is forced only |
| IIR DF1, DF2, DF2T, cascades, layout, order | done, with a stability check for literal sections. No transformation between forms |
| Polyphase decimation and interpolation, unused samples dropped | done. No fusion of two stages |
| FFT layout, real input, twiddle reuse, radix, plans | partial: radix 2, twiddles kept as tables, overlap-save packs two real blocks into a transform. No plans |
| Oscillators and lookup | oscillator done, no lookup table form |
| Graph fusion, dead channels, format conversions | partial: `@chain` runs two filters in pieces through a stack buffer. No single loop fusion |
| Preconditions and equivalence of each candidate | done for the forms above |
| Rejection of unsafe rewrites | done: overlap tested at run time, strict never folds or uses `fft`. State overlap in a declaration is a stated precondition |

### 3. Automatic selection

| Item | Status |
| --- | --- |
| Selection in the production compiler | done |
| Bounded, deterministic | done: a fixed table |
| Cost model over instructions, registers, cache and the rest | partial: tap count, rate, options, `block=` and `memory=`. No instruction or cache model |
| Real time constraints | partial: no allocation or locks, bounded stack. The `fft` form puts up to 160 KB on the stack for `f64` at 1024 taps. No WCET |
| Target features | missing: the same choice on every target |
| Short and long, static and dynamic, block size, channels | partial: block size is a hint, banks have one form |
| Calibration | partial: `fir_bench` by hand on x86-64 and AArch64, one set of static defaults |
| Opt out, forced form, remarks, reasons | done |
| Conservative fallback | done |

### 4. Production lowering and machine code

| Item | Status |
| --- | --- |
| State, packing and loops in C and MLIR | done |
| No modulo or wrap in `split`, `mirror`, `block` | done |
| Hoisted indexing and bounds checks | not applicable: filters take raw pointers and the loops have no bounds checks. No checked signature exists |
| Vector loads, sums, tails, unrolling, FMA | done for the rate 1 block form |
| Alias facts | done: the block helper is `restrict` / `llvm.noalias`, after a run time test |
| Alignment and loop metadata | missing: no alignment is proven |
| Custom backend work | not started |
| Odd taps, short blocks, unaligned buffers | tested. No unsupported ISA path was run |
| ABI, reset, updates, partition invariance, parity | done, tested on x86-64 and AArch64 |
| Source to assembly fixtures | done for x86-64: packed multiplies in `block`, none in `plain` |

### 5. Correctness and verification

| Item | Status |
| --- | --- |
| Reference and differential tests | done |
| Random lengths, taps, blocks, in place, subnormal, huge, NaN, Inf, wrap, reset, updates | done |
| Relaxed error budget | partial: budgets stated and tested at 33 taps, not derived |
| Fixed point | done, against `f64` within the stated bound |
| Property tests | done. No proofs or translation validation |
| Negative tests | done |
| Address and undefined behaviour sanitizers | done, x86-64 and AArch64 |
| C and MLIR parity gate | done: `.github/workflows/dsp.yml`, C and MLIR |

### 6. Performance evidence

| Item | Status |
| --- | --- |
| Taps 8 to 1024, block sizes | done, `docs/project/dsp-lowering-benchmarks.md`. Taps 32 was in an earlier run only. No sample by sample case, mono only |
| Forms against scalar C under one contract | done |
| Throughput | done |
| Latency, code size, memory, counters, spills | missing |
| Hot loop wrap arithmetic removed | partial: by construction, and read once in assembly |
| x86-64 and AArch64 hardware | done, shared runners |
| Regression thresholds | missing |
| Benchmark run in CI | done, started by hand |
| Selection regret | done: `fir_bench` prints it for strict forms |
| Cases where generic lowering wins | done |

### 7. Delivery and documentation

| Item | Status |
| --- | --- |
| Semantics, forms, contracts, flags, cost model | done, `docs/language/fir.md` |
| Example from ordinary source | done: `@fir(auto)` needs the annotation and one loop shape |
| How to add an operation | done, `docs/project/adding-a-dsp-operation.md` |
| CI | done: `.github/workflows/dsp.yml` |
| Obsolete prototypes | kept, each marked as not run by the compiler |
| Capability matrix | done, this page |

## The definition of done

| Line of #1993 | Standing |
| --- | --- |
| A normal Flow program can express a mathematical FIR without specifying physical storage | met: `@fir` states taps. The program still allocates `T-1` elements of state |
| The compiler chooses a legal representation and emits machine code | met: `fir_choose` in `compiler/src/fir_lower.flow`, both backends |
| A workload shows less hot loop address arithmetic and a measured benefit over the generic lowering, with no correctness or real time regression | met: `plain` against `auto` in `docs/project/dsp-lowering-benchmarks.md`. Real time means no allocation and no locks, not a deadline |
| Selection is inspectable and deterministic, both backends tested or limits documented | met: `FLOW_FIR_REMARKS`, `.github/workflows/dsp.yml` |
| Every checked item links to implementation, tests and evidence | partial: this page names the files. The issue's own checklist is not edited |
| No feature is complete on a design, prototype or library kernel alone | met: each row marked done names compiler code and a test |

Still open in the plan: typed notions of sample rate and channel, domain
operations carried in the production IR, reversed coefficients and power of
two masks, half band plans, a lookup table oscillator, single loop fusion and
dead channel removal, an instruction or cache cost model and choices by target,
alignment metadata, proofs or translation validation, latency, code size and
counter measurements, and regression thresholds.
