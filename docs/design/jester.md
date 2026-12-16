# Jester design: selective information erasure

Jester is an experimental, opt-in research subsystem in flowc. It studies one
question. When a program is compiled and shipped, an observer with the binary
can measure what it does. Can the compiler make it hard to tell which of
several equivalent source representations produced that behaviour, even for an
observer who knows exactly how Jester works?

Jester does not hide what a program does. Local execution exposes the
input/output behaviour, and that behaviour can be copied. Jester also does not
provide cryptographic secrecy and makes no claim of unbreakable protection. Its
defensible target is narrower: non-identifiability of a chosen source property
when the observer already predicts the observable behaviour correctly.

This document records the design decision for the first slice. The research
plan, the full test matrix and the measurement protocol are in
[docs/research/jester.md](../research/jester.md). The certificate model Jester
builds on is in [docs/research/recognition-ssa.md](../research/recognition-ssa.md).

## What is protected, and what is not

Three quantities separate the claims.

- F, the observable functionality. The input/output map that local execution
  exposes. Jester assumes F is recoverable and measures how well an observer
  recovers it.
- S, a protected source property. Which of several equivalent source
  representations produced the artifact: a state-space basis, an equation
  decomposition, a provenance label. This is the quantity Jester tries to keep
  non-identifiable.
- J, public knowledge of Jester. The transformation rules are public. A
  protection claim that depends on the rules staying secret does not count.

The research objective is a bound on conditional leakage, I(S; O | F, J) <=
epsilon, where O is everything the observer accumulates across builds,
experiments and auxiliary knowledge. The compiler can report an empirical proxy
for this leakage. It does not assert the information-theoretic bound.

## Threat model

The attacker has full local access to the binary, decompilers, debuggers,
memory inspection and symbolic execution. The attacker can run AI agents, can
compare multiple customer or version builds, and can run adaptive black-box
experiments. The attacker reads this design.

Recovery targets are measured separately, because they are different problems:

- original source recovery,
- mathematical formulation recovery,
- equivalent implementation recovery,
- secret extraction,
- licence bypass,
- redistribution.

Local observable behaviour can be copied. Source non-identifiability is not
secrecy. Long-term signing secrets are never embedded in client binaries.

## The first slice

The first slice sits entirely on top of the existing recognition-SSA
certificate model. It adds no new language syntax, no public API change, and
nothing to the flowc bundle. Every piece is a new file verified by
`./flow test-lang` or `./flow tool`, so the bootstrap C is untouched. It
covers the Jester matrix J01 through J18 as owned fixtures and a verdict
harness, and the #1980 symbol-obfuscation foundation.

Six test-only modules carry the work. `compiler/src/jester.flow` is the core.
`compiler/src/symbol_obfuscation.flow` is the #1980 naming foundation.
`compiler/src/jester_statespace.flow` holds the small SISO linear algebra for
the state-space fixture. `compiler/src/jester_diversify.flow` selects and
audits equivalent lowerings. `compiler/src/jester_entitlement.flow` verifies
signed entitlements. `compiler/src/jester_watermark.flow` embeds and recovers
forensic customer codes.

The core module `compiler/src/jester.flow` provides:

- A variant model. `FlowcJesterVariant` carries a provenance label S, a public
  fingerprint of the observable behaviour F, a private fingerprint of the full
  source, and a finite observation of F for certificate checks.
- Erasure-only mode. `flowc_jester_erasure_check` decides whether a set of
  variants with distinct provenance present one identical public artifact.
  `flowc_jester_public_leaks_provenance` is its negative control: it reports
  when the public artifact tracks provenance and so leaks it.
- Output fingerprints at a declared precision, so a numeric tolerance becomes
  an exact artifact match (`flowc_jester_fingerprint_f64`,
  `flowc_jester_max_abs_err`).
- Verified transitions. `flowc_jester_transition_ok` admits a variant
  transition only when the ordinary discrete refinement holds and every
  recognition contract stays within budget. Profitability never bypasses the
  certificate.
- A defined safe outcome. `flowc_jester_integrity_outcome` and
  `flowc_jester_apply` turn a missing or invalid entitlement into a
  latency-compatible pass-through. An integrity failure never yields undefined
  behaviour, a NaN, or uncontrolled output.
- Recognition dynamics. `FlowcJesterObserver` runs the recurrence
  M_(t+1) = R(M_t, O_t). It records provenance accuracy against the prior
  baseline, behavioural prediction error and a Brier calibration score, and
  produces a machine-readable verdict.

Verdicts are explicit and never inferred from an observer's failure alone:
proven under stated assumptions, empirically supported, failed, inconclusive,
or unsupported. A verdict on too few observations is inconclusive, because one
trial cannot resolve a small margin; `flowc_jester_leakage_verdict_n` encodes
that resolution requirement.

### Fixtures and harness

Owned, synthetic fixtures under `tests/lang/`:

- `test_jester_fir.flow` (J01). A streaming FIR filter matches a reference
  convolution exactly across block partitions of 1, 3, 7 and the whole buffer,
  over impulse, DC, pseudo-noise and sweep inputs, with a clean reset each run.
- `test_jester_erasure.flow` (J03, J04). Two equivalent source forms of one FIR
  (a cascade and its expanded taps) produce a bit-identical public artifact.
  Provenance is erased from that artifact, and a balanced observer stays at the
  prior baseline.
- `test_jester_dynamics.flow` (J11, J12). Over 1, 2, 8 and 32 builds the
  behavioural prediction error falls while provenance recovery stays at the
  prior. A positive control with recoverable provenance returns a failed
  verdict, and a calibrated observer scores a lower Brier than an overconfident
  wrong one.
- `test_jester_control.flow` (J05, J07, J10). An identifiable gain is recovered
  (positive control). Invalid transitions and certificates are rejected. An
  integrity failure returns the safe pass-through.
- `test_jester_statespace.flow` (J02). A 2-state system and a
  similarity-transformed basis share the impulse response while the state
  matrix differs.
- `test_jester_certificate.flow` (J08) and `test_jester_realtime.flow` (J06,
  J17). The checker accepts valid and rejects invalid transitions with checker
  cost recorded apart from proof cost; a real-time transition keeps its state
  with no allocation, lock or deadline regression; an unobserved channel reads
  as inconclusive.
- `test_jester_canonical.flow` (J13, J16) and `test_jester_knownsource.flow`
  (J14). Canonical-form leakage is detected, surrogate fidelity is measured,
  and a known-source prior is separated from artifact leakage.
- `test_jester_chain.flow` (J15, J18). Per-subsystem recovery in a three-stage
  chain, plus reset, NaN policy and explicit unsupported verdicts.
- `test_symbol_obfuscation.flow` and `test_symbol_reproducible.flow`. The
  #1980 foundation: ABI preservation across seeds, internal diversification,
  release stripping, reproducible seeded builds, and no secret in the artifact.
- `test_jester_diversify.flow`. Deterministic seeded plans, per-release
  diversity, the equivalence obligation, and canonicalisation survival.
- `test_jester_entitlement.flow`. Signed entitlement verification with
  tamper, expiry, offline grace, revocation, key rotation and unforgeability
  without the secret.
- `test_jester_watermark.flow`. Watermark recovery under one flip, customer
  distinction, and refusal to misattribute under heavy tampering.

Harness: `./flow tool jester_eval` prints a machine-readable per-property
verdict table and exits nonzero if any property misses its expected verdict.

## Delivery order

The order follows the issue. The symbol, ABI and artifact milestone comes
first and is independent of Jester. Then the representation inventory and the
versioned design, the equivalence infrastructure, the first compile-time
transformations, seeded build integration, the adversarial benchmark harness
and the experimental extensions, each in a narrow pull request. This slice
lands the certificate reuse, the erasure and recognition-dynamics measurement,
the whole J01 to J18 fixture matrix, the controls, the harness, and the
name-level symbol obfuscation with its ABI, diversification and stripping
checks, seeded representation diversification with an equivalence obligation,
asymmetric signed-entitlement verification with rotation, revocation and
offline grace, and forensic watermarking. It does not yet wire the
transformations into the live cgen or MLIR lowering path, so flowc's default
output is unchanged. The entitlement signature is a reduced-width Lamport
reference; a production build swaps in a vetted full-width scheme.

## Non-goals and residual pathways

- No claim of universal resistance or unbreakable DRM.
- No long-term signing secret in a client binary.
- No dependence on detecting investigators, on secret compiler rules, or on
  inducing model mistakes. Legitimate debugging and security analysis stay
  possible.
- A large equivalence class is not security by itself. The measurement reports
  what an observer recovers, and a recoverable property fails its claim.

Guarantees are scoped to the stated observation model and mathematical domain.
This is a research direction with measured first results. It is not yet a
finished protection profile.
