# Proposal: what makes Flow distinctive, and where should its semantics go next?

Flow's most compelling thesis is that the model is the program: instead of merely expressing operations on data, the language should express how systems evolve through time and let the compiler derive an executable implementation.

I'd like to open a design conversation about what would make that thesis technically distinctive, testable, and useful beyond the current examples.

### The ideas worth preserving

Evolution as a first-class abstraction. A system's state, parameters and evolution equations should remain visible to compiler analyses rather than being immediately reduced to generic loops and arithmetic.

Self-hosted, deployable systems engineering. The self-hosted `flowc` and portable C backend are important foundations; the deeper research features should not require an enormous toolchain just to execute ordinary programs.

Effects, timing, memory and numerical behaviour as contracts. These are natural candidates for explicit, checkable representations rather than scattered conventions.

One model, multiple valid representations. Differential, discrete, SSA, control-theoretic, numerical and target-specific forms might all be derived from a source-level model, with explicitly recorded assumptions.

### Proposed research direction: representation-aware optimization

Most compilers primarily establish that transformations preserve a chosen notion of observable behaviour. Could Flow also track which information about the original system survives each transformation?

Two transformations could be equivalent under output tests but very different for later stability analysis, diagnostics, symbolic reconstruction, differentiation, timing proof or optimization.

That suggests separating at least three questions:

1. Semantic preservation: what behaviour is preserved, and under which assumptions?
2. Representation loss: what structure, provenance, units, dynamical meaning or proof evidence is discarded?
3. Downstream utility: what analyses and transformations remain possible afterward?

An optimization is selected according to the analyses and deployment guarantees that must remain available. Information loss can be permitted when it is explicit, justified and testable.

### Concrete experiment

Choose a small, reproducible set of systems from the existing repository: a damped oscillator, a discrete controller, a reaction-diffusion model and a real-time DSP kernel.

For each, compare multiple legal lowering and optimization paths while measuring runtime, memory, numerical error, and which source-level properties can still be recovered or checked.

Start with a small contract and a machine-readable transformation report. Establish baseline equivalence first; do not claim formal guarantees without proofs or appropriately scoped validation.

### Initial experiment contracts (#1668)

Decision recorded 2026-11-30 for the bounded experiments tracked by
[#1668](https://github.com/flooooooooooow/flow/issues/1668). These contracts
govern opt-in research tools and reports. Flow language semantics, production
compiler defaults, and public optimizer APIs keep their existing contracts.
Each implementation remains a separate reviewed slice.

#### Semantic representation

Use interoperable typed projections with retained source identity and
provenance. Flow source semantics remain authoritative. FIR-G is the first
optimization input for control and recurrence experiments. Denotational IR
carries structured evolution behavior where that structure matters. MLIR
records target lowering decisions. A projection states its source revision,
semantic unit, assumptions, and transformations that produced it.

Each rewrite gets authority from a rule checker over its declared input
domain. The checker proves or validates that rule's preconditions.

#### Equivalence and numerical behavior

The default equivalence contract is bit-exact observable behavior, including returned values, memory writes, I/O, exceptions, panic behavior, atomics, and externally visible ordering.

Integer rewrites respect the source integer width, signedness, overflow behavior, and casts. Algebraic identities are enabled only when the checker establishes those conditions.

Floating-point reassociation, contraction, reciprocal substitution, and
transformations involving NaNs or signed zero require a named numerical model
and explicit error bounds. A measured tolerance establishes only the tested
empirical result. Missing numerical assumptions produce `unverified` and
cannot authorize candidate selection.

#### Effects and ordering

Effectful operations carry an ordered dependency in the experimental
representation. The order covers state reads and writes, I/O, panic or
exception, atomics, concurrency, and foreign calls. Unknown effects form a
barrier across which rewrites preserve operation order.

Reordering and elimination are legal only when the checker proves that affected operations are pure under the recorded effect model. An incomplete effect summary is treated as unknown. A diagnostic or report records the rejected rule and the missing or conflicting effect fact.

#### Legality, evidence, and authority

Legality and profitability are separate results. A schema checker, proof, or
translation validator may establish legality for its stated input domain.
Differential tests and numerical comparisons provide empirical evidence for
their tested inputs and tolerances. Timing samples describe measured runs.
Cost estimates rank candidates after the legality gate passes.

The result states one of `proven`, `rejected`, or `unverified`, together with
the evidence kind and scope. `proven` is reserved for a machine-checked result
whose assumptions and input domain are recorded. Tests and measurements are
labeled as empirical. An absent proof or validator result stays `unverified`.

The project maintainer can promote an experimental result into a production
compiler guarantee after human CODEOWNER review. Review covers the
implementation, assumptions, negative cases, and independent verification
evidence.

#### Timing, resources, and search

Measured latency, estimated cost, and formal WCET bounds are distinct fields.
Repeated runs and observed maxima provide measured latency. A WCET claim
requires a separately reviewed machine model and a sound analysis for it.

Every search has explicit limits for candidate count, iteration count, scratch
memory, and wall time. Candidate order and tie-breaking are deterministic. On
budget exhaustion, the source representation remains the fallback and the
report records the exhausted limit.

Resource estimates and measured peak use name the target, compiler revision, allocator or runtime, and measurement method. An estimate is never represented as a measured bound.

#### Target order and untrusted proposals

Start equality-saturation work on the restricted typed FIR-G pure subset.
Preserve a scalar fallback and validate end-to-end behavior before connecting
another compiler stage. MLIR equality saturation follows after that gate and
keeps MLIR verification and backend parity as separate evidence.

ISA generation begins with a small virtual target described by a versioned
instruction and resource table. The first experiment checks deterministic
acceptance and rejection plus differential execution against the Flow
reference. Vendor hardware claims require a separate validation stage.

AI or external tools may propose candidates. Proposals are untrusted data. A
deterministic checker accepts or rejects them before candidate selection.
Execution requires the repository's existing OS containment and an
independent runtime validation path. Ordinary builds remain offline and
model-free.

#### Experimental report

The runner may emit deterministic JSON with an explicit schema version. Schema
1 stays experimental. A public library or FlowStudio contract requires its
own design and compatibility review.

Research reports record, when applicable:

- source revision, program digest, semantic unit, source span, and projection provenance;
- candidate identifier, rewrite rule, preconditions, and input/output representation digests;
- effect-order result and preserved properties;
- numeric model, assumptions, and error bounds;
- target triple, compiler version, cost-model version, seed, and search limits;
- estimated cost, measured latency with repetitions and variance, measured
  resource use, and any formal bound as separately typed evidence;
- validation result, evidence kind, scope, rejection reason, and fallback choice.

Unavailable fields are explicit as `unknown` or `unverified`. Cost scores
provide no evidence of proof, timing guarantees, or benchmark parity.

#### Negative cases

Each optimizer slice adds tests that reject an invalid identity, an
effect-order violation, an unsupported numerical rewrite, and a malformed or
out-of-domain proposal. Resource-limited search demonstrates deterministic
fallback. Tests exercise the changed checker path and fail if the relevant
guard is removed.

The current `compiler_research` tool checks a small set of exact i32
identities. Its `estimated_cost` is a ranking input. Runtime measurements and
WCET bounds require separately typed evidence. This decision sets the
contract for later slices; the current report implements only a subset of the
fields above.

### Remaining research questions

Which source properties should every typed projection preserve, and how
should the compiler detect their loss across a sequence of transformations?

Which proof obligations and independent checks are sufficient before a
research projection can enter production compiler paths?

How can effect order, timing constraints, and memory-safety obligations share
verification machinery while keeping ordinary compilation practical?

Which end-to-end workload can compare representation retention, output
behavior, runtime, and memory against a stable compiler baseline?

This is a design discussion. It does not claim that all these capabilities are implemented. The stable production compiler and experimental research surfaces remain clearly distinguished.

Relevant context: [Vision](../../VISION.md), [Language design](../language/language_design.md), [Stability policy](../../STABILITY.md).

Interested in concrete counterexamples, simpler formulations, and suggestions for a first falsifiable prototype.
