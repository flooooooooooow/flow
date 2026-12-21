# Mechanically verified Flow programs: implementation contract (proposal)

This extends the existing [VS-00 baseline](verified-synthesis-baseline.md) and [verified synthesis backlog](../project/research-backlog.md), formerly #1793. It does not replace them or change stable language semantics. Reference: [Rattle](https://github.com/anthropics/rattle), its [program logic and backend](https://github.com/anthropics/rattle/tree/main/rattle) and [threat model](https://github.com/anthropics/rattle/blob/main/rattle/docs/THREAT_MODEL.md). Rattle is a research preview with known soundness gaps; it is not a trusted production dependency.

## Objective and architecture

Prove AI-authored or human-authored programs against independently controlled specifications. Separate source/IR correctness, translation correctness and executable correctness. Reuse the existing Flow compiler and optional flow-verify package; do not create a second ledger or proof syntax. AI proposes code, invariants and proofs, never verdicts. The independent checker decides. Ordinary builds remain compatible; a proposed opt-in verified build fails closed on unresolved obligations. No public CLI spelling is approved here.

| Existing anchor | Reuse |
| --- | --- |
| compiler/src/semantic_facts.flow | Bind obligations and evidence to existing facts or compatible sidecar |
| compiler/src/semantic_pipeline.flow | Ledger and independently checked promotion |
| compiler/src/dynamic_invariants.flow | Candidate discovery, not proof |
| compiler/src/proof_lower.flow | Preserve proof obligations before erasure |
| compiler/scripts/parity_proofs.flow | Preserve syntax and documentation parity, not truth |
| lib/verify/ and examples/verify/ | Lemma and theorem corpus; classify actual proof status |
| formal/ | Existing Lean experiments; audit placeholders and axioms |
| tools/compiler_research/ and Jester | Reuse transformation candidates and equivalence controls |
| guarantee blocks | Preserve runtime enforcement until static discharge is established |

## Dependency-ordered checklist

### VS-00: baseline and trust decisions
- [ ] Pin source revision, compiler, solver, proof kernel and toolchain identities; inspect current proof lowering, tests and fact consumers.
- [ ] Extend existing oracle corpus to integer boundaries, IEEE NaN/Inf/signed zero, arrays, stateful DSP, discrete/continuous invariants and actual secret sinks.
- [ ] Approve exact scalar semantics (width, signedness, overflow, division by zero, shifts, evaluation order, traps), trusted base and resource budgets. Record unresolved semantics in Questions.md.
- [ ] Inventory proof corpus: parsed, documented, assumed, tested, bounded, independently proved; never infer truth from a generated proof document.

### VS-01: evidence boundary
- [ ] Bind canonical typed obligation, assumptions, subject/reference digests, dependency digests, semantic version, target and checker identity to evidence.
- [ ] Require independent validation before optimizer promotion; keep existing untrusted status fields from authorizing verified rewrites.
- [ ] Reject stale, forged, mismatched, malformed and cyclic evidence; distinguish unknown, refuted, tested, bounded, guarded and proven.

### VS-02: first actual verifier
- [x] Check the same reviewed increment return-value contract against the exact Flow source, independently evaluated typed MLIR, and linked Linux x86-64 executable for all 256 byte inputs. See the [bounded increment slice](#same-subject-typed-mlir-and-linux-x86-64-increment-evidence).
- [ ] Define restricted typed scalar IR and independent reference semantics; initially exclude pointers, floats, effects, recursion, concurrency and FFI.
- [ ] Generate verification conditions from existing theorem/assume/therefore AST before proof erasure; distinguish local assumptions from globally authorized axioms.
- [ ] Encode fixed-width integer/boolean obligations in SMT-LIB, including definedness and traps. Check reference model against exhaustive small domains.
- [ ] Invoke a pinned optional solver using std.process with bounded resources and no shell. Missing solver, timeout, unsupported input and malformed output fail closed.
- [ ] Replay SAT witnesses in independent evaluator; distinguish solver-trusted UNSAT from independently checked proof certificates.
- [ ] Evaluate Lean 4 as certificate kernel and Rattle/AnTT as research reference; choose a pinned certificate format with independent checking. No unchecked sorry/admit, arbitrary axioms or proof holes.

### VS-03 to VS-07: program logic and synthesis
- [ ] VS-03: machine-readable counterexamples, replay, bounded generate/check/refine loop; no model-authored verdicts.
- [ ] VS-04: translation validation for one pure integer FIR transform, including traps and definedness; connect to existing optimizer and Jester controls.
- [ ] VS-05: non-vacuity witnesses, specification mutation, independent reference contracts, immutable reviewed specification digests.
- [ ] VS-06: function pre/postconditions, caller/callee entailment, loop invariants, termination measures, frame conditions; review syntax separately, prefer existing proof vocabulary.
- [ ] VS-07: typed candidate grammar; proof obligations for every candidate and compositional proof dependencies.

#### Bounded scalar checking, replay and synthesis

The opt-in scalar checker from [#2035](https://github.com/flooooooooooow/flow/pull/2035)
compares values and definedness in a finite postfix model. Replay takes the
expected obligation, reruns the checker and compares the full versioned
transcript. [#2038](https://github.com/flooooooooooow/flow/pull/2038), merged at
`15a64d30a524dcb772e5f3dc434175d948d9b990`, adds synthesis for one `u8` input
and a `u8` result. It uses counterexamples to screen a fixed grammar of 1,281
candidates and checks a match on all 256 inputs, including definedness.
[Baseline and reproduction](verified-synthesis-baseline.md#opt-in-scalar-checker)

The #2038 PR reports 46 passing checker, replay and synthesis cases on
Linux x86-64 at `039154921`. The synthesis fixture exercises refinement,
wrapping, division by zero, and distinct grammar and budget exhaustion.
[Synthesis fixture](../../tests/scripts/vs_scalar_synth.flow)

These advisory results depend on the shared parser and evaluator and their
build toolchain. Canonical dependency and checker identities for the scalar
replay, verified translation from Flow source, independent certificates beyond the
typed byte-division pilot, optimizer promotion and compositional proof
dependencies remain open under VS-01–03 and VS-07.

#### Finite contract adequacy and composition

`vs_scalar_contract`, merged at `02f253cc66112bec1225db2b90a7ce49ddc69aa6`,
enumerates unary byte inputs and outputs for supplied postfix contracts.
It checks non-vacuity, totality and uniqueness in adequacy mode, and checks
that every permitted output satisfies the next precondition in composition
mode. The fixture accepts the wrapping increment relation on all 256 inputs
and refutes a downstream precondition at `x0=7 x1=1`. It also covers vacuity,
undefined clauses, missing and nonunique outputs, and ill-typed input.
The PR reports 59 passing contract, checker, replay and synthesis cases at
`fa5dfcd15`. Checking implementation conformance and proof dependencies
remains open under VS-05–07.
[#2042](https://github.com/flooooooooooow/flow/pull/2042) ·
[Baseline and reproduction](verified-synthesis-baseline.md#finite-contracts) ·
[Contract fixture](../../tests/scripts/vs_scalar_contract.flow)

### VS-08 to VS-13: domain and deployment
- [ ] VS-08: IEEE floating-point semantics, rounding, exceptional values and certified numerical error for one DSP kernel; separate real arithmetic from machine arithmetic.
- [ ] VS-09: effects, memory model, allocation/lifetime/aliasing, bounds, initialization, FFI contracts and restricted relational information flow; explicit trust boundaries.
- [ ] VS-10: canonical artifact manifest and standalone verifier, reproducible proof replay, dependency invalidation and cache isolation; bind executable bytes only where machine theorem exists.
- [ ] VS-11: validate one GPU kernel (bounds, races, barriers, memory ordering, numeric semantics); qualify each target separately on actual hardware.
- [ ] VS-12: agent skill and repair loop with fixed specification, isolated proof generation, machine-readable goals and budget limits.
- [ ] VS-13: pilots in ecosystem repositories, measured proof coverage, cost and failure rates.

### VP-14 to VP-18: Rattle-level compilation research
- [ ] VP-14: formalize source-to-IR lowering or validate each translation; state all remaining frontend trust.
- [ ] VP-15: prove or translation-validate optimization passes; include effects, observable traps, numerical semantics and Jester transformations.
- [ ] VP-16: C and MLIR backend validation; explicitly account for external compiler/linker/runtime trust, do not equate IR proofs with executable proofs.
- [ ] VP-17: first restricted native x86-64 executable theorem against a pinned machine/OS model; evaluate reuse of Rattle x86 model with license and assumption audit.
- [ ] VP-18: expand to heap, concurrency, termination, ARM64 and GPU; prove runtime/library contracts and bootstrap assumptions. Separately qualify timing/resource guarantees.

#### Linked arm64 increment evidence

The `vs_executable` checker, merged at `6e25784fc377c7989cf898cc93d0aa8e39f955b8`,
provides bounded evidence for the native executable research. It accepts one
declaration of the form `export function increment(x: u8) -> u8 { return x + N }`,
where `N` is a decimal byte literal without leading zeros. It checks the source
and linked `_increment` in a thin macOS arm64 Mach-O executable against
`(x + 1) mod 256` for every input from 0 to 255. Its straight-line AArch64 model
admits `ADD` (immediate), `MOVZ` (shift 0 or 16) and `AND #0xff` on `w0` and
`w8`, ending with `RET x30` and a zero-extended byte in `w0`. The checker
interprets the linked bytes. Replay checks SHA-256 identities for the source
and whole executable and recomputes behavior.
[#2048](https://github.com/flooooooooooow/flow/pull/2048) ·
[Baseline and reproduction](verified-synthesis-baseline.md#checking-a-linked-arm64-function)

The PR reports passing native macOS arm64 tests at `77438923f` using Stage A
and Apple Clang (version unrecorded), plus native comparisons over all 256
inputs for both builds. The integration fixture records and replays the `+1`
build, refutes the `+2` build at `x=0` even with its actual digest, and rejects
substituted files, a truncated executable and malformed evidence. The
instruction fixture checks all 256 inputs for the add/mask sequence and
exercises unsupported encodings and ABI-invalid returns.
[Integration fixture](../../tests/scripts/vs_executable.flow) ·
[Instruction fixture](../../tests/lang/test_vs_executable_machine.flow)

The result assumes a correct checker and checker build, faithful instruction
semantics, a caller following the Apple arm64 ABI, and a loader that maps the
checked instructions at the linked address and leaves them unchanged. The
claim covers only the named call. Startup, symbol interposition, caller
behavior, other code and build provenance are outside its scope. Source-to-IR,
optimizer and C/MLIR backend correctness, VP-17's general executable theorem,
and broader arm64, runtime and target guarantees remain open under VP-14–18.

#### Linked Linux x86-64 increment evidence

The `vs_executable_x86` checker, merged at `9b83bb7698140ce64fa5ae8313000fb9c9bc3aac`,
checks the restricted source and linked `increment` against `(x + 1) mod 256`
for all 256 byte inputs. It reads an unstripped static little-endian ELF64
executable and requires the section and a unique read-execute `PT_LOAD` to
map the complete sized global symbol to the same file bytes. The accepted
four-byte leaf is `lea eax, [rdi+disp8]` followed by `ret`. Replay binds the
exact source and whole executable by SHA-256 under the recorded target, model,
symbol, contract and assumptions, then repeats the exhaustive check.
[#2063](https://github.com/flooooooooooow/flow/pull/2063) ·
[Baseline and reproduction](verified-synthesis-baseline.md#checking-a-linked-linux-x86-64-function)

The native fixture uses Stage A and the host C toolchain to build the
executable. Its freestanding driver independently calls the linked symbol on
all 256 inputs. The add-two artifact is refuted at
`x=0, expected=1, source=1, executable=2` even when the replay record carries
its digest. An add-two source with the original executable is refuted at
`x=0, expected=1, source=2, executable=1`. The portable instruction fixture
checks all 32 single-bit changes to the leaf. It rejects 24 changed encodings
and observes a different result at `x=0` for the eight displacement changes.
The fixtures also reject stale source or executable records, malformed ELF
tables, ambiguous load mappings and unsupported instruction spans.
[Native fixture](../../tests/scripts/vs_executable_x86.flow) ·
[ELF fixture](../../tests/lang/test_vs_executable_x86_elf.flow) ·
[Instruction fixture](../../tests/lang/test_vs_executable_x86_machine.flow)

For VP-16, #2068 added a second build route for the same fixed `increment`
contract at `abcf150cc84bd88441b5ecca7ed480fb559b52d0`. The current Flow compiler
emits typed MLIR, MLIR lowers to LLVM IR, Clang emits an x86-64 object, and the
GNU toolchain statically links it with the freestanding native driver.
The linked leaf is `8d 47 01 c3` (`lea eax, [rdi+1]` followed by `ret`). The
driver matches all 256 inputs, and `vs_executable_x86` records and replays the
exact source and MLIR-built ELF. Replay rejects the valid C-route record for
the distinct MLIR-built ELF. The compiler-built add-two control fails the
native check and, with its executable digest in the increment record, replay
refutes it at `x=0, expected=1, source=1, executable=2`. The compiler-built
multiply-three control reaches the decoder and is rejected for unsupported
leaf instructions.
[#2068](https://github.com/flooooooooooow/flow/pull/2068) ·
[MLIR command fixture](../../tests/mlir_commands/cases.txt)

Protected merge-group CI passed all 90 MLIR command cases. On Ubuntu LLVM,
MLIR and Clang 22.1.8, GCC 13.3.0 and GNU ld 2.42, two builds in separate
directories produced byte-identical MLIR, LLVM IR, object and ELF files.
The CI Flow compiler binary had SHA-256
`385ec44c77db7c14c1c6ec5daacd6d5672fe7be16819c933e1d7dbbaa1caec46`.
[Merge-group CI](https://github.com/flooooooooooow/flow/actions/runs/50778819075/job/156699789344)

| CI artifact | SHA-256 |
| --- | --- |
| Typed MLIR | `b08704b55d978f2c5e485d6009dd33525f326367a4f9f1e0629559b9110c8411` |
| LLVM IR | `7cda3dc6c47a5fefb345d8409241954efc40dd8371c07b8292663d7123a695c5` |
| x86-64 object | `18317573bf71bd9751d6cd809208a4a125af65d6ba3d36350fdec4a2f57b4d2a` |
| Static ELF | `7758eebceea042170a4f0373ca6da13c9eded31cad16b5e7c5d5d9bad65ead2c` |

The claim covers a direct call to the named symbol under the System V byte
calling convention with a valid return address. It trusts the source
recognizer, checker and its build toolchain, processor semantics, the Linux
loader under the 4 KiB page model, and stable instruction bytes during the
call. The MLIR route also trusts Flow source-to-MLIR lowering, MLIR-to-LLVM
lowering, LLVM/Clang code generation and GNU linking with the native driver.
Process entrypoint behavior, other functions, general ELF validation,
source-to-backend translation and runtime/FFI behavior remain outside this
claim. General backend validation under VP-16 and VP-17's executable theorem
remain open.

#### Same-subject typed MLIR and Linux x86-64 increment evidence

[#2070](https://github.com/flooooooooooow/flow/pull/2070), merged at
`1ba4bae30d6b961014e060fb4dc6f74f8d14ef94`, completes one bounded
return-value slice for the reviewed `increment(u8) -> u8` and the fixed
`u8-add-one-mod-256` contract. The existing checker independently reads
and evaluates the exact Flow source and linked ELF. A separate complete
reader accepts a restricted, straight-line typed MLIR graph with the
expected unsigned byte extension, constant, add, truncation and return.
The typed evaluator, ELF model, freestanding native driver and finite oracle
agree on all 256 inputs. The check passes the exact validated MLIR bytes
to `mlir-lower` via a sealed Linux memfd and records the compiler and
checker identities and source, typed MLIR, LLVM IR, object and ELF digests
in the same run.
[Native fixture](../../tests/scripts/vs_executable_x86.flow) ·
[Typed reader fixture](../../tests/lang/test_vs_executable_x86_typed_increment.flow)

The strict fixture rejects 40 malformed or unsupported typed structures and
checks 768 evaluator rows. Raw identity rejects same-length stale MLIR
before lowering. Sign extension and swapped addition operands preserve
all 256 native return values and fail the structural check. Add-two
typed/ELF variants and crossed pairs produce `(2, 2)`, `(2, 1)` and
`(1, 2)` at `x=0`, with expected result `1`. Multiply-three remains
unsupported, and the C-route replay record is rejected for the MLIR ELF.

The #2070 local run on tree `ca0c27bcc798fbeef10aec816848b77e0ea00226`
used GCC 14 and GNU ld 2.44 alongside LLVM/MLIR/Clang 22.1.8. Its
typed MLIR, LLVM IR and object digests match the Ubuntu CI table above.
The ELF digests are specific to their respective toolchains.
[#2070 CI](https://github.com/flooooooooooow/flow/actions/runs/50794927002/job/156754343007)

| Build environment | Static ELF SHA-256 |
| --- | --- |
| #2070 local, GCC 14 and GNU ld 2.44 | `b47325cce5878556870b0c7d2c5e6b7e54299e39a1273b273491e34c993ec69e` |
| #2068 and #2070 CI, Ubuntu GCC 13.3 and GNU ld 2.42 | `7758eebceea042170a4f0373ca6da13c9eded31cad16b5e7c5d5d9bad65ead2c` |

This evidence uses the same callable-symbol assumptions as #2068. It also
trusts the typed reader and evaluator, Flow host, sealed-input handoff and
private build directory. Typed identities are checked in the integration
run. The persisted executable replay format still covers source and ELF
identity. A canonical persisted typed certificate, a source-to-IR theorem,
and general translation validation remain open.

Rattle's AnTT-checked backend carries MIR proofs to x86-64 Linux executable
behavior for programs without foreign code. Its expression-compiler theorem
connects generated executable output to an interpreter in a model covering
ELF loading and system calls. Rattle trusts its source-to-MIR front end, proof
and bootstrap toolchain, and the correspondence between its machine and OS
models and real systems. Flow's increment slice checks one fixed return
contract at source, typed MLIR and the exact linked symbol by exhaustive
finite evaluation. General compilation, ELF loading, syscalls and
whole-program behavior remain open for Flow.
[Rattle expression compiler](https://github.com/anthropics/rattle/tree/main/rattle/examples/exprc) ·
[Rattle threat model](https://github.com/anthropics/rattle/blob/main/rattle/docs/THREAT_MODEL.md)

#### Linked Linux x86-64 guarded call evidence

[#2069](https://github.com/flooooooooooow/flow/pull/2069), merged at
`8ba2edc8d7beb96627e5e9c7c7684248b1beb06b`, reuses #2050's reviewed
`guarded` and `increment` source and four-clause contract. It builds the
same fixture through Stage A, C and GCC, and through current Flow, typed
MLIR, LLVM IR and Clang. Both routes produce static Linux x86-64 ELF
executables. The checker snapshots each complete ELF, locates the two global
function symbols and their executable mappings, checks all 17 bytes of
`guarded` and the complete increment leaf, and resolves the relative
tail jump to the entry of `increment`.

Each route checks all 256 caller inputs, the callee precondition and result
on the 255 nonzero tail-call paths, and the zero fallback at `x=0`.
Native calls check all caller results and the 255 admitted callee inputs.
Default LLVM inlining preserves all 256 caller values and fails the
required call-edge check. A distinct destination with a byte-identical
callee body also preserves values and fails exact destination checking.
Add-two, a wrong fallback, a tightened callee precondition and changes
to the conditional or tail-jump displacement supply distinct controls.
[MLIR command fixture](../../tests/mlir_commands/x86_guarded_call.flow) ·
[Flow source](../../tests/mlir_commands/fixtures/guarded_call.flow)

The fixture records source, contract, driver, compiler, toolchain and
artifact identities. A separate local Ubuntu Noble package-toolchain run
with GCC 13.3 and LLVM/MLIR/Clang 22.1.8 reports byte-identical rebuilds
for each route. Its C ELF digest is
`3d7a19ed6516f425c1e0ff01df485f8c9065ee4824c997d1402a380487011493`.
Its MLIR ELF digest is
`1bbbdc265db7605c023504d6fa4c27ae5721338db3162d3a5c740c5836349a1e`.
The exact GitHub PR, merge-group and post-merge runs separately record
C ELF `892d297eec20c2c155cf3c32d0dbd684355eef9bdc53cca8a414aa2d9db9e828`
and MLIR ELF `5ae37286647db43146792ea6daf902cb879d46b2f047d4928edbe004e2da0105`.
[#2069 queue CI](https://github.com/flooooooooooow/flow/actions/runs/50790132125/job/156738156209)
The claim assumes the System V AMD64 low-byte ABI, a valid return address
across the tail call, faithful instruction semantics, validated static
4 KiB ELF mappings and stable code. The checker, native driver, host and
toolchains remain trusted. The check covers the one callable edge and the
reviewed contract under VP-16.

## Acceptance matrix

| Case | Required outcome |
| --- | --- |
| True scalar identity | independently checked proof for declared model |
| False identity | rejected with replayable counterexample |
| Overflow / divide-by-zero mutant | reject or prove explicit definedness precondition |
| Contradictory assumptions | flag vacuity; cannot count as unconditional correctness |
| Weakened spec | digest mismatch or mutation control catches loss |
| Missing solver / timeout / malformed certificate | unknown/error, never verified |
| Forged status / stale dependency / wrong target | reject evidence promotion |
| Proof hole / unapproved axiom | reject verified build |
| Valid guarded optimization | guard dominance and correct fallback checked |
| Changed output bytes | manifest mismatch |
| FFI / unsupported feature | explicit assumption or refusal |
| Ordinary build | existing behavior and parity preserved |

## Delivery and evidence

One semantic purpose per PR; follow AGENTS.md and standing decisions. Write new tools and tests in Flow. External proof artifacts may use the chosen proof assistant after design review. Do not modify generated bootstrap snapshots. Claim existing backlog entries before implementation and avoid overlapping live PRs. This document is a proposal, not approval of new semantics or a security policy change.

### Proof coverage by semantic fragment and target

Use the [feature census](../project/idiom-modernization/FEATURE-SURFACES.md)
and the revision-stamped report from [`feature_evidence`](../../scripts/tools/feature_evidence/main.flow)
to locate implementation and test anchors. Use the [stability manifest](../../stability/surfaces.json)
for compatibility and the [platform tiers](../../PLATFORMS.md) for qualification.
Attach proof status to those references as an evidence overlay. The census
currently has no dedicated FFI row. Record that discovery gap and cite the
[export ABI](../language/export-abi.md) and [runtime ABI](../../runtime/ABI.md)
directly for FFI obligations until the census covers them.

| Scope | What each coverage entry should identify |
| --- | --- |
| Core language | The source construct, accepted fragment, type rules, and observable outcomes, including traps and rejection cases. |
| DSL expansions | The expander, generated form, domain assumptions, and any separate numerical or runtime oracle. |
| Runtime and FFI | The runtime or foreign contract, layout and ownership assumptions, and which boundary behavior was exercised. |
| Compilation targets | The lowering stage, backend, host or device, toolchain, and observation checked. Record each target separately. |

For each entry, record the exact revision, checker and toolchain versions,
semantic model and assumptions, positive and negative controls, and outstanding
gaps. Track parsing, typing, lowering, compilation, and execution separately.
Label the evidence as documented, assumed, tested, bounded, guarded, or
independently proved as applicable. State the domain for bounded checks and the
predicate and fallback for guarded checks. Record refutations, known
unsupported cases, and unknown or untested cases explicitly. A resolved census
anchor establishes where to look. Executable tests and checked proofs establish
results within their recorded scope.

| Scope and fragment | Evidence and limits |
| --- | --- |
| Core language: one Boolean source theorem (VS-02) | **Bounded.** `vs_bool_theorem` was introduced in #2044, which reports 15 passing CLI cases at `9118c1944`, including distributivity. At `75bad753157d6e5a7d14de15778d842d7caa981f`, the tool extracts one assumption-free `therefore` before proof erasure into a private `BoolObligation`. It stores parameter and instruction counts and up to 256 typed Boolean instructions (`False`, `True`, `Param`, `Not`, `And`, `Or`, `Eq`, `Ne`). Operands refer to earlier instruction indices or, for `Param`, a declaration-order slot. The last instruction is the conclusion. The evaluator consumes only the extracted obligation after the parser arena is released. The language fixture checks canonical instructions across shifted AST IDs and source spans and compares truth tables with the finite scalar oracle. All 25 CLI controls passed, including exhaustive checks of 1 assignment for zero parameters and 4,096 for twelve, and first counterexamples at `a=true b=false` for equality and the false De Morgan mutant. The 255-token inequality chain remains accepted with one `Ne` instruction per `!=`. The PR reports that expanding it into `Eq` followed by `Not` rejected that input. Named assumptions, imports, proof methods, calls and malformed or over-budget inputs fail closed. At `7da867a0b4c2aa551af020d10dc403bb6e7e2100`, #2066 adds a separate private consumer after parser release. It validates counts, opcodes, arity, sentinels, parameter slots and exact ordered postorder, rejecting missing, reordered, forward, self, shared, dead and trailing instructions before evaluation. Its independently implemented 64-bit-block semantics passed 1,728 generated truth tables and 27 CLI controls, including first refutations at rows 64 and 4,095; all 101 script files passed in protected merge-group CI. Canonical structure still cannot establish which source produced a well-formed obligation. At `f17998b33ebf02f261e3fd409ebc5af207860c2b`, #2067 adds a separate byte scanner, precedence parser and postorder emitter that imports only the shared plain model. After parser release and before canonical checking or evaluation, it requires agreement with the compiler AST extractor on parameter and instruction counts, every active opcode and both operands, and each witness-name byte span in declaration order. The PR reports identical exit status, stdout and stderr against prior main for 4,840 distinct sources plus three path and argument cases. All 30 CLI controls passed. Compatibility covers the 1–4,096 non-NUL byte and 255-token bounds, comments and raw non-NUL claim-coordinate payloads, ordinary labels, path claims and triple-coordinate labels, contextual identifiers including `and` and `or` parameters, existing precedence and grouping, symbolic and word operators, and inert trailing empty modules. The source fixture rejects changed opcodes, parameter slots, operands and counts, an extra active instruction, and commutative reordering with an equivalent truth table. It also rejects swapped witness spans and substitution of an unused parameter's span even when canonical checking and the truth table agree. The PR reports that bypassing the comparison allowed incorrect witness names to be printed. Protected merge-group CI passed the language tests, all four script shards, strict Tier 2 and documentation checks. The agreement covers the two readings of the source in one run. The theorem label is outside the behavioral obligation. The compiler lexer, parser and extractor, the separate byte reader, shared representation, comparison, independent canonical checker and evaluator, Stage A build toolchain and host remain trusted. Persisted Boolean certificates, digests and replay, general VS-01 exact-subject binding and evidence promotion, assumptions, compiler lowering and executable correspondence remain open. [#2044](https://github.com/flooooooooooow/flow/pull/2044) · [#2065](https://github.com/flooooooooooow/flow/pull/2065) · [#2066](https://github.com/flooooooooooow/flow/pull/2066) · [#2067](https://github.com/flooooooooooow/flow/pull/2067) · [Queue CI](https://github.com/flooooooooooow/flow/actions/runs/50761356027) · [Fragment and reproduction](../third-party/flow-verify.md#boolean-theorems-from-source) · [CLI fixture](../../tests/scripts/vs_bool_theorem.flow) · [Language fixture](../../tests/lang/test_vs_bool_obligation.flow) · [Source reader fixture](../../tests/lang/test_vs_bool_source.flow) |
| Core language models: finite postfix scalar expressions and contracts | **Bounded.** Value and definedness checking covers up to 65,536 `bool`/`u8` assignments. Replay recomputes the checker result. Synthesis checks one `u8` input over all 256 values, and contract checks enumerate the unary byte input/output relation. Wrapping, division by zero and downstream counterexamples exercise the model. General source translation, compiler lowering and execution remain open. [Scalar checking and synthesis](#bounded-scalar-checking-replay-and-synthesis) · [Finite contracts](#finite-contract-adequacy-and-composition) |
| Core language models: finite scalar solver cross-check (VS-02) | **Bounded.** `vs_scalar_smt`, merged at `ffcdf682a0f340ebb2842809a7c5341338dbc609`, compares the exhaustive checker with optional 64-bit Z3 5.4.1 on QF_BV obligations that include definedness. It checks SAT witnesses with all inputs and both results fixed, and fails closed on missing solvers, unsupported inputs, malformed results, unknown or disagreement. The PR reports 17 focused tests at `e3acda285`, including nine SAT/UNSAT comparisons with the official Linux release. The version banner identifies a supported build string. Solver binary provenance remains an assumption. [#2043](https://github.com/flooooooooooow/flow/pull/2043) · [Fixture](../../tests/scripts/vs_scalar_smt.flow) |
| Source and linked control flow: one caller and one callee | **Bounded.** The source checker and arm64 interpreter check the supplied entry and return contracts, including the callee precondition on the branch that takes the call. Both examine all 256 byte inputs. Arm64 replay binds the source, executable and contracts. The Linux x86-64 fixture reuses the same reviewed source and contract for both C and MLIR routes and separately checks the exact linked edge on all 255 nonzero inputs, with the zero fallback. [#2050](https://github.com/flooooooooooow/flow/pull/2050) · [Linux x86-64 guarded call](#linked-linux-x86-64-guarded-call-evidence) |
| Core language models: independent unary byte certificates | **Bounded, independently replayed.** `vs_byte_certificate`, merged at `600c6a435`, reparses both supplied postfix claims, recomputes value and definedness for all 256 inputs, and checks the canonical table through end of record. The producer is outside the trusted base. The verifier, its finite semantics and its execution toolchain remain trusted. Eight merge-group fixture groups passed, including false equivalence, rebinding claims or definedness, reordered or duplicate rows, truncation and trailing bytes. [#2057](https://github.com/flooooooooooow/flow/pull/2057) · [Fixture](../../tests/scripts/vs_byte_certificate.flow) · [Queue CI](https://github.com/flooooooooooow/flow/actions/runs/50702299451/job/156453960000) |
| Source control flow: acyclic unary byte functions | **Bounded.** `vs_cfg`, merged at `88a3d55b6`, validates types and definitions at joins before evaluating supplied contracts over every admitted byte input. The parser, lowering and evaluator remain trusted. Its 11 fixture groups cover two nested branch shapes, vacuity, unsupported loops and scope/type errors. The wrong contract is refuted at `x=255, output=42`. A separate native fixture compares all 256 inputs. The contract verdict covers the source model. [#2054](https://github.com/flooooooooooow/flow/pull/2054) · [Fixture](../../tests/scripts/vs_cfg.flow) |
| Source and linked control flow: counted byte-array sum | **Bounded.** `vs_loop`, merged at `a3682c1ad`, checks the same prefix-sum recurrence in typed source declarations and a linked scalar arm64 loop. Extents 1 through 16 bound the maximum `i32` sum to 4,080. Replay recomputes the verdict on the identified source and executable bytes. The PR's macOS arm64 fixture at `b51a68e0a` refutes `i <= 4` at index 4 and rejects an add-to-subtract instruction change even when the executable digest is refreshed. The instruction fixture rejects 276 single-bit changes outside the trip-count immediate. Vectorized loops and other lowerings remain open. [#2053](https://github.com/flooooooooooow/flow/pull/2053) · [Native fixture](../../tests/scripts/vs_loop.flow) · [Instruction fixture](../../tests/lang/test_vs_loop_linked.flow) |
| DSL expansions: flow blocks, dynamics, fields and shader | **Discovery only.** The census and parity suites locate expander code and regression fixtures. Proof coverage for expansion semantics, domain assumptions and numerical behavior remains open. [Feature census](../project/idiom-modernization/FEATURE-SURFACES.md) · [Flow-block parity](../../compiler/scripts/parity_flow_blocks.flow) |
| Runtime and FFI: restricted macOS arm64 call boundaries | **Assumed.** The increment, caller/callee and counted sum checks assume the Apple arm64 ABI, a faithful processor model and a loader that preserves the encoded instructions. The sum also assumes a valid pointer to initialized, readable memory of the declared extent, stable throughout the call. Native fixtures exercise those boundaries. General runtime and foreign contracts, allocation, layout, lifetime and ownership obligations remain open. [Export ABI](../language/export-abi.md) · [Runtime ABI](../../runtime/ABI.md) · [Increment evidence](#linked-arm64-increment-evidence) · [#2050](https://github.com/flooooooooooow/flow/pull/2050) · [#2053](https://github.com/flooooooooooow/flow/pull/2053) |
| Runtime and FFI: restricted Linux x86-64 call boundaries | **Assumed.** The increment and guarded-call checks assume the System V AMD64 low-byte ABI, a valid return address preserved across the tail jump where present, faithful instruction semantics and a Linux loader that maps the checked static ELF bytes under the 4 KiB page model and leaves them stable. The native drivers exercise these boundaries. Process startup and broader runtime and foreign contracts remain open. [Increment evidence](#linked-linux-x86-64-increment-evidence) · [Guarded call evidence](#linked-linux-x86-64-guarded-call-evidence) |
| Runtime and FFI: ABI v1 borrow with a reused owned output (VS-09) | **Tested.** On Linux x86-64 with Debian Clang 22.1.8, #2071 exercised a live aligned `i32[4]` and a populated `FlowFfiBuffer` from a successful owned handoff. Changing only the supplied stride from 4 to 8 yields `FLOW_FFI_ERR_STRIDE`, clears all seven output fields to their canonical empty values and preserves all four payload cells. A valid borrow then returns the exact input pointer and shows aliasing through writes in both directions. A test-private omitted-clear control failed at exit 63 despite returning the right error, and a distinct pointer to equal data failed at exit 66. The fixture keeps opaque metadata addresses live during the call and exercises no callbacks. Alignment rejection, mixed-invalid precedence, callback execution, general allocation lifetime or no-copy guarantees, other ABI types or targets, and compiler lowering remain open. [#2071](https://github.com/flooooooooooow/flow/pull/2071) · [Runtime ABI](../../runtime/ABI.md) · [Language fixture](../../tests/lang/test_ffi_buffer.flow) · [Native helper](../../tests/lang/ffi_buffer_abi_helper.h) |
| Compilation stage: reachable unsigned divisions in compiler-produced typed MLIR | **Advisory, bounded.** `vs_division` checks all 65,536 pairs of two unrestricted bytes. The checker validates supported forward SSA operations, types, branch destinations and dominance, and requires every division to be reachable and every reached divisor to be nonzero. Replay binds source bytes, emitted MLIR, assumptions, and compiler and checker executable identities. The source filter, Stage A emission, checker model, launcher and host remain trusted. A wrong-argument guard refutes at `x=1, d=0` and a reversed division at `x=0, d=1`. The queue tree at `fd4c60656` passed 14 CLI cases and two strict language fixtures, covering a two-predecessor join, two distinct division sites, and rejection when one site is unreachable. [#2058](https://github.com/flooooooooooow/flow/pull/2058) · [#2060](https://github.com/flooooooooooow/flow/pull/2060) · [CLI fixture](../../tests/scripts/vs_division.flow) · [SSA fixture](../../tests/lang/test_vs_division_ssa.flow) · [Queue CI](https://github.com/flooooooooooow/flow/actions/runs/50709011871) |
| Compilation stage: independent certificates for typed byte division | **Advisory, bounded, independently replayed.** `vs_division_certificate`, merged at `b57d8107ae`, independently parses freshly emitted typed MLIR, enumerates all 65,536 byte pairs, and recomputes the complete ordered division site list and visit counts. The guarded fixture visits its division site on 65,280 inputs and takes the fallback on 256. The two-site fixture records 255 and 65,025 visits, respectively. The verifier refutes a wrong-argument guard at `x=1, d=0`. It rejects omitted sites even when the record's count is corrected and all digests still match. Duplicate, reordered, extra, stale, malformed, truncated and trailing records are rejected, as are unsupported operations and unreachable division sites. Replay binds the source, emitted typed MLIR, assumptions, compiler and verifier binaries. The source filter, Stage A emission, verifier and its build toolchain, host and launcher remain trusted. The producer's parser, evaluator and site list are outside the trusted base. All four certificate CLI groups and three division language fixtures passed in merge-group CI. [#2062](https://github.com/flooooooooooow/flow/pull/2062) · [CLI fixture](../../tests/scripts/vs_division_certificate.flow) · [Language fixture](../../tests/lang/test_vs_division_certificate.flow) · [Queue CI](https://github.com/flooooooooooow/flow/actions/runs/50720433837) |
| Compilation stage: independently checked typed MLIR for one linked increment (VS-02) | **Advisory, bounded.** The exact source, independently parsed and evaluated typed MLIR, linked ELF model and native driver agree on all 256 byte inputs with the fixed increment oracle. A sealed Linux memfd supplies the checked bytes to lowering, and the integration run records the LLVM IR, object and ELF identities. Structural controls reject value-preserving alternatives. The persisted replay format covers source and executable identities. Canonical persisted typed evidence and a general source-to-IR theorem remain open. [#2070](https://github.com/flooooooooooow/flow/pull/2070) · [Same-subject increment evidence](#same-subject-typed-mlir-and-linux-x86-64-increment-evidence) |
| Compilation stage: closed FIR integer-addition folds (VS-04) | **Bounded.** `vs_fir_fold`, merged at `df9fac1915e50d173d03f4c6a7b87e318a30618f`, builds two FIR graphs from the same source and runs `const_fold` on one. It compares the replacement constant at the same operation and result for additions with two direct decimal byte constants whose sum is below 256. The controls accept `7 + 8`, report `255 + 1` as unsupported, and reject mutated operands and replacements. A file with zero qualifying additions is unsupported. The PR reports passing command and graph controls at `c96e12498`, with the graph fixture compiled using GCC 14.2. [#2045](https://github.com/flooooooooooow/flow/pull/2045) · [Command fixture](../../tests/scripts/vs_fir_fold.flow) · [Graph fixture](../../tests/lang/test_vs_fir_fold.flow) |
| Compilation target: macOS arm64, restricted linked Mach-O symbols | **Bounded and tested.** Stage A and Apple Clang build the native fixtures. The increment checker interprets `_increment` over all 256 inputs and refutes the `+2` build. Separate linked checks cover the one-caller/one-callee pair and the fixed-extent byte sum. Process behavior and general compiler-stage correctness remain open. [Increment artifact and controls](#linked-arm64-increment-evidence) · [#2050](https://github.com/flooooooooooow/flow/pull/2050) · [#2053](https://github.com/flooooooooooow/flow/pull/2053) |
| Compilation target: Linux x86-64, one linked ELF symbol | **Bounded and tested.** The checker and the native driver agree on all 256 byte inputs at `increment` for the C and MLIR routes. Replay checks exact source and executable identities and rejects a C-route record for the MLIR ELF. An add-two artifact remains refuted after its digest is updated in the record. The compiler-built multiply-three leaf is unsupported. The MLIR command gate records toolchain identities, artifact hashes and byte-identical same-toolchain rebuilds. General ELF validation and translation correctness remain open. [Increment artifacts and controls](#linked-linux-x86-64-increment-evidence) · [#2063](https://github.com/flooooooooooow/flow/pull/2063) · [#2068](https://github.com/flooooooooooow/flow/pull/2068) |
| Compilation target: Linux x86-64, one linked guarded call edge | **Bounded and tested.** Both the C and MLIR builds pass all 256 caller inputs, 255 callee inputs and exact tail-call paths, and the zero fallback. Value-preserving inlining and a byte-identical decoy fail the edge check. The exact static ELF artifacts and separate build routes are recorded under the restricted callable-symbol assumptions. General backend, process and runtime guarantees remain open. [#2069](https://github.com/flooooooooooow/flow/pull/2069) · [Guarded call artifacts and controls](#linked-linux-x86-64-guarded-call-evidence) |

One bounded same-subject return-value slice is complete for the reviewed
Linux x86-64 increment. Independent unary expression certificates and the
typed division no-fault certificates cover separate subjects. The
[arm64 quotient check](https://github.com/flooooooooooow/flow/pull/2064)
passed native qualification at `ab91aa2d6` on macOS 26.2 with Apple Clang
17.0.0. The native driver checked all 65,536 byte pairs. The typed return
table also satisfied the quotient inequalities and zero fallback for every
pair. The owner approved the advisory contract and its Apple arm64 call
assumptions on 2026-12-21. Protected integration is tracked in the PR.
General VS-01 and VS-02, canonical persisted typed certificates, a
source-to-IR theorem, standard SMT certificate checking, general backend
validation, whole-program equivalence, and general runtime and FFI
verification remain open.

Continue VS-01 and VS-02 in separate narrow slices. Review the evidence binding and promotion boundary, and validate the connection between the finite scalar verifier and Flow obligations with positive and negative controls. Keep the trusted fragment limited until these gates pass.

Existing reproduction commands from VS-00:

```bash
./flow test-lang tests/lang/test_semantic_stack.flow tests/lang/test_dynamic_invariants.flow tests/lang/test_compiler_research_contracts.flow
./flow test-lang tests/lang/test_verified_synthesis_baseline.flow
./flow tool compiler/scripts/parity_proofs.flow
```

Compiler changes additionally require the repository's self-host/fixed-point and affected backend parity gates. Record exact base/head SHA, host/toolchain, commands, results, negative controls and untested targets. CI records regression results.

## Owner decisions

Recommend an opt-in verified mode, existing proof syntax, optional pinned solver, Lean certificate checking first, no automatic trust of external proof caches, and a scalar integer first milestone. Confirm semantic choices, resource budgets, proof format and public interface before implementation. No production security claim or new dependency is authorized by this proposal alone.

The owner approved the advisory typed `u8` division pilot on 2026-12-20.
It reads compiler-produced typed control flow. Unsigned division truncates
toward zero and every reachable division must have a nonzero divisor.
Evidence binds the source, typed fragment, assumptions and checker revision.
The pilot is tracked in [#2056](https://github.com/flooooooooooow/flow/issues/2056).
Production promotion requires a separate decision.
