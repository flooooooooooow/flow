# Private authored byte contract fixture

Supply one exported Flow function with one or two `u8` parameters and a `u8` result.
See `add_one_byte(value: u8)` in `renamed.flow` and
`byte_distance(left: u8, right: u8)` in `distance.flow`.
Choose the function and parameter names using an ASCII letter followed by
up to 62 ASCII letters, digits, or underscores. Flow keywords, the
entry-point name `main`, and the contract's reserved parameter name
`result` are excluded. Its body can
bind immutable `let name: u8 = expression` locals and then return an
expression. Two parameter names must be distinct. Terms include either parameter, previously declared locals, decimal byte
literals, grouping, and the binary operators `*`, `+`, `-`, `&`, `^`,
and `|`. They associate left to right at each precedence level. From
highest to lowest, the levels are multiplication, addition and
subtraction, AND, XOR, and OR. The source model checks each unreduced
term for signed 32-bit representability, and each local and the return
converts the value to a byte. The fixture caps expressions at 31 nodes
and its parser at depth 16, with up to eight locals.

The body may include up to eight `therefore left == right` assertions before
the return. Each operand is a parameter, an already declared byte local, or
a decimal byte literal. Assertions share the source model's 31-node cap.
See `proved.flow` for the existing proof syntax in an authored program.

The private `--binary-inventory` profile admits one import-free export with
two ordered byte parameters, up to eight immutable byte locals, up to eight
ordered equality claims at the point immediately before the return, and one
byte return. See `obligated_distance.flow` with `distance.contract`, and
`shifted_difference.flow` with its separate sidecar. The restricted binder
reads the checked, pre-erasure AST. Its inventory records both parameter
bindings, each expression in postorder, local and return roots, and each
claim's ordinal, byte spans, and operand bindings. Term rows tie each
operation to its program point, operands, and signed i32 definedness check.
Bindings and the return narrow modulo 256.

Replay requires the persisted inventory, fresh sealed-compiler inventory,
and independent token serialization to agree byte for byte through EOF
before discharging any claims. The existing binary checker then compares
each of the 65,536 ordered pairs at source, typed MLIR, raw LLVM, and the
named symbol in the exact rebuilt ELF. It models the full AL byte with
inputs in DIL and SIL. The fixture's native driver also checks every pair.
The test changes an erased claim while keeping MLIR, LLVM and ELF identical,
and reverses the subtraction operands to expose the counterexample at
`left=0 right=1`.

This profile depends on the approved sidecar, Flow's lexer and parser, the
restricted compiler binder, the independent replay models, the selected
compiler and backend tools, SHA-256, the Linux staging and sealing
assumptions, and the SysV argument and return mapping. Its evidence is
exhaustive over the admitted finite profile on Linux x86-64.

`composed.flow` exercises a second form with exactly two unary byte
exports in the same source. Define the helper first and end the entry
with one direct call to it. The argument must be a byte literal, the
entry parameter or an already defined byte local. The sidecar names the
entry parameter. Replay checks the helper for all 256 bytes at source,
typed MLIR and raw LLVM, then checks the call argument and composed
result for all 256 entry inputs. The receipt records both bodies'
assertions and IR obligations and the source call and argument spans.
The linked entry must satisfy the existing straight-line machine model.
This requires the build to inline or otherwise eliminate the call from
the entry. The helper's separately emitted machine code has no guarantee.

`guarded_byte.flow` exercises one unary entry that directly compares its
byte parameter with a byte literal and returns a byte literal on either
path. Both paths can contain the existing equality assertions, which replay
checks only when the path is taken. The single-line private sidecar uses
`ensures result == if value == 173 { 53 } else { 91 }`. Its receipt records
the complete admitted typed and LLVM CFG shapes, source assertion sequences,
and all 256 ordered path/result rows. The x86 model admits only the complete
18-byte shape with a DIL byte comparison, two immediate moves, an EAX
equality conditional move and a terminal return. Different compiler
instruction selections can be unsupported.

The optional `--guard-inventory` profile runs the same exact executable
replay on `guarded_byte.flow` and `renamed_guard.flow`. A strict bundled
compiler run inventories the selected export, typed byte equality, both
edge polarities, each ordered assertion at its path-local statement point,
and the two typed return sites from its actual pre-erasure AST. The replay
compares the stored inventory through EOF with both a fresh compiler
inventory and an independent serialization of its source model. The
return checker exercises one hit and 255 fallthrough inputs per subject,
comparing source, typed MLIR, raw LLVM, the separately approved postcondition
and the named x86 symbol in the exact linked ELF.

`therefore` obligations use the compiler's restricted byte binder after
the per-module typecheck. A false fallthrough assertion leaves typed MLIR,
raw LLVM and the ELF byte-identical and is refuted at `octet=0`. The
private receipt binds the complete inventory and the named symbol extent
as well as the existing artifact, settings and tool identities. The
compiler and source are snapshotted, the staged source directory must
remain quiescent, and the existing compiler, checker and executable
model assumptions apply.

`joined_byte.flow` assigns a value-producing conditional to an explicit
immutable `u8` local, then returns that byte plus a positive decimal byte
literal. There are one or two direct tests of the original byte parameter
against distinct decimal byte literals, with the second test in the first
`else` arm. The hit arms are byte literals. The final miss arm can also
use the original parameter. The corresponding sidecar wraps the same
conditional and addition in `ensures result == (…) % 256`. Replay checks
the full source construct against the pre-erasure AST and checks each
post-join `therefore` assertion for all 256 inputs.

The typed model checks the two arms, each `scf.yield`, the joined SSA value,
and the arithmetic after the join. The intermediate `cf` dialect is a
transient step in the trusted lowering pipeline. Independent replay checks
the typed `scf` input and the resulting raw LLVM. The raw LLVM model checks
the entire acyclic graph, each SSA operand's width and definition, both incoming
predecessors of each `phi`, and the return expression's use of the outer
`phi`. Replay evaluates the branch trace, joined value and return for
every input. A trace counterexample reports the source, typed and LLVM trace
identifiers. The native checker admits measured register-only equality
conditional-move leaves and checks every return of the exact named
symbol. Code generation outside that instruction profile is unsupported.
Version 8 receipts record the validated source, typed structure and raw
LLVM graph plus all 256 ordered path, join and result rows through EOF.

The private `--join-inventory` profile covers `joined_byte.flow` and the
one-predicate `renamed_join.flow`. The strict bundled compiler records the
actual pre-erasure AST's typed predicates, edge constraints, arm yields,
conditional merges, immutable binding, up to eight ordered post-join
equalities, and modular byte return. Each region yield records an `i32`
result type and the source span of its contributing value. The inner result
becomes the outer false-arm yield, and the outer result narrows to `u8`
when it initializes local slot 1. Region identities are lexical.
The checker independently serializes its source model and requires exact
equality through EOF with both the stored and freshly emitted inventories.
It then regenerates and compares the typed MLIR, raw LLVM and full ELF,
and checks the named extent and all 256 inputs per subject. The two tests
exercise paths in counts of 1, 1 and 254. The single test exercises counts
of 1 and 255. The replay evaluates each post-join claim at the merged value
for every input. A false claim can therefore refute an otherwise byte-identical
build. This profile inherits the staged-source, toolchain, and ABI assumptions
of the guard inventory. The transient `cf` step has no separate replay model.

Approve a separate sidecar with one line of the form
`ensures result == (expression) % 256`, followed by a newline. Use the
source parameter names (for example, `left` and `right`) and the same literals,
grouping, and operators. The sidecar computes
the least nonnegative residue modulo 256, including for subtraction.

Run from the repository root on Linux x86-64 with LLVM and MLIR 22 tools
(`clang`, `mlir-opt`, `mlir-translate`), GNU `ld`, `sha256sum`, and the
regular repository build prerequisites. Put the LLVM tools on `PATH` or
set `LLVM_PATH` to the directory containing the three executables.

```sh
fixtures=tests/scripts/fixtures/vs_executable_x86
compiler="$(./flow tool compiler/scripts/flowc_host.flow)"
checker="$(./flow tool --path "$fixtures/contract.flow")"
producer="$(./flow tool --path "$fixtures/contract_producer.flow")"
scratch="$(mktemp -d)"

for name in increment add_two affine square staged renamed proved distance composed guarded_byte joined_byte; do
  "$producer" "$fixtures/$name.flow" "$fixtures/$name.contract" \
    "$compiler" "$checker" "$scratch/$name" &&
  "$checker" "$fixtures/$name.flow" "$fixtures/$name.contract" \
    "$compiler" "$scratch/$name" &&
  "$scratch/$name/program" || break
done

for name in guarded_byte renamed_guard; do
  "$producer" "$fixtures/$name.flow" "$fixtures/$name.contract" \
    "$compiler" "$checker" "$scratch/$name-inventory" --guard-inventory &&
  "$checker" "$fixtures/$name.flow" "$fixtures/$name.contract" \
    "$compiler" "$scratch/$name-inventory" --guard-inventory || break
done

for name in joined_byte renamed_join; do
  "$producer" "$fixtures/$name.flow" "$fixtures/$name.contract" \
    "$compiler" "$checker" "$scratch/$name-inventory" --join-inventory &&
  "$checker" "$fixtures/$name.flow" "$fixtures/$name.contract" \
    "$compiler" "$scratch/$name-inventory" --join-inventory &&
  "$scratch/$name-inventory/program" || break
done

for name in obligated_distance shifted_difference; do
  spec="$name"
  if [ "$name" = obligated_distance ]; then spec=distance; fi
  "$producer" "$fixtures/$name.flow" "$fixtures/$spec.contract" \
    "$compiler" "$checker" "$scratch/$name-inventory" --binary-inventory &&
  "$checker" "$fixtures/$name.flow" "$fixtures/$spec.contract" \
    "$compiler" "$scratch/$name-inventory" --binary-inventory &&
  "$scratch/$name-inventory/program" || break
done
```

The producer writes `program.mlir`, `program.ll`, `program`, and `receipt` in a new
evidence directory. The inventory modes also write `typed-obligations`.
The receipt is a candidate claim. The replay caller
chooses the source, approved sidecar, compiler and local toolchain
independently. Replay re-emits strict typed MLIR from the supplied source,
translates it to raw LLVM, and compiles a sealed snapshot of that fresh LLVM
for the static ELF with the sidecar-specific driver. It checks the recorded
digests and requires all three artifacts to match byte for byte. The
receipt records the ordered source parameter names and exported symbol, and the typed
IR, raw LLVM, driver, and linked-symbol lookup all use that exported name.

Replay checks the complete typed SSA module, the complete raw LLVM module,
and the entire linked symbol. The typed and LLVM models cover `i32`
constants and arithmetic, `i8`-to-`i32` zero extension and `i32`-to-`i8`
truncation. The LLVM reader also handles signed decimal immediates in the
width the translator prints after constant folding. It admits flag-free
arithmetic and casts in a single block. For example, `staged.flow` needs
plain `trunc` at `x = 2`, where the first local keeps the low byte of 260.
`trunc nuw` is unsupported because it would produce poison there. The test
compares a flagged variant whose object bytes match the plain truncation
variant. [LLVM Language Reference](https://releases.llvm.org/22.1.0/docs/LangRef.html#trunc-to-instruction)

The executable model follows the low bytes of caller-saved registers through supported
straight-line LEA, move, integer arithmetic, bitwise and shift instructions
and a terminal RET. Shifts in this model are instruction selections for
other source operators such as multiplication. Every operand must be
determined by a known input byte, an immediate, or a preceding instruction.
System V provides the first and second input bytes in DIL and SIL respectively.
SIL remains unknown for a one-argument call.
Unsupported source, IR, or machine shapes, including memory operands and
control transfers before RET, fail closed.

Replay independently checks all source, typed, LLVM and machine return
values against the sidecar and verifies the receipt's complete ordered
obligations. Unary replay covers 256 inputs. Binary replay covers all 65,536
ordered pairs from `(0, 0)` through `(255, 255)`. It also compares every admitted assertion against a fresh
compiler parse before proof erasure, then checks each assertion at its
source point for the same complete domain. The receipt binds the ordered assertion
and operand spans and their local declaration positions to the exact
source and exported function. This checks source assertions alongside the
separate linked return claim. The compiler erases assertions, so they
make no claim about the existence of corresponding native locals.
Exit 0 means all supported obligations hold, exit 1 gives a
counterexample, and exit 2 reports unsupported or mismatched evidence.
Straight-line unary receipts retain the text-only version 5 format. Version 6 binary
receipts have a bounded text preamble followed by precisely 196,608 bytes.
Each three-byte row records the first input, second input and expected result
in lexicographic order. Guarded unary receipts use text-only version 7 and
record the selected source path and expected result for every input.
Replay checks every row and EOF.

Run the produced drivers separately after successful replay for the native
smoke observation. The proof applies to a direct System V byte call of
the decoded leaf under the recorded loader, code stability and return
assumptions. It trusts the local checker, selected compiler and backend
tools, their stable paths, libraries and host, the understood source and
typed and LLVM fragments, and the caller's sidecar approval.

The proof covers the admitted bounded return-value profile. Calls outside
the two-function form, imports, mutation, memory, effects, other control
flow, general value-producing comparisons, shifts, division, `assume`,
proof methods and loop invariants are outside this profile and fail closed.
The admitted direct equality predicates compare the original byte parameter
with a byte literal. The C-versus-typed narrowing decision for comparisons
of promoted expressions and for shifts remains open in #2116.

```text
./flow tool tests/scripts/vs_executable_x86.flow --mlir
```
