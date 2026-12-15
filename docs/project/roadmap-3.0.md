# Flow 3.0 preparation

Status: planning page, updated 2026-12-13. Nothing on this page changes
accepted syntax. New syntax or semantics still needs an explicit owner
decision before implementation, recorded in [Questions](Questions.md).

Related: [ROADMAP.md](../../ROADMAP.md),
[Flow 3.0 feature request tracker](flow-3-0-feature-request-tracker.md),
[VISION.md](../../VISION.md) and the
[grammar cards](../vision/north-star.md).

## What 3.0 already contains

The four items on the ROADMAP 3.0 list shipped as libraries, attributes or
flags. What remains is consolidation: one readable surface per kind of
system, instead of several equivalent spellings that a reader has to
reconcile.

| 3.0 item | Shipped form | Evidence |
|---|---|---|
| Orchestration | `std.orchestrate` composition combinators | `lib/stdlib/orchestrate.flow`, [docs](../library/orchestrate.md), `tests/lang/test_orchestrate.flow` |
| Hardware synthesis and partitioning | `@hardware` validation, clock domains and CDC synchronisers | `lib/stdlib/hardware.flow`, `examples/hardware/blink.flow`, `tests/lang/test_hardware_cdc.flow` |
| Certified safety profiles | `--profile flight`, recursion rejection, `@max_iterations` | [safety profiles](../language/safety-profiles.md) |
| Distributed digital twins | Shared simulation and deployment code paths | `examples/evolution/digital_twin_lite.flow`, `examples/systems/distributed_digital_twins.flow` |

## Design rule

From the [tracker](flow-3-0-feature-request-tracker.md): 3.0 proposals
should increase compiler-visible semantic structure while reducing
user-visible plumbing. New syntax has to make a complex system easier to
read, verify, optimise or deploy. Shortening an existing library call is
not enough reason on its own.

## Candidate surfaces

These are the candidate surfaces. All five now carry a recorded decision.

| Candidate | Current form | What the surface would expose | Decision |
|---|---|---|---|
| `orchestrate` composition block | Concrete `seq_i32` / `fanout2_i32` library calls | Pipeline stages, fan-out and failure joins in one expression the compiler can analyse as a graph | Library first ([2026-10-07](Questions.md#2026-10-07-flow-30-structural-orchestration-algebra-syntax-or-library)); syntax decided later from real use |
| `deploy` partitions | Command-line target flags plus per-function attributes | Target, precision, memory profile and ownership per partition, visible to the type checker and both backends | Accepted for 3.0 on 2026-12-13 ([record](Questions.md#2026-12-13-flow-30-candidate-surfaces-accept-the-recommended-set)): target-capability data, then the partition grammar, then the checker. The four design choices were answered on 2026-12-14, the target table shipped in #1975, the parser accepts the block and the structural checker holds it to the table (parse-only until the lowering); the fact rules shipped; MLIR carries `flow.deploy` attributes and the C emitter accepts and marks the block. The per-partition C translation units stay open. Design: [deploy partitions](../design/deploy-partitions.md) |
| `profile` declaration | `--profile flight` on the command line | The certified safety profile of a partition as part of the source, so a build cannot silently drop it | Accepted on 2026-12-13 as `[build] profile` in `flow.toml`; per-partition profiles wait for `deploy` |
| `equation` systems | `flow` blocks for ODEs; hand-written stencils for PDEs | Coupled ODE/PDE residuals, fields, domains, solver policy and tolerances as one typed model | Accepted on 2026-12-13 at stage 0, in Flow Numerics; parser work stays out of 3.0. Draft: [direct equation lowering](../design/direct-equation-pde-lowering.md) |
| `twin` | Two programs kept in step by hand | One model with simulated and deployed targets and an explicit state-sync contract | Deferred to 3.1 on 2026-12-13; it reopens after `deploy` lands |

Two warnings from earlier proposals still apply. Overloading an existing
operator by operand type hides mistakes during inference, which is why
orchestration rejected `>>` for sequencing. And a design document is
evidence of intent, never evidence that the feature works.

## Decision packet (2026-12-13)

This section did the design work first, so each answer could be one word:
`accept`, `defer` or `decline`. The owner answered on 2026-12-13 and the
record sits in
[the archived 2026-12-13 entry](Questions.md#2026-12-13-flow-30-candidate-surfaces-accept-the-recommended-set).
The table keeps the proposal and the slice beside it, so a later reader can
see what was weighed and what still waits.

| Candidate | Proposal | Smallest real slice | Cost |
|---|---|---|---|
| `orchestrate` block | Hold the 2026-10-07 record. No 3.0 syntax. | A `Plan` value in `std.orchestrate`: a composition becomes a printable, testable graph | One library file and one test; no compiler change |
| `deploy` partitions | Accept for 3.0, after the target facts. | A target-capability table both backends read, then the partition grammar | A design document plus per-target capability data |
| `profile` declaration | Accept the manifest form. Defer the keyword. | `flow.toml` gains `[build] profile`; a conflicting `--profile` is an error | One CLI change, one CLI test, the profile page |
| `equation` systems | Accept stage 0 in the package. Keep parser work out of 3.0. | Typed residuals and derivative nodes as structs in Flow Numerics | Package work first, then a grammar review |
| `twin` | Defer to 3.1. | None | Revisit after `deploy` lands |

### Why `profile` is the one taken now

The behaviour already exists behind a flag. `FLOW_PROFILE=flight` and
`--profile=flight` switch on the heap-free and recursion checks, and
[safety profiles](../language/safety-profiles.md) already promises that
`flow.toml` can carry the profile "once project config is wired". Today a CI
job, a Makefile or a shell history entry carries the profile. A build from a
fresh clone then silently compiles without the certified checks, and nothing
in the tree records that the checks were meant to be on. The manifest fixes
that with no new syntax and no new semantics.

Two rules make the manifest safe to adopt:

- The command-line flag wins only when it agrees. A `--profile` that
  disagrees with the manifest is an error, because a silent override is the
  same silent drop in the other direction.
- The manifest sets the default for a whole package. Per-partition profiles
  wait for the `deploy` grammar, since a partition is the thing that would
  own one.

### Why `deploy` starts with the target table

A partition is a promise the type checker has to keep: this memory, this
precision, this ownership, this target. The checker can only keep it with
facts about each target, and today those facts sit in the C and MLIR
backends. Grammar before the facts would produce a block that parses and
proves nothing, which is the failure mode the design rule in the
[tracker](flow-3-0-feature-request-tracker.md) exists to prevent. The work
starts with a target-capability table that both backends read, then the
partition grammar, then the checker.

### Why `equation` stays in the package

The [direct equation design](../design/direct-equation-pde-lowering.md) needs
a versioned plan format, typed residuals and a solver adapter before a
parser can lower anything. Flow Numerics already holds the kernels and the
solver work. Stage 0 puts the typed graph there, proves it on the
Navier–Stokes acceptance program, and only then asks whether the grammar
earns its place in core.

### Why `twin` waits for `deploy` (deferred to 3.1)

A twin is a `deploy` partition next to a `simulate` partition plus a sync
clause. Two of its three parts are undecided, and the sync clause needs a
clock and a state encoding on both sides. Accepting it now would freeze the
shape of two later decisions.

## Preview programs

The programs below use `flow-future` fences, which the documentation
checker skips. They do not compile today, by design. Each one rewrites a
real example so the migration cost is visible.

### Orchestration block

Source example: `examples/concurrency/pipeline.flow`, which wires producer,
transform and consumer through channels by hand, and
`tests/lang/test_orchestrate.flow`, which calls the concrete combinators.

```flow-future
function analyse(samples: span<f32>) -> Report {
    return samples
        |> orchestrate {
            stage denoise  : moving_average(8)
            stage detect   : threshold(0.25)
            fanout {
                metrics: summarise,
                events : crossings,
            }
        }
}
```

The block form gives the compiler the whole graph, so branch order, failure
joins and (later) concurrency become properties of one construct. The
library form stays the implementation vehicle and the compatibility path.

### Deployment partition with a certified profile

Source examples: `examples/audio/rt_safe_callback.flow` uses
`@rt_safe` and `@lifetime(callback)` on individual functions;
`examples/hardware/blink.flow` describes a board by attributes and a
`flow` block.

```flow-future
deploy Pedalboard on "macos-arm64" {
    partition audio : profile realtime, precision f32 {
        heap none
        lifetime callback
        model LadderFilter
    }
}
```

Today the same contract is spread across attributes, a build flag and a
review checklist. A partition block makes the contract one thing to read,
diff and check.

### Coupled equation system

Source design: [direct equation lowering](../design/direct-equation-pde-lowering.md).
Today `examples/numerical/ode_solver.flow` writes the integrator loop and
the derivative by hand, and PDE programs outside core use Flow Numerics.

```flow-future
equation Channel {
    domain Ω  : rect(0 m .. 8 m, 0 m .. 4 m), periodic
    field  ω  : 1 / s
    field  ψ  : m^2 / s
    param  ν  : m^2 / s = 1.0e-5

    ∂ₜω = ν * (∂ₓ²ω + ∂ᵧ²ω) + ∂ₓψ * ∂ᵧω - ∂ᵧψ * ∂ₓω
    ∂ₓ²ψ + ∂ᵧ²ψ = -ω

    solve ψ with poisson(fft)
    integrate ω with rk4(dt: 1 ms, tolerance: 1e-6)
}
```

The numerical kernels stay in Flow Numerics. The compiler owns the typed
graph, the plan and the C/MLIR parity.

### Digital twin

Source example: `examples/evolution/digital_twin_lite.flow` runs the same
model in simulation and reports the deployment contract in prose.

```flow-future
twin Greenhouse {
    model Thermostat

    simulate on host {
        duration 24 h
    }

    deploy on "cortex-m4" {
        precision f32
        profile flight
    }

    sync state every 1 ms
}
```

## Example migration queue

Examples move only after the syntax decision for their construct lands.
Until then they keep the current, compiling form.

| Example | Current form | 3.0 candidate | Blocked by |
|---|---|---|---|
| `examples/concurrency/pipeline.flow` | Channels wired by hand | `orchestrate` block | Decision after library use |
| `examples/evolution/thermostat_evolves.flow` | `flow` block plus `every` | `deploy` partition | Partition grammar and lowering |
| `examples/audio/rt_safe_callback.flow` | `@rt_safe`, `@lifetime(callback)` | `profile` declaration | Profile declaration and checker |
| `examples/numerical/ode_solver.flow` | Hand-written Euler and RK4 | `equation` system | [Direct equation design](../design/direct-equation-pde-lowering.md) |
| `examples/evolution/digital_twin_lite.flow` | Two code paths plus prose | `twin` | Target matrix and sync semantics |
| `examples/hardware/blink.flow` | `@hardware` plus clock-domain helpers | `deploy` partition | Same as the thermostat row |
| `examples/circuits/chua.flow` | `flow` block with explicit derivative | `equation` system | DAE subset |

## Sequencing and gates

1. Record the decision in `Questions.md` before any parser change.
2. Land one surface per release. A second surface waits for the first to
   pass the full gate set.
3. Every surface needs parser, formatter, LSP and C/MLIR parity in the same
   pull request, plus a negative test that fails on the current syntax.
4. Migrate an example only after its construct is accepted, and keep the
   previous spelling working until the deprecation window closes.

## Proposing a feature

Use the [tracker](flow-3-0-feature-request-tracker.md) rules: a
`[Flow 3.0 Feature Request]` title, a stable `ROADMAP-SYNC` key, an explicit
statement of what changes in syntax, semantics, IR and backends, and a link
back to this page. A preview program is welcome in the proposal. It is not
evidence that the feature works.
