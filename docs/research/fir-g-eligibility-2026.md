# FIR-G eligibility for interaction-net conversion

This is the opt-in, read-only eligibility and conversion specification that
follows [interaction-nets-2026.md](interaction-nets-2026.md) and PR #1794.
It does not connect an interaction-net runtime to production `flowc`, and it
does not add Flow source syntax.

## Status

The report is implemented as `./flow tool fir_eligibility PROGRAM.flow`.
Default `flow fir-g` reports and exit codes are unchanged. `@rt_safe`
functions remain ineligible until execution-time and allocation bounds are
demonstrated.

Issue #1796 stays open until #1794 is merged and this slice is reviewed.

## Existing facts rather than SSA ownership

Classification uses the existing FIR-G graph (`tools/fir/lower.flow` and
`tools/fir/graph.flow`) after `fg_propagate_effects`. Effect bits, extern
flags and op codes are the source of effect, FFI and arithmetic facts.

The checker does not infer linear ownership from SSA use-def edges. A
value with a single use is not treated as uniquely owned. A non-constant
value with more than one use is rejected as ambiguous fan-out.

FIR-G graphify encodes a parameter read as `OP_LOAD` with
`aux >= AUX_PARAM_BASE` and no operand edges. Those ops are parameter
observations. They are classified separately from memory effects. Two such loads of the same parameter
count as ambiguous fan-out.

## Rejections

A candidate function is ineligible when any of the following hold:

| Code | Meaning |
| --- | --- |
| `side_effect` | IO, memory writes, allocation, GPU, or `OP_EFFECT` |
| `unknown_effect` | `EFF_UNKNOWN`, or a call whose callee is missing |
| `aliased_mutation` | A store or load through an address that is not an identified local `alloca` of this function, or more than one store |
| `ffi` | The function is extern, or it calls an extern function |
| `unsupported_arithmetic` | Any `BINOP` or `UNOP`, or an unclassified op. The Lafont reference reducer has no numeric agents |
| `escaped_lifetime` | A local `alloca` is returned |
| `ambiguous_fan_out` | A non-constant value is read more than once |
| `rt_safe` | The function is marked `@rt_safe` |

Positive and negative cases for each reason live in
`tests/lang/test_fir_eligibility.flow` and
`tests/fir_eligibility/fixtures/`.

## Conversion

If and only if a function has no rejections and its body is a wiring
projection (it returns one existing parameter and performs no other
computation), conversion is `wiring_projection`. The observable result is
that parameter's input value. The tool may construct a two-boundary net
joined at the principal ports and report construction time. There is no
redex in that net, and no claim is made that a numeric Flow program is
equivalent to a combinator gadget.

The eligibility tool does not convert arithmetic: the reducer has no numeric
agents, so it refuses. A separate opt-in tool, `./flow tool fir_net`, encodes
positive integers as Church numerals and translates a small addition and
multiplication subset. It is described in
[fir-g-net-translation-2026.md](fir-g-net-translation-2026.md).

## Commands

```
./flow test-lang tests/lang/test_fir_eligibility.flow
./flow test-lang tests/lang/test_interaction_nets.flow
./flow tool fir_eligibility tests/fir_eligibility/fixtures/id.flow --json
./flow tool interaction_nets
```

Preserve `./flow tool tests/fir/run.flow` as the default FIR-G CLI gate.
This tool is an additional opt-in report.

## Limits

The slice does not implement general graph isomorphism against C or MLIR
lowering of arbitrary programs, does not certify `@rt_safe` bounds, and
does not change production lowering. Differential evidence for the
supported case is that a wiring projection of parameter `k` must return
the k-th argument; the identity fixture is that case.
