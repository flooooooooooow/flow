# DSP lowering checklist

Every line of the plan in issue #1993 and its state. `done`, `partial` or
`not met`. Timings and their commits are in
[the benchmarks](dsp-lowering-benchmarks.md).

## Definition of done

| Line | State | Evidence |
| --- | --- | --- |
| A FIR is written without naming physical storage | done | [test_fir_lower](../../tests/lang/test_fir_lower.flow). The caller still allocates `T-1` elements of state |
| The compiler chooses a legal form and emits code | done | [fir_lower](../../compiler/src/fir_lower.flow), [script tests](../../tests/scripts/fir_lower.flow) |
| Less hot loop address arithmetic and a measured gain over generic, no correctness or real time regression | done | Gain and AArch64 inner loops, [benchmarks](dsp-lowering-benchmarks.md). [test_fir_property](../../tests/lang/test_fir_property.flow) |
| Selection is inspectable and deterministic, both backends tested | done | `FLOW_FIR_REMARKS`, [dsp.yml](../../.github/workflows/dsp.yml) |
| Every checked item links to code, test and evidence | done | this page |
| Nothing is complete on a design, prototype or library kernel alone | done | each `done` line names compiler code or a test |

## 0. Inventory and baseline

| Line | State | Evidence |
| --- | --- | --- |
| Audit with source locations and targets | done | [inventory](dsp-lowering-inventory.md) |
| Classify capabilities, reconcile with #1668, split into subissues | done | [inventory](dsp-lowering-inventory.md), #2766, #2767, #2768 |
| Scalar C and Flow baselines, flags, CPU features, assembly, fixtures, harness | partial | [fir_bench](../../tools/fir_bench/main.flow), [benchmarks](dsp-lowering-benchmarks.md). Assembly is counted for one case and no dumps are kept |
| Which FIR-G analyses to reuse | done | [inventory](dsp-lowering-inventory.md): none is needed |

## 1. Semantic contracts and domain IR

| Line | State | Evidence |
| --- | --- | --- |
| Typed streams, sample rates, channels, state, convolution, recurrence, resampling, blocks | partial | [fir.md](../language/fir.md). A signal can be a `distinct type` per rate and channel count, [test_fir_rate_types](../../tests/lang/test_fir_rate_types.flow). The compiler does not know the number, so `hz=` is unchecked and decimation does not derive the output type |
| State reset, continuity, coefficient updates, aliasing, alignment, ownership, latency, boundaries | partial | [fir.md](../language/fir.md), [fir_lower](../../compiler/src/fir_lower.flow), [test_fir_property](../../tests/lang/test_fir_property.flow). No alignment is assumed or stated |
| Strict, relaxed and fixed point contracts | done | [fir.md](../language/fir.md), [test_fir_lower](../../tests/lang/test_fir_lower.flow), [test_dsp_forms](../../tests/lang/test_dsp_forms.flow). Error budgets are measured at 33 taps |
| Preserve domain operations through production IR | not met | filters are expanded to source before parsing, in [fir_lower](../../compiler/src/fir_lower.flow). #2767 |
| Recognise primitives and loop forms, keep a fallback | partial | `@fir(auto)` takes one loop shape, [test_fir_rates](../../tests/lang/test_fir_rates.flow) |
| Verifier, textual dumps, source mapping, recognition tests | partial | `FLOW_DSP_DUMP`, line counts kept, [script tests](../../tests/scripts/fir_lower.flow). There is no IR verifier |

## 2. Representation catalogue and legality

| Line | State | Evidence |
| --- | --- | --- |
| FIR direct, reversed coefficients, ring, split, mirror, mask, block state | done | `form=` in [fir_lower](../../compiler/src/fir_lower.flow), [test_fir_property](../../tests/lang/test_fir_property.flow), [dsp_validate](../../tools/dsp_validate/main.flow). `reversed` is never chosen automatically. No duplicated coefficient layout |
| Symmetric, half band, zero and constant taps, direct and transposed, SIMD, overlap-add and save | partial | [test_dsp_checked](../../tests/lang/test_dsp_checked.flow), [test_fir_lower](../../tests/lang/test_fir_lower.flow), [test_dsp_forms](../../tests/lang/test_dsp_forms.flow). Folding needs `relaxed`, literal taps and at most 64 of them |
| IIR direct forms, cascades, layouts, stability | done | [biquad_lower](../../compiler/src/biquad_lower.flow), [test_biquad](../../tests/lang/test_biquad.flow), `unstable_biquad` in [script tests](../../tests/scripts/fir_lower.flow) |
| Polyphase, decimation and interpolation, unused samples | partial | [fir_lower](../../compiler/src/fir_lower.flow), [test_fir_rates](../../tests/lang/test_fir_rates.flow). Rate stages are not fused with each other |
| FFT layout, real symmetry, twiddle reuse, radix and plan | partial | radix 2, one plan, [fir_lower](../../compiler/src/fir_lower.flow), [test_fir_rates](../../tests/lang/test_fir_rates.flow) |
| Oscillator recurrence and lookup under accuracy contracts | done | [dsp_forms](../../compiler/src/dsp_forms.flow), [test_dsp_checked](../../tests/lang/test_dsp_checked.flow), [test_dsp_forms](../../tests/lang/test_dsp_forms.flow) |
| Fuse stages, remove buffers, constants, dead channels, conversions | partial | `@chain` of two literal sections is one loop, [biquad_lower](../../compiler/src/biquad_lower.flow), [test_dsp_checked](../../tests/lang/test_dsp_checked.flow). Other chains keep a 256 sample buffer. No dead channel removal |
| Preconditions, equivalence argument, state map, memory, latency, numerics per candidate | partial | `FLOW_FIR_REMARKS=all` for each `@fir` form, [script tests](../../tests/scripts/fir_lower.flow). `@biquad` and the banks have no record. The equivalence argument is prose in [fir.md](../language/fir.md) |
| Reject unsafe rewrites | done | overlap fallback and `refused` checks in [script tests](../../tests/scripts/fir_lower.flow) |
| Mirroring kept distinct from coefficient reversal | done | `form=mirror` and `form=reversed` |

## 3. Automatic selection

| Line | State | Evidence |
| --- | --- | --- |
| Candidate generation and selection in the production compiler | done | `fir_choose` in [fir_lower](../../compiler/src/fir_lower.flow) |
| Bounded, deterministic, no rewrite cycles | done | one pass over each declaration, [fir_lower](../../compiler/src/fir_lower.flow) |
| Cost from instructions, registers, cache, bandwidth and more | not met | measured thresholds on tap count, call length and `memory=`. #2768 |
| Real time constraints, WCET | partial | no allocation or locks, stack bytes in remarks. No WCET analysis |
| x86-64 and AArch64 target features, SVE, GPU | partial | a constants column each, equal today. No ISA specific selection |
| Short and long filters, static and dynamic taps, channels, block size, update rate | partial | `block=`, call length at run time, [fir_lower](../../compiler/src/fir_lower.flow). Update rate is not an input |
| Offline calibration and static defaults | done | `FLOW_FIR_COSTS`, [fir_bench](../../tools/fir_bench/main.flow) |
| Opt out, forced candidate, remarks and reasons | done | `form=`, `FLOW_FIR_REMARKS`, [script tests](../../tests/scripts/fir_lower.flow) |
| Conservative fallback | done | `form=plain` or `mirror` on overlap, [fir_lower](../../compiler/src/fir_lower.flow) |

## 4. Production lowering and machine code

| Line | State | Evidence |
| --- | --- | --- |
| State, initialisation, packing and loops in C and MLIR | done | [fir_lower](../../compiler/src/fir_lower.flow), [dsp.yml](../../.github/workflows/dsp.yml) |
| Contiguous inner loops without wrap branches | done | `block_vectorizes` in [script tests](../../tests/scripts/fir_lower.flow) |
| Hoist indexing, packing and bounds checks | partial | span signatures check once a call, [test_dsp_checked](../../tests/lang/test_dsp_checked.flow). Pointer signals are unchecked |
| Vector loads, reductions, tails, unrolling, FMA | done | [fir_lower](../../compiler/src/fir_lower.flow). Strict filters never fuse |
| Alias, alignment, readonly and loop metadata | partial | `restrict` and `noalias` after the overlap test. No alignment |
| LLVM allocator and selection, custom backend only with evidence | done | no custom backend work |
| Scalar fallback, odd taps, unaligned, short blocks | done | [test_fir_property](../../tests/lang/test_fir_property.flow), [dsp_validate](../../tools/dsp_validate/main.flow) |
| ABI, reset, coefficient updates, block partition, C and MLIR parity | done | [test_fir_property](../../tests/lang/test_fir_property.flow), [dsp_validate](../../tools/dsp_validate/main.flow), [dsp.yml](../../.github/workflows/dsp.yml) |
| Source to assembly fixtures | partial | `block_vectorizes` in [script tests](../../tests/scripts/fir_lower.flow) reads the generated code of one case |

## 5. Correctness and verification

| Line | State | Evidence |
| --- | --- | --- |
| Reference and differential tests against every form | done | [test_fir_property](../../tests/lang/test_fir_property.flow), [dsp_validate](../../tools/dsp_validate/main.flow) |
| Impulse, random, extremes, NaN, subnormals, lengths, wrap, partitions, reset, updates | done | [test_fir_property](../../tests/lang/test_fir_property.flow), [test_fir_lower](../../tests/lang/test_fir_lower.flow) |
| Exact strict results, budgets for relaxed | done | [test_dsp_checked](../../tests/lang/test_dsp_checked.flow), [test_fir_rates](../../tests/lang/test_fir_rates.flow), [fir.md](../language/fir.md) |
| Fixed point saturation, overflow, rounding | done | [test_dsp_forms](../../tests/lang/test_dsp_forms.flow) |
| Property tests, proofs or translation validation | partial | [dsp_validate](../../tools/dsp_validate/main.flow). No proofs |
| Negative tests of illegal transformations | done | [script tests](../../tests/scripts/fir_lower.flow) |
| Sanitizers, no allocation or locks | done | `sanitized_*` checks in [script tests](../../tests/scripts/fir_lower.flow) |
| C and MLIR parity, unsupported targets reported | done | [dsp.yml](../../.github/workflows/dsp.yml), [fir.md](../language/fir.md) |

## 6. Performance evidence

| Line | State | Evidence |
| --- | --- | --- |
| Tap counts 8 to 1024 and larger, mono to multichannel, sample and block calls | partial | 8 to 1024 taps, mono, [benchmarks](dsp-lowering-benchmarks.md). No multichannel timings |
| Ring, split, mirror, reversed, SIMD and FFT against C | done | [benchmarks](dsp-lowering-benchmarks.md) |
| Cycles, throughput, latency distribution, size, memory, counters, spills | partial | nanoseconds, one sample latency and size, [benchmarks](dsp-lowering-benchmarks.md). No counters or distributions |
| Disassembly showing wrap arithmetic removed | done | inner loops for 64 taps on AArch64, [benchmarks](dsp-lowering-benchmarks.md) |
| x86-64 and AArch64 hardware, recorded | done | [benchmarks](dsp-lowering-benchmarks.md) |
| Regression thresholds, raw results | partial | `FIR_BENCH_CHECK` in [dsp.yml](../../.github/workflows/dsp.yml). Raw results are in the linked runs only |
| Selection against the best measured candidate | done | regret columns, [benchmarks](dsp-lowering-benchmarks.md) |
| Cases where generic lowering wins | done | [benchmarks](dsp-lowering-benchmarks.md) |

## 7. Delivery and documentation

| Line | State | Evidence |
| --- | --- | --- |
| Semantics, patterns, catalogue, contracts, flags, targets, cost, fallback | done | [fir.md](../language/fir.md) |
| Examples without layout annotations | done | [fir.md](../language/fir.md) |
| Pass pipeline and how to add operations, rewrites, forms, costs | done | [adding an operation](adding-a-dsp-operation.md) |
| CI for recognition, legality, lowering, correctness, assembly, performance | done | [dsp.yml](../../.github/workflows/dsp.yml). It has not run on GitHub yet |
| Mark obsolete prototypes | done | `@status Prototype` headers |
| Capability matrix | done | [fir.md](../language/fir.md) |
