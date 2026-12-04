# Sofia-class scientific computing in Flow: initial native kernels

This directory contains an independent Flow-native implementation of
scientific-computing capabilities demonstrated by Fermioniq's Sofia. It uses
no source from their engine and has not reproduced the three published movies
or numerical results.

Sources and targets:
- [Sofia docs (public)](https://github.com/fermioniq/sofia-docs). They describe
  domains, fields, symbolic PDEs, discretisation, IR, time integrators and code generation.
- [Sofia published cases](https://fermioniq.github.io/sofia-showcase-page/).
  This page describes three numerical reference cases (8 October 2026).
- Existing Flow scientific syntax: `examples/evolution/heat_diffusion.flow`,
  `docs/language/physics-dsl.md`, and `lib/stdlib/dynamics/pde.flow`.

## Native kernels and their contracts

| Numerical component | Native Flow module | Self-check |
|---|---|---|
| Uniform grids, particle-domain and field descriptors, staggered coordinates | `lib/stdlib/science/sofia_domain.flow` | `tests/lang/test_sofia_domain.flow` |
| Conservative 2D shallow-water equations | `lib/stdlib/science/sofia_shallow_water.flow` | `tests/lang/test_sofia_shallow_water.flow` |
| Hydrostatic bed reconstruction, wet/dry states, reflecting walls and Manning friction | `lib/stdlib/science/sofia_shallow_water.flow` | `tests/lang/test_sofia_sw_lake_at_rest.flow`, `test_sofia_sw_dry_bed.flow`, `test_sofia_sw_manning_precision.flow` |
| Fused D3Q19 periodic pull-stream / BGK collision | `lib/stdlib/science/sofia_lattice_boltzmann.flow` | `tests/lang/test_sofia_lattice_boltzmann.flow` |
| Masked bounce-back, Smagorinsky relaxation and Guo forcing | `lib/stdlib/science/sofia_lattice_boltzmann.flow` | `tests/lang/test_sofia_taylor_green.flow` exercises the LES entry point with zero Smagorinsky coefficient, zero forcing and no obstacles; it does not validate the nonzero options |
| 3D periodic pressure-Poisson projection (Jacobi) | `lib/stdlib/science/sofia_incompressible.flow` | `tests/lang/test_sofia_incompressible.flow` |
| 3D periodic momentum advection/diffusion | `lib/stdlib/science/sofia_incompressible.flow` | `tests/lang/test_sofia_navier_stokes.flow` |

These are standalone numerical kernels with no Python, SymPy, NumPy, Warp,
Blender or external solver dependencies. All fields use contiguous caller-owned
`f64` arrays; distinct input and output buffers are required. CPU operation
is intended in this initial slice. The checked-in regression programs check
mass conservation, non-negative depths, lattice mass, and pressure-projection
divergence reduction. Run with:

```text
./flow run tests/lang/test_sofia_shallow_water.flow
./flow run tests/lang/test_sofia_lattice_boltzmann.flow
./flow run tests/lang/test_sofia_incompressible.flow
./flow run tests/lang/test_sofia_navier_stokes.flow
```

Run these contracts with `./flow test-lang` (or pass individual test paths).
Read the actual check results for the revision being evaluated. Numerical
smoke tests are not independent benchmark validation. The Taylor-Green test
checks short, small-grid kinetic-energy decay in `f64`. Its results leave the
published viscosity-error target in both precisions, long-run stability and
GPU performance untested.

## Relationship to Fermioniq's three reference cases

### Waal River / `free_surface`

The published case uses a 1700 × 340 grid at 50 m, discharge Q=10,165 m³/s,
7,000 passive tracers, and reference comparison to a validated rerun and
D-Flow FM. Flow provides both a flat-bed periodic Rusanov step and
`sofia_sw_step_with_bed`, with hydrostatic reconstruction, wet/dry handling,
reflecting perimeter walls and semi-implicit Manning friction. Lake-at-rest,
dry-front mass/non-negativity and shallow-water friction regressions exercise
synthetic cases. It does *not* supply the Waal's DEM/bathymetry, calibrated
inflow/outflow hydrograph, validated flood map or georeferenced tracers.
Closed reflecting walls cannot represent the requested river discharge.

To reproduce: validate bed/wet-dry/friction behavior under refinement, add
discharge boundaries, terrain ingestion and tracer advection, and compare
depth, velocity and flood extent with pinned source data and an independently
obtained reference at the stated resolution.

### Amsterdam Science Park / `lattice_boltzmann`

The published case uses D3Q19 LES on roughly 80 M cells, 2 m spacing,
3D BAG building heights, and an NVIDIA GH200, validated with Taylor-Green
viscosity within 0.5%, reported peak Mach 0.12 and mass drift 9e-5.
Flow supplies the periodic BGK conservation core and
`sofia_lbm_d3q19_les_step` with solid-mask bounce-back, Smagorinsky relaxation
and Guo forcing. Obstacle flow and turbulence still need validation. The
published case's inlet/outlet and wall model, multi-relaxation-time collision,
GH200 dispatch and 3D BAG import remain unimplemented. These affect numerical
accuracy and performance.

To reproduce: load obstacle masks at native physical coordinates, validate
nonzero LES/forcing and wall paths against channel/obstacle references, add
geospatial geometry and inlet/outlet conditions, qualify both precisions,
and establish GPU lowering, long-run mass/Mach and convergence gates.

### AhmedML aerodynamic body / `incompressible_flow`

The published case uses 56 M cells, 4 mm near-body resolution, wall-modelled
LES, a 61° AhmedML rear slant, and reported mean drag coefficient 0.231
versus reference 0.238. Flow supplies periodic momentum advection/diffusion
and a pressure-Poisson projection. The current implementation has no
AhmedML wall-modelled LES configuration, solid-body boundaries,
boundary-layer mesh grading or drag integration; the Poisson solver is a
small-grid Jacobi baseline.

To reproduce: implement wall-modelled LES, cut cells or immersed boundaries, scalable Poisson
multigrid, near-body mesh grading, traction/pressure drag integration,
and convergence studies with the AhmedML geometry and reference conditions.

## Experimental typed equation IR (Flow-only)

`lib/stdlib/science/sofia_ir.flow` is the first self-contained **library
builder API** for expressing PDEs as a typed, ordered operation DAG. It does
not add language syntax. The experimental API is intentionally kept separate
from `sofia_domain.flow` and should not be frozen until its staggered-grid and
solver-IR semantics are reviewed.

Supported nodes are a scalar field, explicitly dimensioned constants,
addition/subtraction/multiplication, centered first derivative, and a
three-point second derivative on a uniform 1D grid. The builder rejects
dimensionally inconsistent addition and any RHS whose units do not match
`field / time`. Each operation references earlier nodes only; all buffers
are caller-owned, and execution requires no Python or symbolic CAS.

The interpreter supports periodic and fixed Dirichlet ends, and explicit
Euler, midpoint (RK2), and classical RK4. Both the scheme and boundary
conditions are arguments to the simulation step. The builder permits a
single evolved scalar field; derivatives currently accept a direct field
node only. It does not yet implement field-to-field interpolation, mixed
derivatives, generic boundary stencils, spatially varying coefficients
inside derivative operators, implicit integrators, or GPU code generation.

`lib/stdlib/science/sofia_plan.flow` validates requests against the current
interpreter path and records its requirements: a uniform 1D grid, one
cell-centered scalar field, periodic or Dirichlet boundaries, second-order
stencils, one ghost layer, `f64`, and the CPU interpreter. The plan does not
execute the equation or emit backend code. Unsupported locations, precision,
and backends return explicit status codes. The API remains experimental.

Run the prototype and its physically meaningful tests:

```text
./flow run examples/science/sofia/symbolic_diffusion.flow
./flow run tests/lang/test_sofia_ir_diffusion.flow
./flow run tests/lang/test_sofia_ir_boundary_units.flow
./flow run tests/lang/test_sofia_plan.flow
```

The Fourier-mode regression compares Euler and RK4 against the exact
semi-discrete Fourier eigenvalue of the central-difference Laplacian. Separate
tests report numerical error, reject dimensionally invalid PDEs, and check a
linear steady Dirichlet solution.
All numerical methods still require a caller-selected stable timestep.

The lowering plan is the first separation between this high-level expression
graph and future execution backends. Later slices can add staggered locations,
nonuniform grids, higher-order discretizations, and backend lowering after
their semantics are specified. CPU interpreter correctness is not evidence of
the reference Sofia GPU performance.

## From this numerical core to a full Flow-native Sofia equivalent

The intended public library should own the entire computational path in Flow.
It should avoid Python dependencies and provide typed domains and coordinates (structured
and particle), symbolic fields and staggering, field algebra and
dimension/unit checking, discrete differential operators and
interpolation, explicit/implicit time integration, boundary-condition IR,
automatic differentiation/Jacobians, transformations, geometry/SDF, solver
composition, a non-Python staging/optimisation IR, MLIR/LLVM and GPU codegen,
runtime memory ownership and scheduling, deterministic output/checkpoint
formats, and scientific validation.

The domain/field descriptors and coordinate helpers form the foundation for a
symbolic field system. Memory and staggering are integer metadata. The current
API leaves unit/location compatibility and host/device transfers to the
caller. A typed Flow expression/solver IR and its semantic contracts remain
separate work under #1650.

Important semantic decisions: define discrete conservation and boundary
operators before syntax sugar; reject inconsistent locations/units; keep
solver state distinct from render state; force explicit tolerances, precision
and timestep constraints; attach
machine-readable conservation and convergence tests to each reference case.

### Acceptance gates

1. Flow source and every documented example compile under the checked-in
   self-hosted Flow compiler on Linux and macOS.
2. Small-grid conservation, manufactured-solution, grid-convergence,
   obstacle, turbulence and shock/dry-front tests pass.
3. GPU results agree with CPU within declared precision tolerances;
   float32/float64 trajectories are separately qualified.
4. All required upstream public input datasets, licences, provenance,
   runtime parameters and reproducible seeds are versioned or pinned.
5. The three complete reference geometries and regimes are independently
   validated against their published numerical checks, with plotted error
   history and hardware/resource measurements.
6. Only after numerical parity: reproduce the particle/streamline
   visualization, geospatial alignment, and movie export.

For the Sofia implementation details not published in the docs, this
project must use independently specified methods and disclose differences.
No claim of full Sofia API parity or GH200 benchmark reproduction should
be made from these initial kernels.
