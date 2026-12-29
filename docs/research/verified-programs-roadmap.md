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

#### Private persisted FIR dependency closure replay

[#2085](https://github.com/flooooooooooow/flow/pull/2085), merged at
`ecfa84f1e780c49f37fd0fb2242df99bd2c71762`, replays the fixed direct
two-file and transitive three-file closures for #2075's imported FIR
fold. Two producer runs per fixture agree on the 954- and 1,136-byte
records, respectively. A fresh checker binds ordered paths, exact source
bytes and import edges, profile, settings, target, empty assumptions and
its running image. The independent scanner and integer oracle compare
the loader's inventory and resolved call chain, one reachable
`254 + 1 → 255` fold and the entry return of 255 through exact EOF.
Of 48 model-only controls in 11 groups, two accept and 46 refuse,
including stale records, wrong paths or edges, and budget violations.
The checker build, scanner and oracle, digest implementation,
loader and FIR implementation under test, Linux procfs, host, loader
and quiescent fixture directory remain trusted. General dependency binding
and optimizer promotion remain open.

### VS-02: first actual verifier
- [x] Check the same reviewed increment return-value contract against the exact Flow source, independently evaluated typed MLIR, and linked Linux x86-64 executable for all 256 byte inputs. See the [bounded increment slice](#same-subject-typed-mlir-and-linux-x86-64-increment-evidence).
- [x] Check additional fixed subjects at their stated boundaries. See the [arm64 quotient](#linked-arm64-quotient-evidence), [x86-64 guarded call](#linked-linux-x86-64-guarded-call-evidence), [x86-64 four-byte sum](#same-subject-typed-mlir-and-linux-x86-64-counted-sum-evidence) and [linked Wasm increment](#linked-wasm-increment-evidence).
- [x] Independently replay private persisted evidence for the fixed [typed byte increment](#private-persisted-typed-increment-replay) and [typed Boolean conditional](#private-persisted-typed-boolean-replay).
- [ ] Define restricted typed scalar IR and independent reference semantics; initially exclude pointers, floats, effects, recursion, concurrency and FFI.
- [ ] Generate verification conditions from existing theorem/assume/therefore AST before proof erasure; distinguish local assumptions from globally authorized axioms.
- [ ] Encode fixed-width integer/boolean obligations in SMT-LIB, including definedness and traps. Check reference model against exhaustive small domains.
- [ ] Invoke a pinned optional solver using std.process with bounded resources and no shell. Missing solver, timeout, unsupported input and malformed output fail closed.
- [ ] Replay SAT witnesses in independent evaluator; distinguish solver-trusted UNSAT from independently checked proof certificates.
- [ ] Evaluate Lean 4 as certificate kernel and Rattle/AnTT as research reference; choose a pinned certificate format with independent checking. No unchecked sorry/admit, arbitrary axioms or proof holes.

#### Private persisted typed Boolean replay

[#2084](https://github.com/flooooooooooow/flow/pull/2084), merged at
`1b9dc968ee1fc3ea767487f385f1547944c569d1`, adds advisory replay for
#2074's reviewed, import-free and assumption-free `conditional_identity`
theorem. Two runs of the separate producer write byte-identical 649-byte,
29-line records. After the producers exit, a fresh checker binds the exact
independently supplied source, policy and running checker image. Its source
reader reconstructs the obligation and compares it with the compiler AST
extraction, including the complete typed instruction order and witness-name
mapping. Replay recomputes all four ordered assignments and the one active
truth word, then consumes the record through EOF.

The PR reports 41 passing checks at tree
`5e3959049ffa368ee531e1a14b5fc3c1b371885f`, including the one- and
4,096-assignment boundaries. Controls cover cross-swapped sources and
records, changed labels and witness spans, truth-equivalent operand
reordering, refutable rebound claims, bad conditional arms, assignment and
truth-word changes, stale identities, NUL or trailing bytes, source/record
and evaluation budgets, and a wrong running checker despite a spoofed
`argv[0]`. The producer contains no theorem reader, typed extractor,
validator or evaluator. The checker build, compiler parser and extractor,
independent source reader and bitset evaluator, identity checks, Linux
procfs and trusted host, loader and private paths remain trusted.
General theorem certification, imports, named assumptions, a public
certificate format and proof kernel, and production enforcement remain open.
[Replay fixture](../../tests/scripts/vs_bool_certificate.flow)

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
build toolchain. Independent certificates cover bounded unary byte and typed
division subjects, with private persisted replay for the reviewed increment
and Boolean conditional. Canonical dependency and checker identities for
scalar replay, general source-to-typed translation validation, general
independent certificates, optimizer promotion and compositional proof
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
`fa5dfcd15`.
[#2042](https://github.com/flooooooooooow/flow/pull/2042) ·
[Baseline and reproduction](verified-synthesis-baseline.md#finite-contracts) ·
[Contract fixture](../../tests/scripts/vs_scalar_contract.flow)

[#2076](https://github.com/flooooooooooow/flow/pull/2076), merged at
`7da9c85e33df3a7d1c1e317243fab12dff7a38ae`, adds finite relation
refinement under one shared precondition. It must be defined for all 256
inputs and admit at least one. Both relations must be defined for every
admitted input and every byte output. Each admitted input must have a
candidate output, and every candidate pair must satisfy the supplied
reference. The late-output mutant fails at `x0=255, x1=255`. The PR
reports 19 passing contract cases, including six
refinement controls. The caller selects the reference. General contract
adequacy, implementation conformance and proof dependencies remain open
under VS-05–07.

#### Private persisted guarded-call composition replay

[#2086](https://github.com/flooooooooooow/flow/pull/2086), merged at
`e68dbc789ebef85f0f8cf0ae37a8c85b313efda0`, replays the reviewed
`guarded → increment` source and typed graph from #2081 and #2077.
Two producer runs agree on a 33,823-byte record binding the source, typed
subject, four-clause contract, settings, assumptions, compiler and checker.
A fresh checker validates the callee before using its claim at the caller,
and compares the typed bytes with fresh strict emission from sealed snapshots.
It checks 256 precondition rows per function, 65,280 callee and 65,536 caller
candidate pairs (255 and 256 permitted), 255 call entailments, one fallback
and 512 implementation returns. A widened callee postcondition refutes
entailment at `(1, 0)` even after rebinding the record. Replay assumes the
private producer and checker, compiler snapshot, digest implementation, host,
loader and quiescent test inputs. General composition and proof dependencies
remain open.

### VS-08 to VS-13: domain and deployment
- [ ] VS-08: IEEE floating-point semantics, rounding, exceptional values and certified numerical error for one DSP kernel; separate real arithmetic from machine arithmetic.
- [ ] VS-09: effects, memory model, allocation/lifetime/aliasing, bounds, initialization, FFI contracts and restricted relational information flow; explicit trust boundaries.
- [ ] VS-10: canonical artifact manifest and standalone verifier, reproducible proof replay, dependency invalidation and cache isolation; bind executable bytes only where machine theorem exists.
- [ ] VS-11: validate one GPU kernel (bounds, races, barriers, memory ordering, numeric semantics); qualify each target separately on actual hardware.
- [ ] VS-12: agent skill and repair loop with fixed specification, isolated proof generation, machine-readable goals and budget limits.
- [ ] VS-13: pilots in ecosystem repositories, measured proof coverage, cost and failure rates.

#### Native ABI v1 replay

The native fixtures use independent models to replay recorded observations.
They trust the generated ABI projections, observers, models, compiler,
linker, runtime, native representations and private inputs. Artifact hashes
bind local consistency. General lifetime, aliasing, runtime and FFI
guarantees remain open.

| Merged fixture | Measured evidence and limit |
| --- | --- |
| [#2090](https://github.com/flooooooooooow/flow/pull/2090), `7a21692723c93021c5c33e1ec33467fe26b80a73` | Seven shared OWN seed/refusal/retry traces across C and checked Flow yield 42 observations, 28 successes and 14 refusals. Replay checks the seven descriptor fields and 20 payload words per observation. A context-token substitution changes 14 successful Flow context fields. Callbacks stay inert and returned pointers are observed without dereferencing them through the descriptor. |
| [#2091](https://github.com/flooooooooooow/flow/pull/2091), `fb385790ab8cfce0cc63389b9374a94dad1e44c8` | Six synchronous C/Rust `pick` traces yield 18 snapshots and six Flow calls: four nonnull identities, two null identities, zero callback entries inside `pick` and four calls after return. Equal-result callbacks distinguish target identity, and an early invocation fails on the first nonnull return. Asynchronous callbacks and function-pointer lifetime remain open. |
| [#2092](https://github.com/flooooooooooow/flow/pull/2092), `af31cabc6fc6f232bb0e1af0a6b07200b985d2f0` | Eight C/Rust span traces yield 32 snapshots, 256 backing-word observations, 16 sums, eight fills and 14 changed words. Omitting an interior store fails at length two, and the inclusive-bound C control changes a sentinel at length zero. Replay covers valid pointer/i32-length frames at snapshot boundaries. [Hosted Rust execution](https://github.com/flooooooooooow/flow/pull/2092#issuecomment-7932940651) |
| [#2093](https://github.com/flooooooooooow/flow/pull/2093), `455e2a965daa4f67d09355b43a55a6cf4715beac` | Eight C/Rust `Packet` calls yield 24 rows, 120 named scalar observations and two layout rows. Replay checks signed-zero bits, the selected f64 doubling, unchanged tag and f32 coordinates, and named Linux x86-64 layout. The returned-coordinate substitution fails at the first result. Padding and invalid enum representations are outside scope. [Hosted Rust execution](https://github.com/flooooooooooow/flow/pull/2093#issuecomment-7933280250) |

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

#### Linked arm64 quotient evidence

[#2064](https://github.com/flooooooooooow/flow/pull/2064), merged at
`5b7eca1f89ca83d82ab6f13494d3c4eb85ed0d77`, checks the reviewed
`quotient(x: u8, d: u8)` contract on all 65,536 pairs. The result is zero
for `d=0` and the unsigned truncating quotient otherwise. One advisory run
binds the exact source, typed MLIR, reviewed contract, regenerated site
evidence and return table, compiler and checker identities, call
assumptions and complete Mach-O. The typed evaluator agrees with a
repeated-subtraction oracle and the complete linked `_quotient` leaf
agrees with the same oracle. The division site is visited 65,280 times
and the fallback is taken 256 times. Reversed operands fail at
`x=1, d=2`, and the wrong fallback fails at `x=0, d=0` after
refreshing the executable digest.

The owner approved the advisory contract and Apple arm64 call assumptions
on 2026-12-21. Native qualification at `ab91aa2d6` on macOS 26.2 and Apple
Clang 17.0.0 passed three script groups without skips, including all
65,536 calls and replay, and both strict language fixtures. The typed return
table separately passed the quotient inequalities and zero fallback.
The source restriction, Stage A emission, checker, toolchain, contract
adequacy, ABI, loader, stable code and faithful instruction semantics
remain trusted. The result covers the named call under those assumptions.
[Native fixture](https://github.com/flooooooooooow/flow/blob/5b7eca1f89ca83d82ab6f13494d3c4eb85ed0d77/tests/scripts/vs_quotient_executable.flow)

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
run. The executable replay record binds source and ELF identity. The separate
[#2083 replay](#private-persisted-typed-increment-replay) covers the typed
graph and return table for this subject. A canonical public typed certificate,
a general source-to-IR theorem and general translation validation remain open.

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

#### Private persisted typed increment replay

[#2083](https://github.com/flooooooooooow/flow/pull/2083), merged at
`2866276797573d7870d2c4d0c6e7f25ad08039fa`, adds advisory replay for
the reviewed `increment(u8) -> u8` and `u8-add-one-mod-256` contract.
Separate producer and replay executables use a private profile. Two
producer runs write byte-identical 4,428-byte, 277-line records. After both
producers exit, the replay checker independently parses the complete
five-instruction typed graph, derives and checks all 256 ordered modulo
returns, and consumes the record through EOF. It then re-emits typed MLIR
from sealed source and compiler snapshots under cleared environment and
strict settings, and compares the raw bytes. The record binds the profile,
contract, assumptions, empty dependency set, target, settings, exact source,
raw typed MLIR, compiler and actual running checker.

The PR reports 42 negative controls at tree
`94e5342f2bcf92785a0341b94ad98fe75d61f44a`, including stale and cross-swapped
inputs, malformed and incomplete records, a wrong checker and refreshed
invalid claims. An add-two claim yields `x=0 expected=1 typed=2`.
Re-emission rejects a same-length whitespace edit even after its digest
is refreshed. The producer contains no typed parser or evaluator. The
replay trusts the checker build, independent typed reader, evaluator and
oracle, compiler/settings provenance, identity checks, Linux sealing and
procfd, and the trusted host, loader and private paths. Its scope ends at
typed MLIR. Executable identity remains separate under #2070, and a
canonical public format and general stage guarantees remain open.
[Integration fixture](../../tests/scripts/vs_executable_x86.flow) ·
[Replay checker](../../tests/mlir_commands/typed_increment_certificate_replay.flow) ·
[Language fixture](../../tests/lang/test_typed_increment_certificate.flow)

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

[#2077](https://github.com/flooooooooooow/flow/pull/2077), merged at
`de68458acccaf4a5041c9809fb72490fab94e9bb`, adds a complete independent
typed MLIR check of the same two functions and four clauses. It checks
signatures, typed SSA, control flow and dominance, the exact
`@increment` target with the original byte, and both return flows.
The typed evaluation agrees with the linked models and native routes on
all 256 inputs, with 255 direct calls and one fallback. A sealed Linux
memfd supplies the checked MLIR bytes to lowering. The private run binds
the compiler, checker, driver, MLIR, raw and noinline LLVM IR, object and
complete ELF. Controls reject a same-length MLIR substitute, malformed
SSA/CFG, a value-equivalent decoy and inlining that removes the physical
edge. Only positively checked artifacts are executed. The PR reports
91/91 MLIR command cases and four strict fixtures at tree
`d855a8456b61a61b246be83865e2892129074615` (Debian LLVM/MLIR/Clang 22.1.8,
GCC 14.2.0 and GNU ld 2.44).

The typed checkers, Linux memfd/procfd behavior and stable private paths
add to the linked call assumptions above. Identity checks before and after
native execution assume a stable local artifact. Atomic protection against
concurrent same-UID path replacement is outside this fixture's guarantees.
[Typed fixture](https://github.com/flooooooooooow/flow/blob/de68458acccaf4a5041c9809fb72490fab94e9bb/tests/lang/test_guarded_call_typed.flow)

[#2081](https://github.com/flooooooooooow/flow/pull/2081), merged at
`9e36957d35d548fe8fae4a79613cfcbe85eb2e60`, independently reads the complete
restricted two-function source and compares it with freshly emitted typed
MLIR for the same four reviewed contract clauses. The fixture checks 256
caller rows, 256 callee value rows, 255 direct calls with their original
argument, and one fallback. The reviewed clauses retain the nonzero callee
precondition.
Input `0` returns zero through the fallback and input `255` returns zero
through the direct call. The PR reports 25 controls at tree
`31b068a9563ba5da23801cf43252fa3dafdd17d9`, including changed source,
unsupported grammar, a wrong typed argument or target, a defined
value-equivalent decoy, and stale or substituted identities. The check
trusts the independent readers and models, checker build, identity checks,
Linux sealing and procfd, and the trusted host, loader and private paths.
The source-to-typed result covers this subject only.
[Source-to-typed fixture](../../tests/scripts/guarded_source_to_typed.flow)

#### Same-subject typed MLIR and Linux x86-64 counted sum evidence

[#2072](https://github.com/flooooooooooow/flow/pull/2072), merged at
`ec2148bf7fce880a85c9c445c2afcebe007dc6ce`, checks the reviewed
`counted_sum(xs: [u8; 4]) -> i32` against the exact byte-array sum.
It checks the complete admitted typed module, including the fault helper
and guarded loop. It proves safe indices 0–3, exactly one byte read per
index and the affine recurrence `S[i+1] = S[i] + b[i]` with
`0 <= S[i] <= 255i <= 1020`. It seals the checked MLIR for lowering,
binds tool, driver, linker fragment and build artifact identities, and
independently decodes the complete 32-byte scalar leaf and its backedge.
The typed and scalar machine proofs cover all `256^4` inputs symbolically.
The scalar build disables vectorization and unrolling. Controls check the
`i <= 4` fault, malformed SSA/CFG, changed guards, stale identities and
refreshed-digest access, branch and mapping mutations.

[#2078](https://github.com/flooooooooooow/flow/pull/2078), merged at
`2161343881600c815f9fc57d475a7171d6f1629c`, extends the chain to the
complete 40-byte default `-O2` SSE2 leaf. Its one subject-memory access
is a four-byte `MOVD` at RDI. The affine model proves pair sums at most
510, a final sum at most 1020, no packed 16-bit lane wrap, and EAX byte
coefficients `[1,1,1,1]` over all `256^4 = 4,294,967,296` inputs.
Two admitted instruction mutants produce coefficients `[2,2,0,0]` and
`[0,1,0,1]` and fail after refreshing the complete ELF digest. A guard-page
driver corroborates each accepted leaf with 1,027 native calls, comprising
1,024 position/value basis cases, zero, mixed 373 and maximum 1020.
Explicit mutants are inspected as snapshots. Both PRs report 92/92 MLIR
command cases and six strict fixtures with Debian LLVM/MLIR/Clang 22.1.8,
GCC 14.2.0 and GNU ld 2.44, on trees
`f6b015245770145cee31c3f9b2f353926a18f816` and
`eab7a3e735181645310c7d6a4abc7df50bf0d7d0`, respectively.

The checks assume four initialized, readable, stable bytes at a
nonwrapping address, SysV RDI/EAX entry and result state and valid return,
faithful instruction semantics and a stable static 4 KiB RX mapping.
The SSE2 case assumes SSE2 is enabled and the base is four-byte aligned
if alignment checking is enabled. The private checkers, sealed MLIR handoff,
driver and stable local toolchain and path identities remain trusted.
General optimized forms, allocation provenance, concurrent mutation,
runtime contracts and atomic execution binding remain open.
[Native fixture](https://github.com/flooooooooooow/flow/blob/2161343881600c815f9fc57d475a7171d6f1629c/tests/mlir_commands/x86_counted_sum.flow) ·
[Strict fixture](https://github.com/flooooooooooow/flow/blob/2161343881600c815f9fc57d475a7171d6f1629c/tests/lang/test_vs_counted_sum_x86.flow)

#### Linked Wasm increment evidence

[#2079](https://github.com/flooooooooooow/flow/pull/2079), merged at
`a350d39284210a99b066039e95c278be626c5421`, checks the exact 279-byte
Wasm v1 module produced for the reviewed increment source by
`./flow wasm32` with `--export increment -O O2`. The independent reader
checks the complete section layout, LEB extents, linker profile, memory
and stack-pointer global, unique function type, export and mapping, and
the complete local-get, constant-one, add and end body. It rejects
imports, start, calls, memory accesses and unsupported or trailing bytes.
The model evaluates all 256 inputs. Node hashes the same buffer passed
to `WebAssembly.Module` and agrees on all 256 raw and projected returns.

The private adapter passes a zero-extended byte as `i32` and projects
the low eight bits of the result. Input 255 yields raw `i32 256` and
projected byte 0. High bits for arbitrary callers are outside the contract.
Sixteen linked controls cover stale identities and changes to arithmetic,
export/type and section structure, malformed LEBs, calls, memory access
and trailing bytes. The controls are never instantiated. The PR reports
93/93 MLIR command cases and two strict offline fixtures at tree
`2bf12350ebeeeecb9235d596c82763897f182caa`, with module SHA-256
`84856f37e314706e2a4ab2813813f2ee56e88815fbb012201529344337feaf71`.

The run trusts the byte adapter, faithful Wasm and Node semantics,
stable private paths, the compiled checker and stable tools
(Flow, LLVM/MLIR/Clang/LLD 22, and Node). It records tool, source,
contract, checker, engine script and module identities. General
source-to-Wasm translation, whole-module program behavior, host ABI
correctness and target promotion remain open.
[Node fixture](https://github.com/flooooooooooow/flow/blob/a350d39284210a99b066039e95c278be626c5421/tests/mlir_commands/wasm32_increment.flow) ·
[Strict fixture](https://github.com/flooooooooooow/flow/blob/a350d39284210a99b066039e95c278be626c5421/tests/lang/test_vs_executable_wasm32.flow)

#### Checked raw LLVM handoffs

These LLVM/MLIR/Clang 22.1.8 checks cover complete admitted module shapes
through EOF and hand the checked bytes to Clang. The fixed parsers and models,
tools, host and private workspaces remain trusted. The Linux x86-64 fixtures
also assume sealed procfds and their existing callable-symbol contracts.
The Wasm fixture trusts the private byte adapter, LLD and Node. General LLVM
semantics and backend correctness remain open.

| Merged fixture | Measured evidence and limit |
| --- | --- |
| [#2087](https://github.com/flooooooooooow/flow/pull/2087), `b1ed9a569ce82fec60fbbc200d13ef35c4006378` | The 1,774-byte counted-sum module has four byte reads, four loop trips, five loop tests and one affine return. An exact histogram accounts symbolically for all 4,294,967,296 four-byte inputs and totals 0–1,020. Separately each native scalar and SSE2 driver makes 1,027 calls. Eleven model-only controls include a fifth read that the old route optimized away. Both Clang inputs are sealed copies. Stable initialized bytes and a nonwrapping base are assumed. |
| [#2088](https://github.com/flooooooooooow/flow/pull/2088), `c94baae1dd979dde38cca51d2bcd40b742872558` | The raw (635-byte) and noinline (688-byte) guarded modules each check 256 caller inputs, 256 leaf returns, 255 admitted contract returns, 255 exact calls with the original argument and one zero fallback. Sixteen controls, eight per stage, include a forbidden `increment(0)` call that the old route erased. The raw check precedes `forceattrs`. Clang consumes the sealed, checked noinline bytes. |
| [#2089](https://github.com/flooooooooooow/flow/pull/2089), `80b0665bde6fb11c2ac5cfc6edb2aae63064319b` | The 360-byte increment module checks 256 returns with no poison, memory access or call. Exact checked bytes go to Clang over stdin. The 256 LLVM results agree with 256 linked-Wasm and 256 Node observations under byte projection. Seven LLVM controls include a narrowing operation that introduces poison at 255 while leaving the old linked Wasm bytes unchanged. Sixteen linked controls remain in the gate. |

#### Native C replay for nested arrays and ordered matches

Both fixtures use same-translation-unit observers and independent models.
They trust the compiler, linker, runtime and observed host, observer, model
and private files. Local digest binding covers the observed artifacts.
General array and match semantics, cross-translation-unit ABI and alternate
backends remain open.

| Merged fixture | Measured evidence and limit |
| --- | --- |
| [#2094](https://github.com/flooooooooooow/flow/pull/2094), `86db4828ba23d02c944672d7aef632c2fb7bd83c` | Two internal `[4][3]i32` return functions over 64 roots yield 128 arrays, 512 ordered rows and 1,536 cells. A row-copy substitution first fails at root 1, `from_rows[2][0]`, with 11 in place of 1. The legacy golden and strict runner accept the fixture and mutant. [Hosted Clang execution](https://github.com/flooooooooooow/flow/pull/2094#issuecomment-7933964782) |
| [#2095](https://github.com/flooooooooooow/flow/pull/2095), `11d8b53d274452c01809f0e86b79c64c83771a16` | The ordered-arm model covers all 64 triples in `{-2, -1, 0, 1}³`, with arm counts 16/12/12/24. The inclusive guard yields nine mismatches, first at `(-1, 1, -1)`. Arm-precedence and wrong-bound controls yield four and ten mismatches. The unchanged legacy executable accepts the inclusive guard. |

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
| Core language: one Boolean source theorem (VS-02) | **Bounded.** `vs_bool_theorem` was introduced in #2044, which reports 15 passing CLI cases at `9118c1944`, including distributivity. At `75bad753157d6e5a7d14de15778d842d7caa981f`, the tool extracts one assumption-free `therefore` before proof erasure into a private `BoolObligation`. It stores parameter and instruction counts and up to 256 typed Boolean instructions (`False`, `True`, `Param`, `Not`, `And`, `Or`, `Eq`, `Ne`). Operands refer to earlier instruction indices or, for `Param`, a declaration-order slot. The last instruction is the conclusion. The evaluator consumes only the extracted obligation after the parser arena is released. The language fixture checks canonical instructions across shifted AST IDs and source spans and compares truth tables with the finite scalar oracle. All 25 CLI controls passed, including exhaustive checks of 1 assignment for zero parameters and 4,096 for twelve, and first counterexamples at `a=true b=false` for equality and the false De Morgan mutant. The 255-token inequality chain remains accepted with one `Ne` instruction per `!=`. The PR reports that expanding it into `Eq` followed by `Not` rejected that input. Named assumptions, imports, proof methods, calls and malformed or over-budget inputs fail closed. At `7da867a0b4c2aa551af020d10dc403bb6e7e2100`, #2066 adds a separate private consumer after parser release. It validates counts, opcodes, arity, sentinels, parameter slots and exact ordered postorder, rejecting missing, reordered, forward, self, shared, dead and trailing instructions before evaluation. Its independently implemented 64-bit-block semantics passed 1,728 generated truth tables and 27 CLI controls, including first refutations at rows 64 and 4,095; all 101 script files passed in protected merge-group CI. Canonical structure still cannot establish which source produced a well-formed obligation. At `f17998b33ebf02f261e3fd409ebc5af207860c2b`, #2067 adds a separate byte scanner, precedence parser and postorder emitter that imports only the shared plain model. After parser release and before canonical checking or evaluation, it requires agreement with the compiler AST extractor on parameter and instruction counts, every active opcode and both operands, and each witness-name byte span in declaration order. The PR reports identical exit status, stdout and stderr against prior main for 4,840 distinct sources plus three path and argument cases. All 30 CLI controls passed. Compatibility covers the 1–4,096 non-NUL byte and 255-token bounds, comments and raw non-NUL claim-coordinate payloads, ordinary labels, path claims and triple-coordinate labels, contextual identifiers including `and` and `or` parameters, existing precedence and grouping, symbolic and word operators, and inert trailing empty modules. The source fixture rejects changed opcodes, parameter slots, operands and counts, an extra active instruction, and commutative reordering with an equivalent truth table. It also rejects swapped witness spans and substitution of an unused parameter's span even when canonical checking and the truth table agree. The PR reports that bypassing the comparison allowed incorrect witness names to be printed. Protected merge-group CI passed the language tests, all four script shards, strict Tier 2 and documentation checks. At `c427a6817f82a407176ce1b4aad8f934382a7fa7`, [#2074](https://github.com/flooooooooooow/flow/pull/2074) adds pure Boolean if-expressions. Both readers emit the condition and branches in canonical order. The independent checker validates all three operands, including an unreachable arm, before selecting each truth-table result. All 35 CLI cases and both strict language fixtures passed, covering nesting, swapped branches, missing else, unknown unreachable names and a malformed third operand. The agreement covers the two readings of the source in one run. The theorem label is outside the behavioral obligation. The compiler lexer, parser and extractor, the separate byte reader, shared representation, comparison, independent canonical checker and evaluator, Stage A build toolchain and host remain trusted. Private persisted replay covers the reviewed conditional in #2084. General VS-01 exact-subject binding and evidence promotion, assumptions, compiler lowering and executable correspondence remain open. [#2044](https://github.com/flooooooooooow/flow/pull/2044) · [#2065](https://github.com/flooooooooooow/flow/pull/2065) · [#2066](https://github.com/flooooooooooow/flow/pull/2066) · [#2067](https://github.com/flooooooooooow/flow/pull/2067) · [Queue CI](https://github.com/flooooooooooow/flow/actions/runs/50761356027) · [Fragment and reproduction](../third-party/flow-verify.md#boolean-theorems-from-source) · [CLI fixture](../../tests/scripts/vs_bool_theorem.flow) · [Language fixture](../../tests/lang/test_vs_bool_obligation.flow) · [Source reader fixture](../../tests/lang/test_vs_bool_source.flow) |
| Core language models: finite postfix scalar expressions and contracts | **Bounded.** Value and definedness checking covers up to 65,536 `bool`/`u8` assignments. Replay recomputes the checker result. Synthesis checks one `u8` input over all 256 values, and contract checks enumerate the unary byte input/output relation. Wrapping, division by zero, downstream counterexamples and candidate-vs-reference refinement exercise the model. General source translation, compiler lowering and execution remain open. [Scalar checking and synthesis](#bounded-scalar-checking-replay-and-synthesis) · [Finite contracts](#finite-contract-adequacy-and-composition) |
| Core language models: finite scalar solver cross-check (VS-02) | **Bounded.** `vs_scalar_smt`, merged at `ffcdf682a0f340ebb2842809a7c5341338dbc609`, compares the exhaustive checker with optional 64-bit Z3 5.4.1 on QF_BV obligations that include definedness. It checks SAT witnesses with all inputs and both results fixed, and fails closed on missing solvers, unsupported inputs, malformed results, unknown or disagreement. The PR reports 17 focused tests at `e3acda285`, including nine SAT/UNSAT comparisons with the official Linux release. The version banner identifies a supported build string. Solver binary provenance remains an assumption. [#2043](https://github.com/flooooooooooow/flow/pull/2043) · [Fixture](../../tests/scripts/vs_scalar_smt.flow) |
| Source and linked control flow: one caller and one callee | **Bounded.** The source checker and arm64 interpreter check the supplied entry and return contracts, including the callee precondition on the branch that takes the call. Both examine all 256 byte inputs. Arm64 replay binds the source, executable and contracts. The Linux x86-64 fixture reuses the same reviewed source and contract for both C and MLIR routes and separately checks the exact linked edge on all 255 nonzero inputs, with the zero fallback. #2077 checks the same typed module and exact direct callee before lowering the sealed bytes. [#2050](https://github.com/flooooooooooow/flow/pull/2050) · [Linux x86-64 guarded call](#linked-linux-x86-64-guarded-call-evidence) |
| Core language: private persisted Boolean theorem replay (VS-02) | **Advisory, bounded, independently replayed.** A fresh checker reconstructs the reviewed conditional from its exact source, compares it with the compiler extraction, validates the typed obligation and witness names, and recomputes all four ordered assignments. The test-private record binds the source, policy and running checker and is consumed through EOF. The general certificate format and proof kernel remain open. [#2084](https://github.com/flooooooooooow/flow/pull/2084) · [Replay evidence](#private-persisted-typed-boolean-replay) |
| Core language models: independent unary byte certificates | **Bounded, independently replayed.** `vs_byte_certificate`, merged at `600c6a435`, reparses both supplied postfix claims, recomputes value and definedness for all 256 inputs, and checks the canonical table through end of record. The producer is outside the trusted base. The verifier, its finite semantics and its execution toolchain remain trusted. Eight merge-group fixture groups passed, including false equivalence, rebinding claims or definedness, reordered or duplicate rows, truncation and trailing bytes. [#2057](https://github.com/flooooooooooow/flow/pull/2057) · [Fixture](../../tests/scripts/vs_byte_certificate.flow) · [Queue CI](https://github.com/flooooooooooow/flow/actions/runs/50702299451/job/156453960000) |
| Source control flow: acyclic unary byte functions | **Bounded.** `vs_cfg`, merged at `88a3d55b6`, validates types and definitions at joins before evaluating supplied contracts over every admitted byte input. The parser, lowering and evaluator remain trusted. Its 11 fixture groups cover two nested branch shapes, vacuity, unsupported loops and scope/type errors. The wrong contract is refuted at `x=255, output=42`. A separate native fixture compares all 256 inputs. The contract verdict covers the source model. [#2054](https://github.com/flooooooooooow/flow/pull/2054) · [Fixture](../../tests/scripts/vs_cfg.flow) |
| Source and linked control flow: counted byte-array sum | **Bounded.** `vs_loop`, merged at `a3682c1ad`, checks the same prefix-sum recurrence in typed source declarations and a linked scalar arm64 loop. Extents 1 through 16 bound the maximum `i32` sum to 4,080. Replay recomputes the verdict on the identified source and executable bytes. The PR's macOS arm64 fixture at `b51a68e0a` refutes `i <= 4` at index 4 and rejects an add-to-subtract instruction change even when the executable digest is refreshed. The instruction fixture rejects 276 single-bit changes outside the trip-count immediate. For the fixed four-byte subject, #2072 and #2078 extend the typed recurrence to linked x86-64 scalar and SSE2 leaves. General vectorized loops and other lowerings remain open. [x86-64 counted sum](#same-subject-typed-mlir-and-linux-x86-64-counted-sum-evidence) [#2053](https://github.com/flooooooooooow/flow/pull/2053) · [Native fixture](../../tests/scripts/vs_loop.flow) · [Instruction fixture](../../tests/lang/test_vs_loop_linked.flow) |
| DSL expansions: flow blocks, dynamics, fields and shader | **Discovery and regression tests.** The census and parity suites locate the expanders and their generated forms. The FIR import-refresh regression and fixed typed/linked checks here cover admitted core programs. DSL expansion semantics, domain assumptions, numerical behavior and runtime correspondence remain open. [Feature census](../project/idiom-modernization/FEATURE-SURFACES.md) · [Flow-block parity](../../compiler/scripts/parity_flow_blocks.flow) |
| Runtime and FFI: restricted macOS arm64 call boundaries | **Assumed.** The increment, caller/callee, counted sum and quotient checks assume the Apple arm64 ABI, a faithful processor model and a loader that preserves the encoded instructions. The sum also assumes a valid pointer to initialized, readable memory of the declared extent, stable throughout the call. Native fixtures exercise those boundaries. General runtime and foreign contracts, allocation, layout, lifetime and ownership obligations remain open. [Export ABI](../language/export-abi.md) · [Runtime ABI](../../runtime/ABI.md) · [Increment evidence](#linked-arm64-increment-evidence) · [Quotient evidence](#linked-arm64-quotient-evidence) · [#2050](https://github.com/flooooooooooow/flow/pull/2050) · [#2053](https://github.com/flooooooooooow/flow/pull/2053) |
| Runtime and FFI: restricted Linux x86-64 call boundaries | **Assumed.** The increment and guarded-call checks assume the System V AMD64 low-byte ABI, a valid return address preserved across the tail jump where present, faithful instruction semantics and a Linux loader that maps the checked static ELF bytes under the 4 KiB page model and leaves them stable. The counted-sum slices also assume a stable four-byte memory region and the stated scalar or SSE2 call and alignment conditions. Native drivers exercise these boundaries. Process startup and broader runtime and foreign contracts remain open. [Counted sum evidence](#same-subject-typed-mlir-and-linux-x86-64-counted-sum-evidence) [Increment evidence](#linked-linux-x86-64-increment-evidence) · [Guarded call evidence](#linked-linux-x86-64-guarded-call-evidence) |
| Runtime and FFI: Wasm `i32` byte adapter | **Assumed and tested.** The caller supplies a zero-extended byte and observes both the raw `i32` result and its low-byte projection for the named export. Input 255 yields raw 256 and projected zero. The admitted module makes no host calls and performs no memory access. General host imports, ABI, memory and runtime contracts remain open. [Wasm evidence](#linked-wasm-increment-evidence) |
| Runtime and FFI: ABI v1 borrow with a reused owned output (VS-09) | **Tested.** On Linux x86-64 with Debian Clang 22.1.8, #2071 exercised a live aligned `i32[4]` and a populated `FlowFfiBuffer` from a successful owned handoff. Changing only the supplied stride from 4 to 8 yields `FLOW_FFI_ERR_STRIDE`, clears all seven output fields to their canonical empty values and preserves all four payload cells. A valid borrow then returns the exact input pointer and shows aliasing through writes in both directions. A test-private omitted-clear control failed at exit 63 despite returning the right error, and a distinct pointer to equal data failed at exit 66. The fixture keeps opaque metadata addresses live during the call and exercises no callbacks. Alignment rejection, mixed-invalid precedence, callback execution, general allocation lifetime or no-copy guarantees, other ABI types or targets, and compiler lowering remain open. [#2071](https://github.com/flooooooooooow/flow/pull/2071) · [Runtime ABI](../../runtime/ABI.md) · [Language fixture](../../tests/lang/test_ffi_buffer.flow) · [Native helper](../../tests/lang/ffi_buffer_abi_helper.h) |
| Runtime and FFI: ABI v1 owned handoff using one reused descriptor (VS-09) | **Tested with independent trace replay.** On Linux x86-64, #2080 runs nine single-fault `flow_ffi_buffer_try_own` seed/refusal/retry traces. Across 27 native calls, the replay checks 18 successes and nine exact refusals, all seven descriptor fields, canonical clearing, live data and opaque token identities, and all 32 backing bytes. A replay-only control that changes the eighth word is rejected after rebinding the trace. The ABI contract, observer, replay model, toolchain and stable private paths remain trusted. Callbacks stay opaque. Mixed-invalid precedence, transient accesses, allocation lifetime, callback behavior and other targets remain open. [#2080](https://github.com/flooooooooooow/flow/pull/2080) · [Fixture](../../tests/scripts/ffi_owned_handoff.flow) |
| Compilation stage: reviewed guarded call from source to typed MLIR (VP-14) | **Advisory, bounded.** The independent source and typed models agree on all 256 caller and 256 callee value rows and preserve 255 direct calls with the original argument and one fallback. A defined value-equivalent decoy fails the edge check. The four reviewed clauses retain their nonzero callee precondition. General source-to-typed validation remains open. [#2081](https://github.com/flooooooooooow/flow/pull/2081) · [Source-to-typed evidence](#linked-linux-x86-64-guarded-call-evidence) |
| Compilation stage: reachable unsigned divisions in compiler-produced typed MLIR | **Advisory, bounded.** `vs_division` checks all 65,536 pairs of two unrestricted bytes. The checker validates supported forward SSA operations, types, branch destinations and dominance, and requires every division to be reachable and every reached divisor to be nonzero. Replay binds source bytes, emitted MLIR, assumptions, and compiler and checker executable identities. The source filter, Stage A emission, checker model, launcher and host remain trusted. A wrong-argument guard refutes at `x=1, d=0` and a reversed division at `x=0, d=1`. The queue tree at `fd4c60656` passed 14 CLI cases and two strict language fixtures, covering a two-predecessor join, two distinct division sites, and rejection when one site is unreachable. [#2058](https://github.com/flooooooooooow/flow/pull/2058) · [#2060](https://github.com/flooooooooooow/flow/pull/2060) · [CLI fixture](../../tests/scripts/vs_division.flow) · [SSA fixture](../../tests/lang/test_vs_division_ssa.flow) · [Queue CI](https://github.com/flooooooooooow/flow/actions/runs/50709011871) |
| Compilation stage: independent certificates for typed byte division | **Advisory, bounded, independently replayed.** `vs_division_certificate`, merged at `b57d8107ae`, independently parses freshly emitted typed MLIR, enumerates all 65,536 byte pairs, and recomputes the complete ordered division site list and visit counts. The guarded fixture visits its division site on 65,280 inputs and takes the fallback on 256. The two-site fixture records 255 and 65,025 visits, respectively. The verifier refutes a wrong-argument guard at `x=1, d=0`. It rejects omitted sites even when the record's count is corrected and all digests still match. Duplicate, reordered, extra, stale, malformed, truncated and trailing records are rejected, as are unsupported operations and unreachable division sites. Replay binds the source, emitted typed MLIR, assumptions, compiler and verifier binaries. The source filter, Stage A emission, verifier and its build toolchain, host and launcher remain trusted. The producer's parser, evaluator and site list are outside the trusted base. All four certificate CLI groups and three division language fixtures passed in merge-group CI. [#2062](https://github.com/flooooooooooow/flow/pull/2062) · [CLI fixture](../../tests/scripts/vs_division_certificate.flow) · [Language fixture](../../tests/lang/test_vs_division_certificate.flow) · [Queue CI](https://github.com/flooooooooooow/flow/actions/runs/50720433837) |
| Compilation stage: reviewed byte quotient from typed MLIR to raw LLVM IR (VP-16) | **Advisory, bounded.** #2082 independently checks the complete admitted typed and LLVM modules against the reviewed quotient inequalities for all 65,536 byte pairs. Both models observe 65,280 divisions with the original unsigned operands and 256 zero-divisor fallbacks. A valid-SSA hoisted division is rejected for undefined behavior at `(0, 0)`. The PR reports 43 model-only controls and a focused LLVM/MLIR 22.1.8 run. It trusts the readers, models, pinned tool paths and binaries, Linux sealing and procfd, and the host, loader and private paths. Source validation, optimization, code generation and native behavior remain outside this stage check. [#2082](https://github.com/flooooooooooow/flow/pull/2082) · [Lowering fixture](../../tests/mlir_commands/quotient_llvm_lowering.flow) · [Language fixture](../../tests/lang/test_vs_quotient_llvm.flow) |
| Compilation stage: independently checked typed MLIR for one linked increment (VS-02) | **Advisory, bounded.** The exact source, independently parsed and evaluated typed MLIR, linked ELF model and native driver agree on all 256 byte inputs with the fixed increment oracle. A sealed Linux memfd supplies the checked bytes to lowering, and the integration run records the LLVM IR, object and ELF identities. Structural controls reject value-preserving alternatives. The executable replay record binds source and executable identities. #2083 separately replays a private typed record. A canonical public typed evidence format and a general source-to-IR theorem remain open. [#2070](https://github.com/flooooooooooow/flow/pull/2070) · [Same-subject increment evidence](#same-subject-typed-mlir-and-linux-x86-64-increment-evidence) |
| Compilation stage: private persisted typed increment replay (VS-02) | **Advisory, bounded, independently replayed.** A fresh checker validates the complete typed graph and all 256 ordered modulo returns before re-emitting the reviewed source with recorded strict settings. It checks exact byte agreement with the bound raw MLIR. The scope ends at typed MLIR. A canonical public format and general proof kernel remain open. [#2083](https://github.com/flooooooooooow/flow/pull/2083) · [Replay evidence](#private-persisted-typed-increment-replay) |
| Compilation stage: closed FIR integer-addition folds (VS-04) | **Bounded.** `vs_fir_fold`, merged at `df9fac1915e50d173d03f4c6a7b87e318a30618f`, builds two FIR graphs from the same source and runs `const_fold` on one. It compares the replacement constant at the same operation and result for additions with two direct decimal byte constants whose sum is below 256. The controls accept `7 + 8`, report `255 + 1` as unsupported, and reject mutated operands and replacements. A file with zero qualifying additions is unsupported. The PR reports passing command and graph controls at `c96e12498`, with the graph fixture compiled using GCC 14.2. At `35583af6d29d8615210890fcb60ae9ce9804e37c`, #2075 adds a CLI regression at an unchanged entry path. A same-length imported edit yields unsupported, removal yields a missing-import diagnostic, and restoration recovers the bounded verdict. All three fixture groups passed. Canonical dependency identities and general optimization validation remain open. [#2075](https://github.com/flooooooooooow/flow/pull/2075) · [#2045](https://github.com/flooooooooooow/flow/pull/2045) · [Command fixture](../../tests/scripts/vs_fir_fold.flow) · [Graph fixture](../../tests/lang/test_vs_fir_fold.flow) |
| Compilation target: macOS arm64, restricted linked Mach-O symbols | **Bounded and tested.** Stage A and Apple Clang build the native fixtures. The increment checker interprets `_increment` over all 256 inputs and refutes the `+2` build. Separate linked checks cover the one-caller/one-callee pair, fixed-extent byte sum and the reviewed `_quotient` leaf, which passed native Apple Silicon qualification over all 65,536 byte pairs. Process behavior and general compiler-stage correctness remain open. [Quotient artifact and controls](#linked-arm64-quotient-evidence) [Increment artifact and controls](#linked-arm64-increment-evidence) · [#2050](https://github.com/flooooooooooow/flow/pull/2050) · [#2053](https://github.com/flooooooooooow/flow/pull/2053) |
| Compilation target: Linux x86-64, one linked ELF symbol | **Bounded and tested.** The checker and the native driver agree on all 256 byte inputs at `increment` for the C and MLIR routes. Replay checks exact source and executable identities and rejects a C-route record for the MLIR ELF. An add-two artifact remains refuted after its digest is updated in the record. The compiler-built multiply-three leaf is unsupported. The MLIR command gate records toolchain identities, artifact hashes and byte-identical same-toolchain rebuilds. General ELF validation and translation correctness remain open. [Increment artifacts and controls](#linked-linux-x86-64-increment-evidence) · [#2063](https://github.com/flooooooooooow/flow/pull/2063) · [#2068](https://github.com/flooooooooooow/flow/pull/2068) |
| Compilation target: Linux x86-64, one linked guarded call edge | **Bounded and tested.** Both the C and MLIR builds pass all 256 caller inputs, 255 callee inputs and exact tail-call paths, and the zero fallback. The independent typed check covers the same contract and direct call. Value-preserving inlining and a byte-identical decoy fail the edge check. The exact static ELF artifacts and separate build routes are recorded under the restricted callable-symbol assumptions. General backend, process and runtime guarantees remain open. [#2069](https://github.com/flooooooooooow/flow/pull/2069) · [Guarded call artifacts and controls](#linked-linux-x86-64-guarded-call-evidence) |
| Compilation target: Linux x86-64, fixed four-byte sum | **Bounded and tested.** The exact typed MLIR and the complete scalar and SSE2 leaves have independent affine checks across the `256^4` domain. Each native run supplies 1,027 guard-page calls. Other byte-array extents and instruction shapes, general backend correctness and process behavior remain open. [Counted sum artifacts and controls](#same-subject-typed-mlir-and-linux-x86-64-counted-sum-evidence) |
| Compilation target: Wasm32, one complete linked module profile | **Bounded and tested.** The complete reader and Node agree on 256 raw and projected returns and the checker rejects 16 linked controls. The result is scoped to the exact LLVM/LLD 22 output profile and the reviewed byte adapter. The platform tier decision and general Wasm validation remain open. [Wasm artifact and controls](#linked-wasm-increment-evidence) |
| Compilation stage: persisted FIR dependency closure (VS-01/VS-04) | **Advisory, bounded, independently replayed.** [Two fixed closure shapes and one fold](#private-persisted-fir-dependency-closure-replay). |
| Source and typed control flow: persisted guarded-call composition (VS-06/VS-07) | **Advisory, bounded, independently replayed.** [One reviewed call edge and its contracts](#private-persisted-guarded-call-composition-replay). |
| Runtime and FFI: checked OWN, callbacks, spans and aggregate values (VS-09) | **Tested with independent trace replay.** [Fixed native ABI v1 fixtures](#native-abi-v1-replay). |
| Compilation stage: counted sum, guarded call and Wasm increment through LLVM IR (VP-16) | **Advisory, bounded.** [Three checked LLVM handoffs](#checked-raw-llvm-handoffs). |
| Compilation stage: nested array returns and ordered guarded destructuring (VP-16) | **Tested with independent trace replay.** [Fixed native C fixtures](#native-c-replay-for-nested-arrays-and-ordered-matches). |

These per-subject checks close bounded slices. Private persisted increment,
Boolean, FIR closure and guarded-call replay complement the independent
unary expression and typed division no-fault certificates. Checked LLVM
handoffs and native C/FFI trace replays cover the named fixtures.
General VS-01 evidence binding and VS-02 proof checking remain open,
including a canonical public typed certificate format, proof kernel and
standard SMT certificate checking. General VS-08 numerical guarantees,
VS-09 effect, memory, runtime and FFI verification, VP-14 source-to-IR
validation, VP-16 backend validation and whole-program equivalence remain
open. Platform qualification and production promotion retain their separate
gates.

Continue VS-01 and VS-02 in separate narrow slices. Review the evidence binding and promotion boundary, and validate the connection between the finite scalar verifier and Flow obligations with positive and negative controls. Keep the trusted fragment limited until these gates pass.

### Additional bounded backend and DSL evidence

The PRs below merged through the protected queue after focused replay,
independent review and exact-head and merge-group checks. The native
observations trust the reviewed fixture, compiler, linker, runtime and host,
observer, independent model and private files. Artifact hashes bind local
consistency rather than authenticate provenance.

| Bounded scope | Checked measurements and limits |
| --- | --- |
| [#2096](https://github.com/flooooooooooow/flow/pull/2096), C effect restoration (VS-09, VP-16) | Nine seed pairs with two repetitions yield 18 calls, 36 snapshots, 72 slot identities, 198 ordered output lines and 18 zero returns. Omitting the Audit restore leaves Ledger in the NULL/NULL case. Always restoring NULL loses the Ledger seed. Replay checks thread-local slot identity at call boundaries and direct effect output. Intra-call restoration, nonlocal exits and concurrency remain open. |
| [#2097](https://github.com/flooooooooooow/flow/pull/2097), finite binary32 reduction order (VS-08, VP-16) | Two real symbols yield 10,440 native results on all 5,220 vectors of length zero to three over 17 finite encodings. The integer model rounds each addition to nearest-even and checks result bits, including signed zero and overflow to infinity. Reversing the direct loop changes 200 results, first at `[1e8, -1e8, 1]`. The x86-64 SSE2 fixture assumes FTZ/DAZ disabled. General rounding modes, NaNs, exception flags and numerical error bounds remain open. |
| [#2098](https://github.com/flooooooooooow/flow/pull/2098), periodic flow-block expansion (VP-14, VP-16) | Two generated structs and ten helpers produce byte-identical C from the source and raw expansion routes. Six dyadic timesteps over all sequences of length zero to three yield 259 sequences, 1,452 native step calls and 1,970 state rows. The clean corpus reaches 94 firings in one call. An integer-nanosecond model detects the reduced catch-up cap and residual-time loss. The observed binary64 toolchain and flags are assumed. General DSL lowering and a general catch-up ceiling remain open. |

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
The owner approved the linked quotient's advisory contract and Apple arm64
call assumptions on 2026-12-21. See the [qualification evidence](#linked-arm64-quotient-evidence).
Production promotion requires a separate decision.
