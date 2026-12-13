# Direct equation systems: coupled PDE lowering

Status: draft design and bounded solver-selection reference. The proposed
syntax is not currently accepted by flowc. The owner requested the direct
equation capability; the precise grammar and lowering choices below are
proposals for review. They do not declare stable language semantics.

Related: FM-013 (equation/DAE/ODE/PDE selection) and FM-018 (PDE ownership),
the [symbolic derivative inventory](../project/idiom-modernization/FM-012-symbolic-derivative-inventory.md),
and the external [Flow Numerics package](https://github.com/flooooooooooow/flow-numerics).
Do not reintroduce the numerical library into core.

## North-star acceptance program

The mathematical body should be exactly these two equations (illustrative,
not executable syntax yet):

```text
∂ₜω = ν*(∂ₓ²(ω) + ∂ᵧ²(ω)) + ∂ₓ(ψ)*∂ᵧ(ω) - ∂ᵧ(ψ)*∂ₓ(ω)
∂ₓ²(ψ) + ∂ᵧ²(ψ) = -ω
```

The model additionally supplies a rectangular spatial domain, field
declarations, viscosity, grid size, initial vorticity, boundary conditions,
time interval, integration policy, tolerances, precision and target.
These are not inferable from the equations. For the initial periodic
implementation require a zero-mean vorticity and a zero-mean streamfunction
gauge. Velocity convention is (∂ᵧψ, -∂ₓψ).

## 1. Typed coupled equation lowering (core)

Introduce a bounded experimental equation declaration context; equality in
that context creates a residual rather than an assignment. Outside it, existing
syntax and semantics do not change. Reuse normal expression parsing for
arithmetic. Add explicit derivative nodes with axis/order/operand and
source ranges, rather than Unicode text substitution or special-casing
Navier–Stokes. Resolve Unicode identifiers and derivative tokens before
lowering; ensure formatter and LSP preserve source spans. Grammar for
the enclosing declaration and ASCII aliases needs review.

A typed graph must distinguish independent coordinates, constants,
differential fields, algebraic fields, residuals, boundary operators,
and initial conditions. Check units (ω: T^-1, ψ: L² T^-1, ν: L² T^-1).
Check that every term has the equation's dimension; reject unspecified
fields, incompatible domains, duplicate equations, missing initial or
boundary data, unsupported derivative orders, and ambiguous constraints.

For the first subset identify explicit first-time-derivative equations
and a linear constant-coefficient scalar Poisson constraint. Form a
dependency graph and topologically order constraint solves preceding
RHS evaluations. Reject unsupported cycles, nonlinear elliptic and
general DAE systems until dedicated solvers exist. Do not silently
reinterpret them as explicit equations.

Create a versioned backend-neutral plan with field layouts, typed
stencil/FFT operations, solve and RHS stages, residual tolerance,
time integration, scratch sizes and target capability requirements.
Use the same plan for both C and MLIR. Numerical kernels are supplied
by Flow Numerics; the compiler does not duplicate them. Use a package adapter
with explicit version/capabilities and checked buffer extents.

## 2. Poisson solver (Flow Numerics)

For a uniform rectangular periodic grid, select FFT when a compatible
implementation is available. For a five-point second-difference
discretisation the symbol is

    λ(k,l) = -4 sin²(πk/Nx)/dx² - 4 sin²(πl/Ny)/dy²
    ψhat(k,l) = -ωhat(k,l)/λ(k,l), (k,l) ≠ (0,0)

For a spectral discretisation use the corresponding continuous wave
number symbol instead. Do not mix the two without explicitly declaring
the discretisation. Reject incompatible nonzero mean above a declared
tolerance; set the potential's zero mode to zero for the declared gauge.
FFT inverse normalization must be tested. Report the physical-space
discrete residual in the same operator norm used for acceptance.

For rectangular Dirichlet grids, or periodic grids without an available
FFT implementation, implement geometric multigrid: consistent restriction,
prolongation, pre/post smoothing and coarse solve; preserve the nullspace
and boundary values at each level. Detect residual stagnation and iteration
limits. Nonconvergence is an explicit error and never counts as a
successful timestep.
Initially reject unsupported shapes and boundary combinations.

## 3. Automatic solver selection and coupled integration (core + Flow Numerics)

Select deterministically by typed equation class, grid/boundary facts,
numerical method and *target-specific* registered backend capability.
The companion standalone Flow tool implements the first selection table
and stage counts. It performs neither AST inference nor numerical execution. Run
`./flow tool tools/equation_plan/main.flow` to execute its checks.

For explicit RK4, solve the constraint using the current stage vorticity
at all four stages before evaluating the stage RHS. Reusing ψ from the
start of the step is incorrect. If the final state exposes ψ, solve it
again for the accepted final vorticity. Euler and midpoint RK2 require
one and two stage solves respectively. Treat the accepted step as atomic:
do not commit any field when a constraint solve fails or a stage is invalid.

Specify spatial advection discretisation explicitly (initial centred
difference reference; conservative alternatives need separate verification).
A timestep controller must account for both viscous and advective limits
and chosen integrator stability; do not treat a diffusion-only bound as
sufficient. Distinguish fixed-step rejection from adaptive-step retry
and record every selected method and numerical tolerance in provenance.

## 4. GPU lowering (core + Flow Numerics)

Lower local stencil and vector operations via the existing GPU kernel
pipeline. Use a target-capability registry for FFT/multigrid, reductions
and synchronization; an available GPU alone is not sufficient. FFT
requires staged butterflies/transposes or a declared library adapter.
Multigrid needs level-specific dispatch, boundary updates and reduction
for residuals. Reuse device buffers across stages and keep the time-step
dependency order; no per-cell host round-trips.

Require explicit target selection. If a necessary operation is not
available on that target, emit a named diagnostic; no silent CPU
fallback. A separate explicit fallback policy may be proposed later.
Document supported precisions and target combinations and prove
CPU/GPU numerical parity with precision-specific tolerances; do not
claim general GPU support merely because an RHS stencil compiles.

## Acceptance gates

- Parser roundtrip for the literal two equations, typed derivative AST,
  equality-vs-assignment separation, source diagnostics, units and
  unsupported cases. Different variable names and reordered equations
  must produce equivalent plans; malformed models must fail closed.
- Poisson manufactured mode: on [0,2π)² take ψ=sin(x)sin(y).
  For a five-point stencil take ω=-L_h ψ rather than the continuous 2ψ.
  Recover ψ up to the fixed gauge and verify the discrete residual.
  Test incompatible mean, zero source, rectangular unequal spacing,
  Dirichlet data, multigrid nonconvergence and FFT normalization.
- Taylor–Green decay: initialize ψ=A sin(x)sin(y), ω=2ψ in the
  continuous model. The nonlinear Jacobian cancels and amplitude is
  A(t)=A(0) exp(-2νt). For a semidiscrete oracle use ω=-λψ
  and exp(νλt) for the same discrete eigenmode. Test spatial refinement
  and fourth-order temporal refinement while keeping Poisson error
  below the temporal error. Also test a multi-mode initial condition
  against an independent small-grid reference to exercise advection
  and catch frozen-stage ψ.
- Test Euler/RK2/RK4 stage ordering and failure atomicity, deterministic
  plan selection, declared gauge, CFL rejection, unavailable GPU and
  wrong backend capability.
- Run C and MLIR from the same equation source and compare fields,
  residuals and invariants. Run actual GPU hardware parity before
  advertising GPU support; record hardware, precision and tolerances.
- Record independent numerical results in Flow Numerics and compiler fixture
  evidence in Flow. No generated bootstrap files in the source PR.
  Follow existing self-host, language, C and MLIR parity gates.

## Current slice and limits

The draft adds a Flow-native bounded reference for the deterministic
selection rule and counts of coupled RK stages with eight positive and
negative checks. It consumes pre-established facts rather than source syntax.
It deliberately does not claim parser, solver, compiler or GPU
implementation. The reference runs with
`./flow tool tools/equation_plan/main.flow`; all eight checks pass, as do the
repository page gates (wiki nav, links, doc examples, tool layout) for this
design page. The four implementation workstreams above stay open until
executable end-to-end evidence exists.
