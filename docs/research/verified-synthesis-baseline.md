# Verified synthesis: VS-00 baseline and design proposal

Part of [#1793](https://github.com/flooooooooooow/flow/issues/1793).
Baseline inspected: `f5ea0f9a917efefbde71a3d9acbefefda6b5fcba`.
This is a research proposal and finite oracle corpus, not a shipped feature,
a proof checker, a new public API or an approved change in language semantics.

## Inventory and ownership at the inspected revision

| Anchor | Observed implementation | Limitation / next owner |
| --- | --- | --- |
| `compiler/src/semantic_facts.flow` | Relation payload, provenance, status, recognition mask and support; status-based optimization gate | No proof/subject/dependency binding; VS-01 extends the existing model |
| `compiler/src/semantic_pipeline.flow` | Allocation-free ledger add/project/residual operations | No independent evidence checker; VS-01 |
| `compiler/src/dynamic_invariants.flow` | Deterministic observation miner and guarded/proven selection policy | Observation is not proof; reuse existing discovery, VS-01/03 |
| `compiler/src/proof_lower.flow` | Erases theorem and assume/therefore nodes before backend execution | Parsing and erasure are not verification; VS-02 |
| `compiler/scripts/parity_proofs.flow` | Accept/reject and proof-document parity | Does not establish theorem truth; retain parity while adding distinct checking |
| `tests/lang/test_semantic_stack.flow`, `test_dynamic_invariants.flow` (same directory) | Existing status/projection/residual and mining controls | Reuse rather than duplicate |
| [Existing compiler research](compiler-optimization-2026.md) | Restricted rule validation and deterministic extraction, with negative controls | #1668 owns extraction/optimizer work; VS-04 shares actual translation validation |
| [Recognition semantics](../language/recognition-semantics.md) | Structural fingerprints/projections | Not behavioural equivalence, numeric error or timing evidence; VS-08 |
| [Effects cookbook](../effects-showcase.md) | Typed effects and installed capability implementations | Not an information-flow security proof; VS-09 |
| [Verification design](../language/verification.md) and [flow-verify](../third-party/flow-verify.md) | Minimal proof syntax and proof-document corpus | Formal checker is not established; VS-02 |

The current optimization gate tests the status field; its return value does
not establish the truth or provenance of the status or that a guard has
actually been emitted. Do not route untrusted external evidence to this gate
without an independently checked promotion boundary. Do not change that gate
or bootstrap artifacts in VS-00.

Cross-reference #1668 (compiler research), #1713 (idiom modernization),
and #1714 (feature census). This snapshot records a historical design
baseline. The feature census owns feature status.

## Proposed evidence contract v0 (for review, not serialization or API)

Each obligation identifies the exact source, reference/specification and
candidate, the semantic fragment and version, assumptions, protected
observations, dependencies and target context. The relation is explicit:
equality, refinement including definedness, numerical error bound, resource
bound or a relational security property. The producer is not the authority.

An evidence record binds that obligation to the actual checker/encoding
version, input and output artifacts, resource limits, trust model and result.
An artifact proof must be checked against the exact artifact and assumptions,
not simply a producer-provided status or a matching filename. A content hash
binds artifact identity. Independent checking establishes correctness. Guard evidence must identify the dominated
region, guard predicate and correct generic fallback.

| Result | Meaning | Proposed authorization |
| --- | --- | --- |
| Unknown / unsupported / timeout | No established result | None |
| Refuted | Reproducible violating input or trace | Reject candidate |
| Tested | No violation in named finite sample or corpus | No promotion to unrestricted proof |
| Bounded | Exhaustive or solver-backed result for explicitly stated bounds | Only within independently checked applicable bounds |
| Guarded | Verified specialized relation under an emitted guard with correct fallback | Only in that scope |
| Proven | Independent checker establishes the stated obligation under recorded assumptions | Only for matching subject, context and scope |

Solver-reported UNSAT without an independently checked certificate carries
the solver's trust and provides no proof-carrying guarantee. A finite exhaustive result
can establish the relation for that exact finite model only; it does not
establish compiler/backend correctness. Unsupported or unmodeled features
must remain explicit. Do not extend the existing fact enum or stable surface
before review.

### Trust and resource decisions to review

The initial model is pure scalar booleans and fixed-width integers, with
explicit overflow and definedness semantics. Start with a restricted fragment
whose encoding can be compared to an independent reference. No unchecked
float reassociation, pointers, effects, recursion, concurrency, external I/O
or machine-code claims in the first solver slice. Distinguish Flow source
semantics from a mathematical bitvector model and from target C semantics.

The trusted base includes the specification interpretation, obligation
encoding, independent checker, artifact identity machinery, and any explicitly
trusted compiler/runtime assumptions. The candidate, LLM and external solver
output are untrusted inputs. Certificate checking reduces solver trust only
for supported certificate formats; it does not remove trust in the encoding.
A future adapter needs pinned tool versions, deterministic input and bounded
time, memory, result size and process isolation. Missing tools, exhaustion,
malformed responses and unsupported certificates yield unknown or error,
never success. Numerical budget values and stable interfaces are open design
decisions.

Specification adequacy needs separate reference, mutation and non-vacuity
checks. A valid proof of a weakened specification is not a valid replacement
for reviewed intent. Composition needs entailment between caller guarantees
and callee assumptions. Privacy requires comparison across executions with
equal public inputs and different secrets; output-only tests exclude timing,
termination, exceptions, logs, persistence and other observations.

## First executable oracle corpus

The new Flow-only test under `tests/lang/test_verified_synthesis_baseline.flow`
uses deliberately tiny integer domains and separate simple reference
implementations. It does not call a solver, compiler validator or production
optimization gate. Future validators can use it as a finite reference-case
corpus. It does not independently interpret Flow semantics.

| Case | Domain | Expected positive and negative controls |
| --- | --- | --- |
| Specification adequacy | x in [-8, 8] | Multiplication equals repeated addition in all 17 cases; square-plus-one mutant fails exact specification in all 17, but passes nonnegative-only contract in all 17 |
| Non-vacuity | x in [-8, 8] | Contradictory assumption x > 8 and x < -8 has zero witnesses |
| Composition | x and local y in [-8, 8] | Stage A guarantees [-7, 9]; stage B locally doubles its admitted inputs; exactly one composed boundary violation, x=8 giving y=9; local correctness does not establish composition |
| Relational public output | public in [0,3], each secret in [0,1] | Public-only output invariant across all pairs; branching on secret creates 8 ordered-pair leak witnesses |
| Discrete invariant | state in [0,8] | Halving stays in range; increment mutant violates at state=8 only |

These are finite integer oracle cases, not claims about continuous ODEs,
floating-point behaviour, actual capability enforcement or noninterference of
compiled programs. The existing #1668 local rewrite test covers the initial
identity/effect controls. IEEE corner cases, bounded arrays, genuine stateful
DSP, continuous dynamics, actual secret sinks, and cross-backend execution
are outstanding VS-00 corpus expansions; do not mark the full package done.

### Reproduction and evidence recording

From a clean checkout, record the actual commit, host and toolchain identity
before running:

```bash
git rev-parse HEAD
git status --short
uname -a
cc --version
./flow test-lang tests/lang/test_semantic_stack.flow tests/lang/test_dynamic_invariants.flow tests/lang/test_compiler_research_contracts.flow
./flow test-lang tests/lang/test_verified_synthesis_baseline.flow
./flow tool compiler/scripts/parity_proofs.flow
```

Run the first and last existing gates at base and candidate; the new test
exists only on the candidate. Exit zero means the expected positive and
negative controls were observed. It makes no claim that a new verifier is implemented.
Exit 1–4 identifies spec/non-vacuity, 5–9 composition, 10–12 relational
output, 13–15 discrete invariant. For a test sensitivity check, temporarily
replace the square mutant with the exact candidate: expected exit 2.
Replacing the leaking branch with public-only output should give exit 12.
Replacing the increment mutant with halving should give exit 15. Run each
mutation separately, restore source and record actual exit statuses; do not
commit mutations or local output.

Required repository gates remain those in AGENTS.md for language tests and
docs. Record exact commands, host/toolchain versions, logs and failures;
distinguish test failure from compile failure and from unavailable tooling.
A test passing at one SHA is not evidence for a different merge-group SHA.

## Advisory finite public-return noninterference check

`./flow tool vs_scalar_noninterference DOMAIN PUBLIC_COUNT EXPRESSION` checks
one restricted relational property in the existing scalar postfix model.
Variables before `PUBLIC_COUNT` are public and the rest are secret. For each
public assignment, the tool exhaustively compares the expression's return
definedness and value at the all-zero secret assignment against every other
secret assignment. Equality to that anchor establishes pairwise equality in
the finite model. Public variables and then secret variables are enumerated
in mixed-radix order with the lowest-index variable changing fastest, so the
tool reports a deterministic first witness and exact anchor-comparison count.

This is an advisory VS-09 research check, not a security policy or a claim
about compiled Flow programs. Its only observation is scalar return
definedness and value. It does not model source control flow, timing,
termination beyond expression definedness, memory access, exceptions, logs,
persistence, FFI calls, capabilities, declassification or other sinks. The
existing expression parser, evaluator and assignment enumeration remain in
the trusted base. Unsupported syntax, an over-budget domain and a domain with
no secret variable fail closed with exit status 2.

For example, `u8,bool 1 x0` is bounded because the return ignores the secret,
while `bool,bool 1 x1` is refuted with the first pair of secret values. A
secret-dependent divisor is also refuted when definedness changes. A uniform
undefined expression is return-observation-equivalent in this model; that
does not establish termination-sensitive noninterference.

The initial draft had only remote source inspection. Local verification was
later run on PR head `b74692d7c` on macOS arm64. The semantic-stack,
dynamic-invariant, compiler-research and baseline tests all passed. The proof
parity gate passed with 898/1,054 accepted forms, zero recorded accept/reject
mismatches, one runtime case and 2,108 proof documents matching. The wiki
navigation check and wiki build also passed after adding this page to the
sidebar.

Tests against base, the suggested mutation-sensitivity runs, and platform
qualification were not run locally. The outcomes above are measured candidate
results, not proof of a general verifier or compiler correctness. No bootstrap
or compiler source changes are required by this slice.

## Next slice and open decisions

VS-01/02 should use the existing ledger or an internal compatible sidecar,
and a restricted typed obligation encoding. First establish valid and invalid
integer obligations with actual counterexample replay, explicit unsupported
and timeout outcomes and a reviewed promotion boundary. Then extend proof
dependency identity and certificate checking. Do not introduce new language
syntax or a second proof ledger. Review semantic fragment, encoding and trust
model with maintainers before implementation changes. The remaining VS-00
corpus, toolchain baseline and explicit design approval are still open.

## Opt-in scalar checker

The operator approved a standalone checker for the first finite scalar slice.
The postfix notation is an internal research tool interface. Invoking it is
explicit and its result is advisory. The compiler and semantic ledger do not
consume the result. [Issue #2034](https://github.com/flooooooooooow/flow/issues/2034)
tracks this slice.

```text
./flow tool vs_scalar_check DOMAIN REFERENCE CANDIDATE
./flow tool vs_scalar_check u8 'x0 0 +' 'x0'
```

`DOMAIN` is a comma-separated list of `u8` and `bool` input types, or
`none` for a closed expression. Each quoted expression is a postfix program.
Variables `x0`, `x1` and onward refer to inputs in domain order. The checker
enumerates every assignment for domains of at most 65,536 assignments.
It compares both definedness and output values. An undefined operand makes
the enclosing operation undefined, and an assignment where only one
expression is defined is a counterexample.

A successful result applies to the two supplied expressions in that finite
model. It depends on the parser, evaluator, assignment enumeration and the
toolchain used to run them. Any translation from Flow source into the model
requires its own verification. General Flow program equivalence and backend
correctness remain outside the checker's scope.

Unsigned literals range from 0 through 255. Addition, subtraction and
multiplication wrap modulo 256. Division rounds down and division by zero
is undefined. Boolean literals are `true` and `false`. Operators are
`+`, `-`, `*`, `/`, `==`, `and`, `or` and `not`. Equality compares
operands of the same type. Both expressions must have the same result type.

| Exit | Result | Interpretation |
| --- | --- | --- |
| 0 | bounded | Both expressions agree on every assignment, including where both are undefined. |
| 1 | refuted | The report gives the first differing assignment and both evaluations. |
| 2 | unsupported | The input is malformed, outside the fragment or over budget. |

For example, comparing `0 x0 /` with `0` on domain `u8` yields a witness
at `x0=0`. The reference is undefined and the candidate returns zero.

To save an advisory result and check it again, run both commands in the
same trusted checkout. Supply the expected obligation on each invocation.

```text
./flow tool vs_scalar_replay record u8 '0 x0 /' '0' > division.record
./flow tool vs_scalar_replay replay u8 '0 x0 /' '0' < division.record
```

Replay reruns the checker and compares the complete transcript byte for
byte. It binds the argument spelling, format and semantics versions,
checker exit status and output. A successful replay can confirm either a
bounded result or a counterexample. Its success describes agreement with
the recomputation. It assumes the local checker and toolchain are trusted.

### Independent byte certificate replay

```text
./flow tool vs_byte_certificate_generate "x0 255 +" "x0 1 -" > byte.record
./flow tool vs_byte_certificate "x0 255 +" "x0 1 -" < byte.record
```

The experiment checks one `u8` input and a `u8` result. Use `x0` for the input.
Each postfix claim fits on one line and permits spaces and tabs between
tokens. The producer writes the version, domain, exact claim lines and
256 entries in input order. Entries run from `000` to `0ff`, with `100` for
undefined results.

The verifier independently parses the supplied claims, evaluates both
expressions for every byte and compares the results with the table. It
returns 0 on agreement, 1 on a counterexample and 2 for a rejected
certificate or unsupported claim. This opt-in format is experimental.

### Checking acyclic source functions

`vs_cfg` lowers one exported function from Flow's parsed syntax tree to a
typed control-flow graph. The supported function takes one byte and returns
one byte. Its body can use typed immutable locals, Boolean conditions,
nested forward branches and returns. Explicit narrowing to `u8` determines
where supported arithmetic wraps.

The verifier checks types and forward edges before evaluating the graph.
At a join, a value can be used only if every incoming path defines it.
The precondition and postcondition use the scalar checker's postfix
notation. The verifier checks the postcondition for every admitted byte
input, reports a failing input and output, and rejects an empty input domain.

```text
./flow tool vs_cfg function.flow 'x0 0 ==' 'x1 7 =='
./flow test-scripts vs_cfg
```

This command checks the supplied source and contracts. Its lowering and
evaluator are part of the trusted implementation. The native regression
compares a compiled fixture against an independent expected result at all
256 inputs. A verdict from this command applies to its source model.
Producing executable-bound evidence requires a separate linked-code check.

### Unary synthesis

`./flow tool vs_scalar_synth 'x0 1 + 1 +' 1281` searches a fixed unary
byte grammar. It tries the input, the 256 constants, then each operation
`x0 c +`, `x0 c -`, `x0 c *` and `x0 c /` for every byte constant.
A failed candidate supplies an input for screening later candidates.
A surviving candidate must agree with the reference on all 256 inputs.
The command prints each new witness and returns the first match in grammar
order. Exit 1 means the entire grammar was exhausted. Exit 2 means
unsupported input. Exit 3 means the candidate budget ran out.

### Finite contracts

`./flow tool vs_scalar_contract adequacy PRE POST` checks a total,
single-valued contract on its admitted byte inputs. The Boolean precondition
uses `x0`. The Boolean postcondition uses input `x0` and output `x1`.
An empty input domain, an undefined relevant clause, a missing output or a
second permitted output yields a counterexample or a vacuity report.

`./flow tool vs_scalar_contract compose PRE GUARANTEE NEXT_PRE` checks
the boundary between two functions. Each admitted input must have at least
one permitted output. Each permitted output must satisfy the next
precondition, where it is called `x0`. Multiple permitted outputs are valid
for this check. The tool evaluates contracts supplied by the caller.
Implementations need separate checks against those contracts.

To check a change to a specification, run
`./flow tool vs_scalar_contract refines PRE REFERENCE_POST CANDIDATE_POST`.
The checker compares both postconditions on every byte output for each
admitted input. Each candidate must permit at least one output per input.
A newly permitted output yields a witness. The reference and candidate
must both be defined throughout the admitted domain.

When the input domains differ, run
`./flow tool vs_scalar_contract refines REFERENCE_PRE REFERENCE_POST CANDIDATE_PRE CANDIDATE_POST`.
Both preconditions must be defined for every byte input. The reference must
admit at least one input, and the candidate must admit each reference input.
The candidate postcondition must be defined for every byte output on each
candidate input, with at least one permitted output per input. The checker
compares postconditions only on reference inputs. The success counts cover
the candidate domain and its permitted pairs.

## Checking a linked arm64 function

The experimental `vs_executable` tool checks this contract: for each
unsigned byte `x`, calling `increment(x)` returns `(x + 1) mod 256`.
It accepts a source file consisting of one exported function of this form,
with a decimal byte literal as the addend:

```flow
export function increment(x: u8) -> u8 { return x + 1 }
```

On macOS arm64, run the integration fixture to build the function with
Stage A and Clang, link it into a native executable, and check its result:

```text
./flow test-scripts vs_executable
```

For an existing build, provide the source and linked executable explicitly:

```text
./flow tool vs_executable record increment.flow program > increment.record
./flow tool vs_executable replay increment.flow program < increment.record
```

The checker reads both files once. It evaluates the source expression and
the linked instructions at the local `_increment` symbol on all 256 inputs.
A disagreement with the contract yields a witness and exit 1. Unsupported
input or a transcript mismatch yields exit 2. A successful record binds
the source and complete executable bytes by SHA-256. Replay checks those
identities and repeats the evaluation.

The claim applies to a call at the symbol's linked address under the stated
arm64 calling convention. It assumes the loader maps the checked bytes at
that address, they remain unchanged, and the processor implements the modeled
instructions. It also trusts the checker and its build. Startup, symbol
interposition, the caller, foreign code and other functions are outside the
claim. Matching source and binary behavior establishes this contract for
both inputs to the checker. It does not attest the history of the build.

## Checking a linked Linux x86-64 function

`vs_executable_x86` checks `increment(x: u8) -> u8` against its
add-one-modulo-256 contract over all 256 inputs. It reads an unstripped,
static little-endian ELF64 executable, locates the sized `increment`
symbol in the symbol table, and checks that the section and a unique
read-execute load mapping agree on the symbol's file bytes. Its accepted
leaf is the complete `lea eax, [rdi+disp8]; ret` sequence. The byte result
is the low byte of the sum regardless of the unknown high bits of the
argument register. LEA performs no memory access.

```text
./flow tool vs_executable_x86 record increment.flow program > increment.record
./flow tool vs_executable_x86 replay increment.flow program < increment.record
./flow test-scripts vs_executable_x86
```

Replay binds the exact source and entire executable by SHA-256 and
rechecks both results under the same model, contract and assumptions.
The checked format excludes dynamic linking, relocations, executable
mapping aliases on the symbol's pages, and bytes after the final section
table. Other symbol sizes and instruction sequences are unsupported.
The native integration test builds the Flow fixture using Stage A and
links it with the host C toolchain. Its freestanding driver separately
calls the exact linked leaf on all inputs. A changed displacement of
two produces the witness `x=0, expected=1, executable=2` even with a record
that carries the changed executable's digest.

The claim covers a direct System V byte call with a valid return address,
stable code bytes, and a Linux loader mapping the symbol as checked with
4 KiB pages. The source recognizer, checker implementation and its build
toolchain, and the host, ABI, and hardware semantics are trusted. The
artifact-producing compiler is used to create the native fixture. The checker
reads the executable supplied by the caller and checks its behavior in the
restricted model. The process entrypoint, other functions, and runtime
behavior are outside the claim.

## Caller-supplied contracts for two linked functions

`vs_call_contracts` checks two exported functions with one unsigned byte
argument and result each. The callee returns its argument plus a byte
literal. The caller returns a constant on one equality branch and calls
the callee with its original argument on the other branch. Names are read
from the typed declarations. The checker accepts only source and linked
instructions it can interpret.

The contracts file contains four newline-terminated Boolean postfix
expressions. In order they are the callee precondition, callee
postcondition, caller precondition, and caller postcondition. In each
line `x0` is the input. Postconditions can also refer to the output as
`x1`. Here the callee accepts nonzero inputs and increments them. The
caller returns zero for input zero and increments every other input.

```text
x0 0 == not
x1 x0 1 + ==
true
x0 0 == x1 0 == and x0 0 == not x1 x0 1 + == and or
```

```text
./flow tool vs_call_contracts record pair.flow program contracts.txt > pair.record
./flow tool vs_call_contracts replay pair.flow program contracts.txt < pair.record
./flow test-scripts vs_call_contracts
```

For all 256 inputs the checker compares source and linked results and
checks which branch reaches the callee. For an admitted caller input,
the call must satisfy the callee precondition. Each admitted result must
satisfy its postcondition. Undefined preconditions and empty admitted
domains fail. The evidence binds all three files. Replay repeats the
checks. The claim covers calls at the two linked symbols under the Apple
arm64 ABI and the loader and machine assumptions above. The driver and
the meaning of the user's chosen contracts remain outside the check.

### Advisory byte division check on compiler-produced MLIR

The owner approved this pilot in [#2056](https://github.com/flooooooooooow/flow/issues/2056).
The accepted function has the signature `quotient(x: u8, d: u8) -> u8`
and takes two unrestricted byte inputs. Its body can have a sequence of
early returns guarded by equality or inequality between an argument and
a decimal byte constant. Each return supplies a byte constant or the
unsigned quotient of two arguments.

The tool takes a private copy of the source and Stage A compiler and emits
typed MLIR in a fresh compiler environment. It accepts the complete module
only when the operations and their types are supported. Every branch must
have a forward destination. Every operand must be defined on all paths to
its use. The checker follows the resulting graph for all 65,536 pairs and
requires every division to be reached by at least one pair.
For example, an early return when `d == 0` protects the division. An
early return when `x == 0` leaves a reachable zero divisor at `x=1, d=0`.

```text
./flow tool vs_division record quotient.flow > quotient.record
./flow tool vs_division replay quotient.flow < quotient.record
```

The record identifies the source bytes, emitted MLIR, compiler executable,
checker executable at its invocation path and assumptions. The trusted
launcher must supply the real checker path and keep that file unchanged
during the run. Replay reruns emission and checking.
A changed binary requires fresh evidence, even when built from the same
source. The result concerns reachable division by zero in the recognized
MLIR. The source restriction, compiler, checker and host remain trusted.

### Independent division certificate

The advisory division pilot can also emit a certificate for all division
sites in the same compiler-produced typed MLIR. The certificate lists
each site's instruction position, block, result, operands and visit
count. It binds the exact source, MLIR, compiler and verifier executable
bytes and states the input domain and division assumptions.

```text
checker=$(./flow tool --path vs_division_certificate)
./flow tool vs_division_certificate_generate quotient.flow "$checker" > division.cert
./flow tool vs_division_certificate quotient.flow < division.cert
./flow test-scripts vs_division_certificate
```

The verifier re-emits MLIR from the source snapshot. Its own parser
validates types, forward branches and dominance. It derives every
division site from the module and recomputes reachability and divisor
safety for all 65,536 pairs. It accepts only the complete canonical
record. A single guard on `d == 0` leaves 256 executions that return
without dividing and 65,280 visits to the guarded division. A guard on
`x == 0` is refuted at `x=1, d=0`.

The producer can be untrusted. The trusted base includes the verifier's
parser and evaluator, source restriction, Stage A MLIR emission, host,
and the launcher that supplies the verifier's real and stable executable
path. The claim is no reachable zero divisor in the supported typed MLIR.
Correctness of source lowering and the final linked executable require
separate evidence. The format is experimental and advisory.

### Candidate quotient contract on one linked symbol

`vs_quotient_executable` checks the exact
[quotient fixture](../../tests/scripts/fixtures/vs_quotient_executable/quotient.flow)
against an owner-reviewed advisory contract. For all 65,536 unsigned byte pairs,
the function returns zero when `d` is zero and `floor(x/d)` otherwise.
The owner approved this contract and its call assumptions on 2026-12-21.
The evidence records the contract as reviewed.

```text
./flow tool vs_quotient_executable record quotient.flow program > quotient.record
./flow tool vs_quotient_executable replay quotient.flow program < quotient.record
./flow test-scripts vs_quotient_executable
```

The combined verifier derives every `arith.divui` site from compiler-produced
MLIR and checks each reached divisor before observing the typed return value.
A repeated-subtraction oracle checks every typed return. The verifier then
checks the complete linked `_quotient` symbol against those typed results.
The admitted arm64 leaf tests `w1`, executes a 32-bit `UDIV` on the nonzero
branch, and returns an immediate byte on the zero branch. A64 `UDIV` itself
returns zero on division by zero. The typed division obligation still
requires a nonzero divisor.

Replay binds the source snapshot, typed MLIR, contract text and digest,
assumptions, compiler and verifier files, model version, symbol, and entire
Mach-O. A stale binary or a record missing a division site is rejected. A
replacement binary with refreshed identity still undergoes the behavior
check. The portable test refutes reversed division operands at `x=1, d=2`
and a wrong fallback at `x=0, d=0`. The wrong source guard reaches a typed
zero divisor at `x=1, d=0`.

The claim concerns the named callable symbol under the Apple arm64 ABI,
including zero-extended inputs in `w0` and `w1`, a valid return address,
a compatible loader and processor, and unchanged code bytes. Its trusted
base includes the source restriction, Stage A emitter, verifier and its
toolchain, host and launcher. The checker accepts a thin macOS Mach-O with
an explicit macOS build version and the declared link-edit segment ending
at EOF. Source-to-MLIR correctness, build provenance, the executable
entrypoint, foreign code, and production promotion remain outside the claim.

## Counted byte-array sum

`vs_loop` checks a fixed-length byte-array sum with an `i32` result.
At the start of iteration `i`, the accumulator must equal the sum of
elements at indices below `i`. Both values start at zero. The body adds
the zero-extended byte at index `i` and advances the index by one. The
checker requires the loop to visit exactly the declared array extent.
At extent four, a guard of `i <= 4` reaches the invalid load at index four.

```text
./flow tool vs_loop record sum.flow program > sum.record
./flow tool vs_loop replay sum.flow program < sum.record
./flow test-scripts vs_loop
```

The source check derives a loop summary from Flow's parsed, explicitly
typed declarations and statements. The linked check recognizes one scalar
arm64 instruction sequence and decodes its trip count. Any accepted
positive extent is at most 16, so the largest sum is 4,080 and the index
and accumulator fit in their declared types. Each linked iteration performs
one byte load and preserves the prefix-sum invariant; the trip count is a
termination bound. The native integration fixture records its compiler
flags and checks sample results separately.

The verified call assumes a valid pointer to at least the declared number
of initialized, readable bytes, stable throughout the call. The claim
covers the symbol under the existing Mach-O loader and arm64 assumptions.
The checker issues a counterexample for an out-of-bounds source loop and
rejects unrecognized instructions. It also checks the exact source and
executable identities on replay. General loop bodies, vectorized code,
concurrent mutation and allocation provenance remain open.
