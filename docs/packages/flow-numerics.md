# Flow Numerics

Flow Numerics is the external package for ODE and PDE numerics. It owns the
numerical algorithms, discretisations, time integrators, benchmark data and
examples that would otherwise grow inside the compiler repository. The
language and compiler keep the generic features those solvers need.

- Repository: <https://github.com/flooooooooooow/flow-numerics>
- Former name: `flow-ODE-PDE-Schnizz`, renamed on 2026-12-13.
- Status: migration in progress. The CPU regression suite is the current
  baseline; MLIR/GPU parity and independent reproduction of the published
  physical benchmarks are separate, unfinished milestones.

## What the package owns

The imported baseline contains the Sofia-class solver modules under `src/`:

| Module | Role |
|---|---|
| `sofia_domain` | Spatial domains, grids and boundary descriptions |
| `sofia_incompressible` | Incompressible flow model and pressure coupling |
| `sofia_ir` | Typed symbolic PDE expressions |
| `sofia_lattice_boltzmann` | D3Q19 lattice-Boltzmann solver |
| `sofia_plan` | Solver selection and execution plans |
| `sofia_shallow_water` | Shallow-water equations |
| `tracers` | Passive tracer transport |

`tests/consumer/` runs the regressions through a separate consumer project
that declares the package as a path dependency. `examples/science/sofia/`
holds the benchmark programs and their source pins. `docs/backlog.md` lists
what remains in that repository.

## What core Flow keeps

Core Flow keeps the generic language, compiler and runtime capabilities the
package depends on, plus minimal regressions for those capabilities. It does
not copy numerical kernels. The compiler work that connects a typed equation
model to these kernels is in
[direct equation lowering](../design/direct-equation-pde-lowering.md).

## Status and evidence

The package README records the exact Flow commits its modules were imported
from, including the forced-obstacle lattice-Boltzmann regression (PR #1811),
the 2D periodic scalar IR evaluator (PR #1839) and the f32 bounce-back check
(PR #1822). The original Flow license is retained in
`licenses/FLOW-SOURCE-LICENSE`.

A green CPU baseline, C-versus-MLIR parity and independent physical benchmark
evidence are distinct claims. The package's CI publishes the first. The other
two are open in its backlog.

## Package naming

The GitHub repository is now `flow-numerics`. The package manifest still
carries its original identifier and the `schnizz` path alias, because the
consumer tests import through that alias. Renaming the package identifier is
a change in that repository with its own regression run; it does not need a
change in Flow core.

## Related

- [Package registry](../project/package-registry.md)
- [Path-dependency consumer example](../../examples/packages/README.md)
- [Direct equation lowering](../design/direct-equation-pde-lowering.md)
- [Flow 3.0 preparation](../project/roadmap-3.0.md)
