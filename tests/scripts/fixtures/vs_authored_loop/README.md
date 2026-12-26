# Private authored scalar loop replay

Supply an import-free Flow export with one `u8` parameter and an explicit
`i32` result. The body widens the parameter to an immutable `i32` bound,
initializes an `i32` index to zero and an `i32` accumulator to a decimal
literal from 0 through 255, and runs one `while index < bound`. Each trip
adds `(bound - index) * scale` to the accumulator and advances the index
by one. The scale is a decimal literal from 1 through 8. The return reads
the accumulator. See [triangle.flow](triangle.flow) and
[weighted_total.flow](weighted_total.flow) for two author-chosen symbols,
parameters, local names and coefficients.

The caller independently supplies a `.contract` sidecar. Its single line
uses `ensures result == seed + scale * n * ( n + 1 ) / 2` with the actual
parameter name and approved integer literals. The checker requires the
canonical bytes, including the shown spaces and a final LF. It computes the
prefix using this closed form and compares it with concrete evaluation
of the independently read Flow source, typed MLIR and raw LLVM. The
compiler's strict emission must accept the exact source. The independent
source reader recognizes a closed grammar and consumes it through EOF,
using the existing Flow lexer. Only defined `u8` inputs are admitted.
All modeled intermediates are bounded, and `bound - index` decreases
on each taken iteration.

The IR readers consume the complete admitted printer shapes. The entry
initializes two distinct, nonescaping one-element `i32` stack locations.
Complete operand matching constrains every load and store to its correct
slot, every use to its dominating operand, the guard to the header, and
the backedge to the header. The exit returns the accumulator after the
first false guard. The private receipt binds exact source, approved
contract, symbol, parameter, strict settings, compiler, both translator
tools, flags, checker image, and both artifact snapshots. Replay produces
fresh byte-identical artifacts in a separate directory from the evidence.
It checks all 256 inputs, 32,640 body trips and 32,896 header visits,
including the last false guard of every input. Each ordered seven-byte
row records the input byte, the index byte, the guard bit and the
little-endian accumulator, through exact EOF.

The trust boundary includes the caller's approved contract, the checker
and its models, the Flow lexer and Stage-A compiler, the selected MLIR
tools and their stable local paths and libraries, SHA-256, Linux sealing,
the local `sha256sum` executable used for the two MLIR tool identities,
procfs and the local host. The producer is untrusted. Digests bind the
record to selected local artifacts and identities. The claim ends at
raw LLVM IR. General memory, other loops, optimizer promotion, public
certificates and machine-code claims are outside this profile.

Run the model controls and the complete MLIR matrix case on native Linux
x86-64 with LLVM/MLIR 22 available on `PATH` or through `LLVM_PATH`.

```sh
./flow test-lang tests/lang/test_vs_authored_scalar_loop.flow
./flow tool tests/mlir_commands/run.flow --only x86_authored_scalar_loop
```
