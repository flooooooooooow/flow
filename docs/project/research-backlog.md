# Research backlog

This page holds the unfinished work of the research programmes that were
tracked as GitHub issues until 2026-12-09. Each issue was audited against
`main` at `09f309f0a`, its finished parts were recorded, and the issue was
closed with a link to its section here. Nothing below is claimed as done.

An entry leaves this page when someone takes it. Open one issue for that
entry, claim it as `agentic-loop.md` describes, and delete the entry in the
pull request that finishes it.

Each entry carries one of three marks:

- **Ready**: an agent can do it on a Mac or a small Linux machine.
- **Owner**: it needs a design decision first. See
  [standing decisions](standing-decisions.md).
- **Hardware**: it needs a GPU, an audio device, external data or long
  compute that this project does not have on hand.

## Stable KL divergence (was #1806)

On `main`: exponential, normal and Poisson KL with analytic gradients
(`lib/stdlib/stable_kl.flow`, #1808, #1853), categorical KL from logits in
f64 and f32 (#1865, #1870), and a cross-check of the analytic gradient
against the reverse-mode tape (#1877).

| Work | Mark |
|---|---|
| Inventory of KL callers in this repository and the ecosystem repositories | Ready |
| Contract for reductions, underflow and dtypes in `Questions.md` | Owner |
| The 15 remaining same-family distributions, about four per pull request, each with high-precision reference values and boundary cases | Ready |
| KL for normalised probability vectors and for elementwise log targets | Owner |
| A pinned, checksummed subset of the `stablekl` benchmark scored in CI, and a recorded score for the full set | Ready |
| Register the analytic backward pass with autodiff and the tensor types | Owner |
| f16 and bf16 entry points | Owner |
| Put the stable KL tests in the MLIR corpus and forbid fast-math on the compensated terms | Ready |
| A GPU kernel for logits KL with a deterministic reduction | Hardware |
| Benchmarks against upstream `stablekl` and PyTorch | Hardware |

## Verified synthesis (was #1793)

On `main`: the pinned baseline and inventory
(`docs/research/verified-synthesis-baseline.md`, #1795) and a first positive
and negative corpus (`tests/lang/test_verified_synthesis_baseline.flow`).
Phases VS-01 to VS-13 have no code.

| Work | Mark |
|---|---|
| VS-00: extend the baseline corpus to IEEE corner cases, bounded arrays, stateful DSP, an ODE invariant and secret sinks | Ready |
| VS-00: design review of the evidence contract, its budgets and its trusted base | Owner |
| VS-01: obligation and evidence fields on `FlowcSemanticFact`, with tests for stale and forged evidence | Owner |
| VS-02: SMT-LIB encoding of the pure integer fragment and an optional pinned solver adapter | Owner |
| VS-03: counterexample artifact, replay, and a bounded generate, check and refine loop | Owner |
| VS-04: translation validation of one pure integer FIR transform | Owner |
| VS-05: non-vacuity and specification mutation controls | Owner |
| VS-06: contract entailment across a chain of functions | Owner |
| VS-07: typed candidate grammar for pure scalar expressions | Owner |
| VS-08: bounded floating-point error evidence for one kernel | Owner |
| VS-09: information-flow threat model and a restricted checker | Owner |
| VS-10: artifact manifest and an independent verifier | Owner |
| VS-11: validated lowering of one GPU kernel | Hardware |
| VS-12 and VS-13: agent workflow and pilots in other repositories | Owner |

## Biological simulation corpus (was #1783)

On `main`: the baseline gate for all 81 programs
(`tests/scripts/biology_corpus.flow`, #1802), C and MLIR builds that match
for all 81 (#1879), `flow` blocks in 39 files (#1791) and enums in five
programs. The per-example record is
`docs/project/biological-simulation-audit.md`.

| Work | Mark |
|---|---|
| Enum and `match` for the remaining integer selectors, one domain per pull request: `moran_process`, `rock_paper_scissors`, `ant_pheromone`, `coral_ballistic`, `eden_growth`, `flocking_patterns`, `sandpile`, then a survey of `examples/neuro` | Ready |
| Units in one pilot domain | Owner |
| Separate state, integration, validation and rendering in one pilot domain | Owner |
| Timing distribution and allocation table on a documented machine | Ready |
| Adoption matrix by feature, with evidence for each row | Ready |
| Refresh the three domain READMEs | Ready |
| Audit the standalone biology repositories | Owner |

## GPU audio (was #1748)

On `main`: bit-exact parity with the CPU reference on Metal and Vulkan for
the voice kernels in `tests/gpu_lower/kernels/` (#1764 to #1778), the voice
independence proof (#1899), and the runtime design as a proposal
(`docs/gpu/audio-voice-batching.md`, #1825).

| Work | Mark |
|---|---|
| Aliasing: two kernel arguments that share one buffer, as a parity case or a documented refusal | Ready |
| Accept or revise the resident runtime design | Owner |
| Compiler pass from a single-voice `@gpu` recurrence to a batched kernel | Owner |
| Resident Metal engine with a producer thread and a bounded output queue | Hardware |
| Audit of the audio callback, with counters and fault injection | Hardware |
| Benchmark of CPU against GPU over 60 seconds, with latency percentiles | Hardware |
| Offline bank renderer with a golden audio file | Ready |
| Multitimbral MIDI demo | Hardware |
| Differentiable modal fitting | Owner |

## Feature census, FM-001 (was #1714)

On `main`: the source census (`scripts/tools/idiom_census`), feature
evidence with anchor roles and reference states
(`scripts/tools/feature_evidence`, #1722, #1736, #1816), and the pinned
revision record (`docs/project/idiom-modernization/census-revision.json`,
#1781, #1837).

| Work | Mark |
|---|---|
| FM-003: decide the feature ID schema and who owns the registry | Owner |
| Reconcile the `doc_coverage`, `parse_coverage` and feature family inventories, with omissions flagged | Ready |
| Stable feature IDs with provenance | Owner |
| Lifecycle levels and exact parser, checker and lowering anchors, one family per pull request | Ready after the schema |
| Measured backend support for each feature | Ready after the schema |
| Positive and negative fixtures and a teaching example for each feature | Ready after the schema |
| Audit of the 13 source partitions and rules for the adoption denominator | Ready |
| The final pinned census with output digests | Ready after the rest |

## Semantic modernization programme (was #1713)

The programme is defined by
[`idiom-modernization/START-HERE.md`](idiom-modernization/START-HERE.md) and
its 50 work packages in `idiom-modernization/work-packages.json`. That file
is the backlog. Three packages have a finished slice: FM-002 (#1739), FM-007
(#1715) and FM-012 (#1741, #1745, #1788, #1790). FM-014 has one contract
(#1712). The rest have none.

Take the highest-priority package whose dependencies are met, as `AGENTS.md`
describes. FM-003 and the semantics packages FM-010 to FM-021 need an owner
decision before code. FM-060 to FM-066 are in other repositories.

## Compiler research (was #1668)

On `main`: the experiment contracts that check legality before cost and
refuse an illegal rewrite (`tools/compiler_research/`, #1669, #1836), and
the recurrence representation selector (`tools/fir/representation_experiment.flow`,
#1833). The issue's first success criterion is met by these.

| Work | Mark |
|---|---|
| Workload baseline for an oscillator, an IIR filter, GEMM, a PDE step and a controller, with digests, commands and variance | Ready |
| A: recurrence and semiring lowering with a scalar fallback | Owner |
| B: equality saturation on restricted FIR-G that respects effects | Owner |
| C: advisory candidate ranking from profiles | Owner |
| Ledger of proofs and validations for optimizer decisions | Owner |
| D: a virtual backend described by an ISA model | Owner |
| MLIR transform search with target profiles | Owner |
| E: sandboxed lowering proposed by a model, with verification | Owner |
| F: proofs for a subset of PTX kernels | Owner |
| G: scheduling contracts that state time and resources | Owner |
| H: evaluation of a generated VM or JIT | Owner |

FIR-G certification (#1796) finished and closed. Its follow-ups belong here:

| Work | Mark |
|---|---|
| Extend the interaction-net translation to zero, products of two computed factors, and locals | Ready |
| A parallel reducer for a measured critical path | Owner |
| Execution-time and allocation bounds before `@rt_safe` regions are admitted | Owner |

## MLIR lowering modules (from #1576)

The acceptance criteria of #1576 do not require these, and its checklist
listed them. `compiler/src/mlirgen.flow` is 22,960 lines.

| Work | Mark |
|---|---|
| Move pointer arithmetic, loads, stores, span fields and memref decay into `mlir_pointer.flow` | Ready |
| Move type layout that depends on the AST out of `mlirgen.flow` | Ready |
| Move effect dispatch and vtable emission | Ready |
| Move symbol and import lowering | Ready |
| An automated byte comparison of the Stage-A C on macOS | Owner |

## Sofia PDE engine and its three benchmarks (were #1650 to #1653)

This work lives in the package repository [`flow-numerics`](../packages/flow-numerics.md), and its
backlog is tracked there. Core Flow keeps the compiler and runtime features
the package needs. The record of the move is in `Questions.md`.

Three results cannot be reached with what the project has today, and no
entry should claim them until that changes:

- The Waal comparison needs the Rijkswaterstaat model package, which a named
  person has to request.
- The Amsterdam run and the AhmedML run at full size need a GH200 class GPU.
- The reference time series and the run provenance of the showcase cases are
  unpublished.
