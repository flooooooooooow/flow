# Private authored import composition replay

Supply a root containing two or three author-written Flow modules. The
separately approved `program.contract` names the entry basename and either
one sibling import or two consecutive sibling imports. Basenames have an
ASCII letter followed by up to 62 ASCII letters, digits or underscores
and `.flow`. Basenames and function symbols must be distinct within their
respective lists. Each module exports one named `u8 -> u8` function. An
importing module has exactly one quoted import and its terminal call names
the export in the approved sibling. The checker reads each complete source
snapshot. The sealed compiler reads copies staged under the approved
basenames.

The entry adds a decimal byte literal to its input and writes the result
to an immutable `u8` local. The optional middle function does the same
with XOR. Each passes its local as the sole argument to the next function.
The leaf returns its input multiplied by a decimal byte literal. Locals
and returns keep the low eight bits. The canonical approval binds the
ordered basenames and an independent closed-form return expression with
decimal byte coefficients. Direct chains use an approved XOR mask of zero.

Each module can include ordered `therefore` assertions before its first
statement and, for an importing function, after the local binding. An
assertion compares two byte operands for equality. The operands may be
decimal byte literals, the parameter, or the local where it is in scope.
The sealed compiler typechecks separate parses of the modules, then
reparses their joined source for MLIR emission. Before proof erasure,
the inventory binder checks the joined AST's restricted fixture shapes,
resolves byte slots and sibling bindings, and bounds decimal literals.
These checks yield compiler-produced, fixture-specific typed obligations
with operands normalized to `u8` and total Boolean equality. The compiler
stages and closes both
outputs in private directories beside their destinations before publishing
the MLIR followed by the inventory. Publication requires the destination
directories to stay quiescent. If inventory publication fails, the compiler
restores the previous MLIR or removes the newly published file. If that
filesystem operation also fails, the compiler reports the failure and any
retained backup path.
Dependency-first records describe each
module's export, parameter and local slots, resolved import, and complete
ordered assertion sequence, including zero counts. Spans are half-open
byte offsets within the original module. Each equality records its
program point, resolved byte operands, Boolean result type, empty
hypotheses, and total definedness. This route is bounded to three modules,
4,096 total source bytes, eight assertions per module and 8,192 inventory
bytes. Replay compares the claimed, fresh compiler and independently
serialized source inventories through exact EOF before evaluating each
assertion at its program point for all 256 function inputs. A false
assertion reports the module, function, parameter value, source offset
and unequal operands. The fixture's five modules contain eight assertions
for a total of 2,048 assertion evaluations.

The producer and checker snapshot the full approved closure. Each stages
the snapshots under their approved basenames in a fresh private directory.
The sealed Stage-A compiler runs there with the documented emission
settings and I/O paths. The checker regenerates and byte-compares the
complete typed MLIR, raw LLVM and statically linked ELF. The receipt binds
every approved basename, byte count, digest, export, parameter and ordered
import edge. It also binds the approval, selected function span in the
ELF, complete typed obligation inventory, checker and compiler images,
LLVM tools and linker, flags, and the freestanding driver independently
generated from the approved return table.

Replay checks every function on all 256 byte inputs and compares every
terminal call target, argument and return at source, typed MLIR and raw
LLVM. The direct and transitive fixtures require 1,280 function-input
rows and 768 call-argument observations per stage. The receipt uses four
bytes per row in entry-first function order and ascending input order.
Each row records the function index, input, terminal call argument
(zero for the leaf), and return. The checker consumes the record through
exact EOF. It independently decodes and evaluates each named ELF entry
over all 256 byte inputs for 512 entry evaluations. The integration
test also executes both verified ELF drivers. LLVM's inlined entry is
admitted only when its instructions fit the existing low-byte register
model.

Changing the typed middle XOR from 13 to 141 alters every middle call
argument and leaves every return identical. Both IR models report
`transform next=0` with 13 expected and 141 observed. A separate linked
ELF mutant yields 239 for `dispatch value=0`, where 238 is expected.
Refreshing its executable digest still fails whole-file regeneration.
A change outside the named function fails the same comparison. Replacing a
tautology with a false assertion in the middle module keeps all three
compiled artifacts byte-identical and fails replay with a proof witness.
The integration test also covers the previous IR-only receipt, unsupported
instructions and profiles, stale sources and substituted call targets.
It refreshes the receipt digest for adversarial inventory edits to
exercise the byte comparison against the fresh compiler output. The
independent checker test supplies the same forged bytes in both positions
to exercise the source-model comparison.

The claim covers the named entry of an exact Linux x86-64 static ELF on
the hosted LLVM/MLIR 22 route. It relies on the caller-approved contract,
the checker and its models, the Flow lexer shared by the checker and the
compiler, the Stage-A parser and compiler, the selected LLVM/MLIR tools,
the paths and libraries used by those tools, GNU ld, local SHA-256 tools,
Linux sealing and procfs, and a trusted host. The caller's source tree must
be quiescent while it is snapshotted, and same-user processes must leave
the private staging directory quiescent. The producer is untrusted. This fixture uses existing
Flow byte semantics, sibling resolution, and SysV byte-call and return
assumptions.

```text
./flow test-lang tests/lang/test_vs_authored_import.flow tests/lang/test_mlir_bundle_obligations.flow
./flow tool tests/mlir_commands/run.flow --only x86_authored_import
```
