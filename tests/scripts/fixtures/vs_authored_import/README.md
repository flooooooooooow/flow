# Private authored import composition replay

Supply a root containing two or three author-written Flow modules. The
separately approved `program.contract` names the entry basename and either
one sibling import or two consecutive sibling imports. Basenames have an
ASCII letter followed by up to 62 ASCII letters, digits or underscores
and `.flow`. The names and function symbols must be distinct within their
respective lists. Each module exports one named `u8 -> u8` function. An
importing module has exactly one quoted import and its terminal call must
name the export in the approved sibling. Both the source reader and the
compiler consume the complete staged source files.

The entry adds a decimal byte literal to its input and writes the result
to an explicit immutable `u8` local. The optional middle function does the
same with XOR. Each passes its local as the sole argument to the next
function. The leaf returns its input multiplied by a decimal byte
literal. Locals and returns keep the low eight bits. The canonical approval
binds the ordered basenames and an independent closed-form return
expression with decimal byte coefficients. Direct chains use an approved
XOR mask of zero. The source and approval may be checked independently of
any previously produced evidence.

The producer and checker snapshot the complete approved closure and record
every basename, byte count, digest, export, parameter and ordered import
edge. Each stages the snapshots under their approved basenames in a
fresh private directory. The Stage-A compiler runs from its sealed image
with that directory as its working directory and only the documented
emission settings and I/O paths in its environment. The checker
regenerates and byte-compares the complete typed MLIR and raw LLVM
artifacts from its own scratch. It binds the two artifacts, approval,
compiler, checker image, MLIR tools and flags in the receipt. The
intermediate MLIR-to-LLVM conversion is tool-provenance evidence. The
source, original typed MLIR and raw LLVM are independently evaluated.

Replay checks every function on all 256 byte inputs, including helper
inputs that a particular entry may never send. It compares the exact
call targets structurally, checks every call argument and return across
the three stages and checks the approved result for each entry input.
The direct and transitive fixtures require 1,280 function-input rows and
768 call-argument observations per stage. The private receipt uses four
bytes per row in entry-first function order and ascending input order.
Each row records the function index, input, terminal call argument
(zero for the leaf), and return. The checker consumes the record through
exact EOF.

A typed XOR change from 13 to 141 changes one bit in every middle call
argument. Its LLVM translation preserves every return because the leaf
multiplies by two. Both models detect the first altered argument at
`transform(next=0)`, with 13 expected and 141 observed. The integration
case also checks a fresh-digest substituted artifact, a wrong multiplier,
a same-signature call-target substitution, a stale receipt for a
whitespace-only dependency change, malformed or reordered evidence and
source imports outside the approved closure.

The claim ends at raw LLVM on the existing Linux x86-64 LLVM/MLIR 22
route. It relies on the caller-approved contract, the independent checker
and its models, the Flow lexer, the selected Stage-A compiler and MLIR
tools, the paths and libraries used by those tools, local SHA-256 tools,
Linux sealing and procfs, and a trusted host. During pathname compilation
the caller's source tree must be quiescent while it is snapshotted, and
same-user processes must leave the private staging directory quiescent.
The candidate producer is untrusted. This profile uses existing sibling
resolution and defines no public certificate, package resolver or
containment policy.

```text
./flow test-lang tests/lang/test_vs_authored_import.flow
./flow tool tests/mlir_commands/run.flow --only x86_authored_import
```
