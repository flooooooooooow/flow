# Model construction and stepping with dot calls

Status: proposed. This document requests a language design decision. It changes no compiler behavior.

## Problem

A `flow Pendulum` declaration currently exposes generated helper names such as `Pendulum_new()` and `Pendulum_step(&p, dt)`. These names put the compiler's naming convention into ordinary model code. Underscores remain useful within user identifiers; they do not need to serve as the visible separator between a model and its operations.

## Recommended surface

```flow-future
let mut p: Pendulum = Pendulum.new()
p.step(0.001)
```

`Pendulum.new()` denotes the generated constructor for the resolved flow model type. `p.step(dt)` denotes the generated step operation for the statically known model type of `p`. This proposal is limited to generated flow-model operations. It does not define a general method or extension-method system.

Construction uses the same state and parameter defaults as the current generated constructor. Stepping uses the same numerical integrator, mutation, child-model handling and effects as the current generated helper. It performs no implicit allocation. The receiver and `dt` are each evaluated once, in a specified order.

The recommended first implementation accepts a mutable local model lvalue as the receiver. It borrows its address for the duration of the call. An immutable value, a temporary or an ambiguous callable field is rejected with a diagnostic. Pointer receivers and nested field receivers can follow under separately specified rules. No pointer ownership or aliasing guarantee is implied by the punctuation.

## Alternatives to decide

| Surface | Benefit | Cost |
| --- | --- | --- |
| `Pendulum.new(); p.step(dt)` | Model-oriented call sites; ordinary dot navigation | Needs type/member resolution and an explicit mutable-receiver rule |
| `Pendulum.new(); Pendulum.step(&p, dt)` | Keeps mutation and receiver passing visible | Repeats the model name at every step |
| `Pendulum::new(); p.step(dt)` | Separates type operations from instance operations | Adds another separator to the public syntax |
| Existing helpers | Preserves existing grammar and call behavior | Exposes generated names in user code |

The first row is the recommendation. A reviewer must decide name lookup and receiver behavior before implementation. Replacing `_` mechanically with `.` is insufficient: identifiers containing underscores are ordinary names, and a dot already participates in member and qualified-name syntax.

## Resolution and compatibility

Resolve operations using the model declaration and compiler symbol identity. Do not split identifier strings on underscores. A model named `Spring_Mass` and an unrelated function named `Spring_Mass_step` must remain distinct declarations under the compiler's collision rules.

Existing `_new` and `_step` source calls continue to compile during migration. Existing exported symbols and C ABI names remain unchanged. Dot calls lower to the same generated operations, with the same argument types and effects. No release is allowed to silently reinterpret an existing valid member call.

The design review must settle collisions with model fields named `new` or `step`, imported models with identical short names, module qualification and generic models. The implementation must either preserve existing field calls or reject the new operation as ambiguous. It must never silently select a different callable.

Removing old spellings would require a later compatibility decision under the [stability policy](../../STABILITY.md). This proposal recommends additive syntax first. Formatters and documentation can prefer the new spelling after it ships; an automated migration must use resolved symbols.

## Implementation plan after approval

Inspect parsing and member-call resolution before selecting a lowering phase. The current generated helpers originate in `compiler/src/flow_blocks.flow`. Their generation precedes ordinary compilation, so the implementation must preserve model identity through expansion or record explicit generated-operation metadata.

Add the resolution and lowering path for the approved syntax. Preserve generated helper signatures, effects and ABI. Then update formatter, LSP completion, diagnostics and documentation. Regenerate bootstrap C only after compiler selftests pass, following the repository bootstrap workflow.

Do not expand this change into unrelated constructor syntax, dynamic dispatch, operator overloading or a general method framework.

## Acceptance evidence

- Old and new spellings produce the same initial state and the same state after repeated steps, for Euler and RK4 fixtures.
- Parameters, coupled state and nested models preserve their existing behavior.
- Receiver and argument side effects execute once in the defined order.
- Immutable receivers, unsupported temporaries, invalid arguments and ambiguous names fail with useful diagnostics.
- Models containing underscores, imported name collisions and fields named `new` or `step` exercise the agreed lookup rules.
- Both supported backend paths preserve behavior; unsupported experimental combinations fail explicitly.
- Exported C symbols and old-source compatibility fixtures remain unchanged.
- Formatter roundtrip, LSP fixtures, compiler selftest, bootstrap fixed point, C goldens and affected parity gates pass on the exact proposed commit.

## Decision requested

Approve one surface, its receiver mutation rule, collision behavior and compatibility window. Until then, examples should continue to use the shipped generated helpers.
