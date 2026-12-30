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

## Typed obligations and static ELF replay

The private retained profile accepts the same loop with an optional
`therefore` at each of five fixed sites. Entry is before the three
initializers. Header is after initialization immediately before `while`.
Body is just inside the true edge before the accumulator write. Latch is
after the index write inside the loop. Exit is after the loop before return.
Each claim compares two operands with `==`, `<` or `<=`. Operands are
visible scalar slots or canonical decimal literals from 0 through 255,
including in i32 comparisons. Entry sees only the byte parameter and literals.
A claim may use the parameter or the signed i32 slots, with byte and
i32 slot operands kept in separate comparisons. A header-site claim is
checked at every modeled header visit, including the guard-false visit.
That convention belongs to this private replay profile. It uses existing
Flow proof syntax and ordinary proof erasure.

The strict bundled emitter records the AST-derived slots, widening,
initializers, signed guard, edges, ordered writes and their i32 operands,
latch progress, claims and return before erasure. Source locations are
zero-based half-open byte spans through the final token. The checker reads
the source tokens independently through EOF. Before evaluating any claims,
it requires byte equality among the persisted, freshly emitted and
independently serialized inventories. It then replays the ordered model
states and checks the prefix
`seed + scale * i * (2 * n - i + 1) / 2`, the bounds
`0 <= i <= bound <= 255`, the nonnegative rank `bound - i` and its unit
decrement on each backedge. The false guard identifies `i == bound`.
The returned prefix is at most 261375. The two retained fixtures cover
256 inputs, 32,640 body trips and 32,896 header visits each.

This version binds the inventory and both IR stages to a static
Linux x86-64 ELF rebuilt with the same compiler snapshot and identified
backend tools.
The receipt also binds the linker and clang identities, selected flags,
generated driver and sized named symbol. Replay compares the complete ELF
bytes before running the sealed fresh image. The driver calls the named
SysV `int32_t f(uint8_t)` once per byte and emits the 256 full-width return
values in input order. The checker compares them with the approved formula.
The native evidence is confined to those return observations. The ordered
loop and proof claims are checked at the source, typed cf and raw LLVM
layers.

The executable extension trusts the local clang, linker, their libraries
and flags, the generated driver, the Linux x86-64 process environment,
and a quiescent private working directory. The same source, compiler,
approved contract, checker and translator trust boundary applies.
The retained replay and focused language test use Linux memfd sealing.
The executable matrix case also requires native Linux x86-64 and LLVM 22.

```sh
./flow test-lang tests/lang/test_mlir_loop_obligations.flow
./flow tool tests/mlir_commands/run.flow --only x86_authored_loop_obligations
```
