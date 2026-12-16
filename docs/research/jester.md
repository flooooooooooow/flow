# Jester: recognition dynamics and selective information erasure

Jester is experimental and opt-in. It separates successful behavioural recognition of a program from identification of the original proprietary source representation. Public compiler source can be understood and locally observable behaviour can be copied, so Jester's defensible target is non-identifiability of selected original properties, even when the observer understands the transformation rules and predicts the observable behaviour correctly. It is not cryptographic secrecy and makes no claim of unbreakable protection. The design is in docs/design/jester.md, and the recognition-SSA model is in docs/research/recognition-ssa.md.

## Research contract

- Protected source properties S: the original proprietary properties that Jester tries to keep non-identifiable.
- Observable functionality F: the behaviour a local observer can measure.
- Public knowledge of Jester J: the public design, transformation rules and tooling that an observer may read.
- Cumulative observations O: the artifacts and behaviour an observer collects across builds and versions.
- Objective: the conditional leakage I(S; O | F, J) <= epsilon. Each evaluation states its source priors and observation model.
- Distinct claims, evaluated separately:
  - distinguishing behavioural equivalence
  - original-representation recovery
  - canonical-representation recovery
  - commercially-equivalent reconstruction
- Observer recognition recurrence: M_(t+1) = R(M_t, O_t). The test asks whether behavioural prediction converges while provenance uncertainty persists.
- Private transformation history and proof material stay out of release artifacts.
- An observer's incorrect but confident explanation is not, by itself, evidence of protection.

## Test-case matrix

All fixtures are owned and synthetic. Each is evaluated against ordinary Flow and matched stripped C++ baselines.

| ID | Fixture | Required result |
|---|---|---|
| J01 | FIR convolution over impulse, noise, DC, sweep and block-boundary inputs | match reference within declared precision and latency contract across all supported variants; test reset and arbitrary block partitioning |
| J02 | Stable state-space filter with multiple well-conditioned coordinate bases | match impulse, step and frequency response and long-running state; distinguish original basis recovery from transfer-function recovery |
| J03 | Two source equation decompositions with identical canonical semantics | under an explicitly defined equal prior and controlled build inputs, show identical public artifacts in erasure-only mode, or report a counterexample |
| J04 | Same observable transfer function with distinct source bases | observer may recover the transfer function; original basis classification should not exceed the prior-only baseline under the stated observation model |
| J05 | Deliberately identifiable gain parameter | recovery must succeed with enough observations; a negative control that prevents claiming erasure of observable properties |
| J06 | Stateful pathway transition at arbitrary legal sample or block boundaries | no discontinuity beyond tolerance, no lost state, no allocation or locks on the real-time thread, no deadline regression beyond budget |
| J07 | Invalid rewrite precondition, unstable transform, malformed or mismatched certificate | reject the transformation or certificate; never ship an unverified variant |
| J08 | Certificate checker on valid and invalid fixtures | accept all valid and reject all invalid; report checker latency separately from proof generation |
| J09 | Repeated seeded builds and different workspace paths | reproduce the private build manifest and intended artifact identity under controlled inputs; verify no private keys, source maps or proof material in distributables |
| J10 | Missing or invalid signature or expired entitlement in a test host | defined safe outcome, no crash, no NaN propagation, no project corruption, no uncontrolled output; preserve declared latency and recovery policy |
| J11 | AI observer given the public Jester design and held-out fixture artifacts | score original-property recovery, functional prediction and confidence independently; compare with prior-only and matched unprotected baselines |
| J12 | Observer receives 1, 2, 8 and 32 builds plus version history | plot cumulative property recovery and uncertainty; reject any claimed bound contradicted by combined observations |
| J13 | Canonicalisation of equivalent fixtures | record recovered invariants; any protected property recoverable from canonical form fails its protection claim |
| J14 | Auxiliary documentation and known-source training fixtures | repeat held-out recovery with public knowledge; distinguish source-prior effects from artifact leakage |
| J15 | Subsystem-specific recovery in a synthetic multi-stage DSP chain | score commercially relevant property recovery separately from whole-program reconstruction |
| J16 | Black-box surrogate on a synthetic filter and nonlinear processor | measure held-out behavioural fidelity; report successful cloning separately even when source provenance stays ambiguous |
| J17 | Timing, memory and CPU/GPU observation audit | document measured leakage and observation-model limits; do not infer absence of leakage from a failed test |
| J18 | ABI, C/MLIR parity, serialization, callbacks, reset, NaN/Inf policy and bootstrap regressions | all existing applicable gates pass; unsupported routes fail explicitly |

## Implemented in this first slice

The first slice is owned Flow fixtures under tests/lang, three compiler
modules (`compiler/src/jester.flow`, `compiler/src/symbol_obfuscation.flow`,
`compiler/src/jester_statespace.flow`), and a harness tool. All modules are
test-only, so flowc and the bootstrap C are untouched. It covers the matrix as
follows:

- J01: FIR convolution equivalence across block partitions of 1, 3, 7 and the
  whole buffer, over impulse, DC, noise and sweep inputs, with reset.
- J02: a stable 2-state system and a similarity-transformed basis share the
  impulse response while the state matrix differs; the basis is erased.
- J03, J04: erasure-only identical public artifacts under distinct provenance,
  and basis non-identifiability at the prior baseline.
- J05: identifiable-gain positive control (recovery succeeds, as it must).
- J06: a stateful real-time transition with no allocations, no locks, state
  preserved, and no deadline regression beyond budget.
- J07: rejection of invalid transitions and malformed certificates.
- J08: certificate checker accepts valid and rejects invalid, with checker
  cost recorded separately from proof-generation cost.
- J09: reproducible seeded builds, path-independent, with no secret identity in
  the stripped artifact.
- J10: safe outcome on integrity failure.
- J11, J12: recognition dynamics over 1, 2, 8 and 32 builds, with positive and
  negative controls and a Brier calibration check.
- J13: canonical-form leakage detection (a label recoverable from the canonical
  form fails its claim).
- J14: an imbalanced known-source prior raises raw accuracy while the erased
  artifact adds nothing, so prior effects are separated from artifact leakage.
- J15: per-subsystem recovery in a three-stage DSP chain, scored independently
  from whole-program reconstruction.
- J16: black-box surrogate behavioural fidelity by RMS error, reported on its
  own.
- J17: an observation audit that records measured leakage and reads an
  unobserved channel as inconclusive rather than clean.
- J18: Jester's runtime invariants, reset, NaN policy and explicit unsupported
  verdicts. The full ABI, C/MLIR parity and bootstrap gates run in CI.

The verdict harness is `./flow tool jester_eval`. The symbol-obfuscation
milestone of #1980 (ABI preservation, diversification, release stripping) has
its own fixtures, `test_symbol_obfuscation.flow` and
`test_symbol_reproducible.flow`.

The adversarial-semantic-compilation extensions are implemented as further
test-only modules with their own fixtures:

- Representation diversification (`compiler/src/jester_diversify.flow`,
  `test_jester_diversify.flow`): deterministic seeded selection among
  equivalent lowerings, an explicit per-family equivalence obligation, and a
  canonicalisation-survival check that measures the final form rather than
  intermediate IR.
- Signed entitlements (`compiler/src/jester_entitlement.flow`,
  `test_jester_entitlement.flow`): asymmetric verification where the client
  holds only public key images, with key rotation, a revocation list, an
  offline grace window and a defined safe outcome. The signature primitive is
  a reduced-width Lamport reference construction, stated as such, with no
  security-parameter claim.
- Forensic watermarking (`compiler/src/jester_watermark.flow`,
  `test_jester_watermark.flow`): per-customer codes encoded redundantly across
  diversification sites, recovered by a quorum vote. Heavy tampering returns
  unattributable rather than naming the wrong customer. This is attribution
  after the fact, and it does not prevent copying.

Not yet wired: the transformations are not yet applied inside the live cgen or
MLIR lowering path, so flowc's default output is unchanged. That wiring is a
recorded design decision in docs/project/Questions.md and the next narrow pull
request in the delivery order. A production entitlement build swaps the
reference Lamport primitive for a vetted full-width scheme.

## Quantitative protocol and gates

- Pre-register protected properties, observer information, source priors, budgets, metrics and held-out fixtures before evaluation.
- For finite balanced provenance classification (for example 8 equally likely labels, prior accuracy 12.5%), require the upper 95% confidence bound on excess recovery accuracy to be no more than 5 percentage points above the prior baseline. Use enough independent trials to resolve that margin. This is not proof of zero mutual information.
- Record prediction error, provenance accuracy, confidence calibration (Brier score or expected calibration error) and uncertainty as observations accumulate.
- Include a positive control with recoverable provenance, and a negative control with identical public artifacts.
- Do not optimize for observer mistakes.
- Exact arithmetic rewrites: require exact equality where the domain permits.
- Floating point: predefine absolute and relative tolerances, stability and latency per fixture. Report maximum and RMS error, long-run drift and exceptional-value behaviour.
- Real-time fixtures: require zero observed deadline misses and no new audio-thread allocations or locks. Report p50, p99, p99.9 and max latency, and memory overhead. Measurement is not a formal WCET proof.
- Run at least three independent compilation seeds, and use statistically justified sample sizes.
- Report negative results, confidence intervals, test hardware, compiler revision, model versions and budgets.
- Add machine-readable per-property verdicts: proven under stated assumptions, empirically supported, failed, inconclusive or unsupported.
- Never infer security solely from a decompiler failure.

## Non-goals

- No claim of universal resistance or unbreakable DRM.
- No long-term signing secret embedded in client binaries.
- Does not depend on detecting investigators, on secrecy of compiler rules, or on inducing model hallucination.
- Preserves legitimate debugging and security analysis.
- A large equivalence class does not count as security by itself.

This is a research roadmap, and guarantees are scoped to the stated observation model and mathematical domain.
