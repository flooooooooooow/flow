# Biological simulation corpus audit

Scope: runnable programs in `examples/evoleco`, `examples/morphogenesis`, and
`examples/neuro`. The inventory contains 81 entrypoints: 25, 40, and 16 in
those directories. `pratibha2.flow` is the neuro entrypoint that loads external
inference assets. The remaining 80 programs draw a frame.

## Verification record

- `./flow record <program> --frames 1` ran the numerical checks and presented
  one headless frame for all 80 graphical programs.
- `./flow compile examples/neuro/pratibha2.flow` passed. Running its checkpoint
  inference requires model and input assets.
- RNG-backed graphical examples produced byte-identical first frames on two
  recorder runs with their in-source seeds.
- Current measurement, on main at 489a55044 (Apple M4 Max, 14 cores, 36 GiB,
  macOS; load average 8 to 11 during the runs), with
  `./flow tool compiler/scripts/mlir_vs_c.flow --only 'examples/(evoleco|morphogenesis|neuro)/' --jobs 4`
  (build limit 300 s, run limit 10 s):

  | Measure | Count of 81 |
  |---|---|
  | Built with the C backend | 81 |
  | Built with MLIR | 81 |
  | Same exit code and stdout | 81 (second run), 80 (first run) |
  | Differing stdout or exit code | 0 |
  | Timeout | 0 (second run), 1 (first run) |

  Nothing was nondeterministic. The first run reported one `run-timeout` (the
  MLIR program passed the 10 s run limit while the host was at load average 11)
  and the repeat on the same tree reported none, so the timeout is host load
  and not a defect. The per-program table of the first run was not saved, so
  the program is not named.
- Earlier measurements are superseded. The first run of this audit built 76 of
  81 with MLIR and matched C on 72. The five that did not build were
  `hamilton_rule`, `metapopulation`, `rock_paper_scissors`, `sir_spatial` and
  `spatial_pd` (status `mlir-slow`, the build passed 300 s). The #1866 and #1868
  emitter fixes removed that (see below). Four further entries were not
  `same`: `breeders_equation` (stdout differs at line 5), `bone_remodelling`
  (line 23), `reservoir` (line 17) and `flocking_patterns` (build timeout).
  The first three are resolved (#1871). `breeders_equation` differed because
  the C backend evaluated `selected[(rng_next() % n) as i32]` with three calls
  of `rng_next()`; a call in a checked index is now evaluated once. The other
  two differed in the last digits of residuals near 1e-14 and now print the
  word `roundoff` below their gate. `flocking_patterns` is host load (#1872).

## flocking_patterns MLIR build time (#1872)

The `flocking_patterns` timeout is host load. The program builds with MLIR and
runs the same as the C backend (`mlir_vs_c.flow --only
'examples/morphogenesis/flocking_patterns'`: status `same`). Its MLIR is 302 KB
and the lowered LLVM IR is 135 KB, which is ordinary for a 621 line program.

CPU time per stage, measured with `time` and `/usr/bin/time -p`:

| Stage | CPU |
|---|---|
| Emit (`flow flow-to-mlir`) | 0.05 s |
| Conversion pipeline (`mlir-opt`) | 0.2 s |
| LLVM IR (`mlir-translate --mlir-to-llvmir`) | 0.05 s |
| Object code (`clang -O2 -c` on the `.ll`) | 0.15 s |
| whole `flow compile --backend=mlir`, including the runtime link | 5.5 s |

The same build took 90 s of wall time on a host at load average 323, and one
run did not finish within six minutes. A gate that sets a wall-clock limit
reports `mlir-slow` on such a host. No stage has a cost that grows with the
program. `tests/scripts/mlir_flocking_patterns_size.flow` bounds the emitted
MLIR (1 MB) and the lowered LLVM IR (600 KB), so a real regression in emitted
size fails there.

## Fixed compiler gap: large global array initialiser in the MLIR backend

The five programs above each declare a global framebuffer
`let mut fb: array<u8, 786432> = [0, 0, 0, 0]` (512 x 512 x 3). They are the
only entrypoints in the corpus that do so. Seven others hold the framebuffer
as `ptr<u8>` and `calloc` it in `main`, and `wright_fisher` keeps a local
array. The source is valid and the C backend always built it.

The MLIR emitter used to write one `llvm.insertvalue` per array element, padding
included: about 117 bytes per element, a 102 MB `.mlir` for 786432 elements,
and an `mlir-translate` run that did not finish. Issue #1866 is fixed in
`compiler/src/mlirgen.flow`: only the elements the literal lists get an
`insertvalue`, and the `llvm.mlir.zero` base value holds the padding. The same
program now emits 2.5 KB of MLIR in under 2 s for either array length. PR #1868
removed the same per-element cost for zero-padded global array elements. The
regression test is `tests/scripts/mlir_global_array_zeroinit.flow`.

Re-measured after the fix with
`./flow tool compiler/scripts/mlir_vs_c.flow --only 'examples/evoleco/(hamilton_rule|metapopulation|rock_paper_scissors|sir_spatial|spatial_pd)'`:
all five build with MLIR and run with the same exit code and stdout as the C
backend.

The corpus gate `tests/scripts/biology_corpus.flow` runs the recorder, which
builds with the C backend, and all five pass.
- `multicompartment.flow` originally failed C compilation because a fixed
  global array was passed directly to a span parameter. PR #1797 changes the
  call sites to pass explicit slices.

## Evoleco

| Program | Current construct | Lowering or reason to retain |
|---|---|---|
| `allee_effect.flow` | `flow AlleePopulation` | `AlleePopulation_step`, RK4; extinction and carrying capacity gates pass |
| `bottleneck.flow` | Finite population generations | Wright-Fisher sampling and bottleneck sizes are discrete |
| `breeders_equation.flow` | One-generation quantitative genetics | Trait sampling and the breeder's recurrence are generation based |
| `clonal_interference.flow` | Competing clone populations | Mutation and fixation events are discrete stochastic updates |
| `competitive_lv.flow` | `flow CompetitiveLV` | `CompetitiveLV_step`, RK4; coexistence and exclusion gates pass |
| `fitness_landscape.flow` | NK landscape adaptive walk | The model is a discrete search over genotype neighbours |
| `hamilton_rule.flow` | `flow HamiltonMeanField` control | `HamiltonMeanField_step`, RK4; spatial lattice updates stay discrete |
| `hardy_weinberg.flow` | Random-mating generation map | Genotype frequencies are updated once per generation |
| `hawk_dove.flow` | `flow HawkDove` | `HawkDove_step`, RK4; ESS and invasion gates pass |
| `hitchhiking.flow` | Finite-population selective sweep | Allele counts and recombination are generation updates |
| `island_migration.flow` | Island population model | Migration and drift operate on finite demes by generation |
| `lotka_volterra_gfx.flow` | `flow LotkaVolterra`, `enum OrbitPreset` | `LotkaVolterra_step`; predator-prey first integral is checked; orbit presets are an enum with exhaustive matches (#1783) |
| `metapopulation.flow` | `flow Levins` | `Levins_step`, RK4; ODE equilibrium agrees with the seeded lattice |
| `moran_process.flow` | Moran birth-death process | Each transition replaces one individual |
| `mullers_ratchet.flow` | Finite asexual population | Mutation and click events are population updates |
| `mutation_selection.flow` | Mutation-selection generation map | Allele frequencies follow the discrete generation recurrence |
| `quasispecies.flow` | Mutation-selection matrix | The error threshold is a discrete-generation eigenvalue result |
| `red_queen.flow` | Matching-alleles generations | The source specifies discrete replicator updates per generation |
| `replicator_dynamics.flow` | `flow Replicator` | `Replicator_step`, RK4; rest points and simplex mass are gated |
| `rock_paper_scissors.flow` | Spatial and mixed-strategy updates | Spatial imitation and the displayed generation map remain discrete |
| `runaway_selection.flow` | Lande generation recursion | The source evaluates the one-generation quantitative-genetic map |
| `selection_locus.flow` | Viability selection generation map | Allele frequency is updated from genotype fitness once per generation |
| `sir_spatial.flow` | Spatial SIR lattice | Local infection and recovery events use the seeded grid update |
| `spatial_pd.flow` | `flow PDMeanField` control | `PDMeanField_step`, RK4; imitation on the spatial lattice stays discrete |
| `wright_fisher.flow` | Wright-Fisher generations | Finite-population sampling is the model's transition rule |

## Morphogenesis

| Program | Current construct | Lowering or reason to retain |
|---|---|---|
| `allen_cahn.flow` | `flow AllenCahnCell` | `AllenCahnCell_step`; local reaction-diffusion PDE |
| `ant_pheromone.flow` | Ant agents and pheromone grid | Stigmergic choices and deposits occur as discrete events |
| `belousov.flow` | `flow BzCell` | `BzCell_step`; two-field reaction-diffusion PDE |
| `bone_remodelling.flow` | `flow BarArea` | `BarArea_step`; adaptive area equation is declared as a flow |
| `branching_vessels.flow` | Space-colonization growth | Tip selection and branch insertion are discrete geometry updates |
| `brusselator.flow` | `flow BrusselatorCell` | `BrusselatorCell_step`; local reaction-diffusion PDE |
| `bz_3d_slice.flow` | `flow Bz3Cell` | `Bz3Cell_step`; three-dimensional reaction-diffusion field |
| `cahn_hilliard.flow` | `flow ChCell` | `ChCell_step`; conserved fourth-order field dynamics |
| `cell_sorting.flow` | Metropolis cell exchanges | Adhesion-driven swaps are discrete Monte Carlo transitions |
| `coral_ballistic.flow` | Ballistic deposition | Occupancy changes at deposition events |
| `crack_propagation.flow` | Random fuse lattice | Failure advances through discrete bond removals |
| `cyclic_ca.flow` | Cyclic cellular automaton | Each generation applies a local state transition |
| `dla.flow` | Diffusion-limited aggregation | Random walkers stick through discrete events |
| `eden_growth.flow` | Eden cluster growth | One boundary cell is added per growth event |
| `fitzhugh_waves.flow` | `flow FhnWaveCell` | `FhnWaveCell_step`; local excitable reaction-diffusion system |
| `flocking_patterns.flow` | Vicsek flocking map, `enum Preset` | Heading and position update synchronously per tick; the four presets are an enum with exhaustive matches for name, particle count and starting noise (#1783) |
| `gierer_meinhardt.flow` | `flow GMCell` | `GMCell_step`; two-field reaction-diffusion PDE |
| `gray_scott.flow` | `flow GrayScottCell` | `GrayScottCell_step`; two-field reaction-diffusion PDE |
| `heat_morph.flow` | `flow HeatCell` | `HeatCell_step`; nonlinear local diffusion equation |
| `hexagonal_ca.flow` | Hexagonal snowflake automaton | Crystal growth uses a discrete mass-budget rule |
| `kuramoto_sivashinsky.flow` | `flow KSCell` | `KSCell_step`; one-dimensional fourth-order PDE |
| `laplacian_growth.flow` | Dielectric-breakdown growth | A potential solve selects discrete growth events |
| `life_variants.flow` | Conway and related cellular automata | Synchronous B/S rules update cells by generation |
| `lsystem_plant.flow` | L-system rewrite and turtle walk | String grammar expansion creates discrete branches |
| `lsystem_tree.flow` | Projected L-system tree | Grammar expansion and branch geometry are discrete |
| `mycelium.flow` | `flow NutrientField` plus tip growth | `NutrientField_step` lowers the nutrient PDE; hypha branching stays event based |
| `phase_field_dendrite.flow` | `flow ThermalCell` | `ThermalCell_step`; temperature field and phase rate are coupled |
| `river_erosion.flow` | Stream-power height updates | D8 contributing area is a global drainage graph rebuilt between erosion steps |
| `sandpile.flow` | Abelian sandpile | Integer toppling conserves grains and propagates avalanches |
| `schelling_segregation.flow` | Schelling threshold model | Agents move when a local satisfaction threshold fails |
| `schnakenberg.flow` | `flow SchnakenbergCell` | `SchnakenbergCell_step`; two-field reaction-diffusion PDE |
| `slime_mold.flow` | Physarum agents and trail field | Agent routing and trail reinforcement are discrete updates |
| `somite_clock.flow` | `flow SomiteOsc` | `SomiteOsc_step`; oscillator phase uses an equation block |
| `swift_hohenberg.flow` | `flow ShCell` | `ShCell_step`; fourth-order pattern-forming PDE |
| `turing_hex_ca.flow` | Hexagonal activator-inhibitor automaton | Weighted neighbour sums are synchronous discrete generations |
| `turing_spots.flow` | `flow TuringCell` | `TuringCell_step`; local reaction-diffusion PDE |
| `turing_stripes.flow` | `flow StripeCell` | `StripeCell_step`; local reaction-diffusion PDE |
| `viscous_fingering.flow` | SOR pressure solve and front growth | The harmonic potential is solved globally before discrete perimeter growth |
| `voronoi_growth.flow` | Johnson-Mehl nucleation, `enum Regime`, `enum Preset` | Nucleation and cell capture occur at discrete events; regime and preset selectors are enums with exhaustive matches (#1783) |
| `wfc_growth.flow` | Wave function collapse | Constraint propagation and tile collapse are discrete decisions |

## Neuro

| Program | Current construct | Lowering or reason to retain |
|---|---|---|
| `balanced_network.flow` | `flow LIFNeuron` | `LIFNeuron_step`; membrane decay is an ODE, spike delivery is event based |
| `cable_equation.flow` | `flow Compartment` | `Compartment_step`; cable equation uses an explicit compartment chain |
| `cpg_gait.flow` | `flow Limb` | `Limb_step`; phase oscillator equation |
| `fitzhugh_nagumo.flow` | `flow FHN` | `FHN_step`; two-variable excitable ODE |
| `hodgkin_huxley.flow` | `flow HH` | `HH_step`; voltage and channel gates use RK4 |
| `hopfield.flow` | Hopfield sign updates | Asynchronous neuron flips follow the discrete energy rule |
| `izhikevich_zoo.flow` | `flow Izh` | `Izh_step`; continuous state equations with a discrete spike reset |
| `lif_fi_curve.flow` | `flow LIF` | `LIF_step`; membrane voltage equation |
| `morris_lecar.flow` | `flow ML` | `ML_step`; voltage and recovery equations |
| `multicompartment.flow` | `flow Soma`, `flow Dend` | `Soma_step` and `Dend_step`; cable-fit inputs use spans |
| `orientation_tuning.flow` | `flow V1Cell` | `V1Cell_step`; cell response equation |
| `pratibha2.flow` | Checkpoint inference program | Tensor inference uses supplied model assets, not a time-evolution equation |
| `reservoir.flow` | Echo-state recurrence | The network state advances by a discrete reservoir map |
| `ring_attractor.flow` | `flow RingUnit` | `RingUnit_step`; rate-unit equation |
| `stdp_window.flow` | `flow Traces` | `Traces_step`; trace decay is continuous, spike pairing remains event based |
| `wta_circuit.flow` | `flow WtaUnit` | `WtaUnit_step`; rate-unit equation |

## Remaining measurements

C-versus-MLIR runtime parity is now measured for all 81 entrypoints (see the
verification record). Remaining open work under #1783 is the per-domain
migration slices, allocation and timing measurements, and the standalone
repositories.

The gate proves compilation, numerical assertions, headless rendering, and
repeatability for seeded examples. The first memory profile exposed 20,801
copies in `competitive_lv`; after reusing its `CompetitiveLV` state across
integration steps, the same assertion-heavy recorder run reported 6 copies.
The other six migrated examples had zero heap allocations in the measured
recorder runs. Runtime timings were too coarse to support a speed claim, so no
runtime improvement is claimed. Broader timing distributions remain open work
under #1783.
