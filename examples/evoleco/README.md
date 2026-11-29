# examples/evoleco: evolutionary biology, running live

Twenty-five graphics programs about how populations change. Each one starts
from a known initial state (allele frequencies, a mixed strategy field, an
epidemic seed) and ends somewhere the theory predicts, with a measured
quantity gated against a closed form or a published number. They are
regression tests that happen to draw pictures, with the same evidence standard as
[`morphogenesis/`](../morphogenesis/README.md) and [`neuro/`](../neuro/README.md).
The [corpus audit](../../docs/project/biological-simulation-audit.md) records
each example's Flow lowering or retained update form.

This is the biology half of Flow's founding claim in [VISION.md](../../VISION.md):
a system that evolves through time is better written as a statement of how it
evolves than as a loop that steps it. Evolutionary biologists already think in
those terms (allele-frequency dynamics, replicator equations, coalescents);
here the equations *are* the program.

Recorded clips live in the
[evoleco gallery](../../docs/demos/evoleco.md).

## Population genetics

| Example | Model | What it proves |
|---|---|---|
| [`wright_fisher.flow`](wright_fisher.flow) | Wright-Fisher drift | Fixation time scales as 4 Ne; heterozygosity decays as (1 - 1/(2N))^t |
| [`hardy_weinberg.flow`](hardy_weinberg.flow) | Random mating | Genotype frequencies recover p^2 : 2pq : q^2 in one generation |
| [`selection_locus.flow`](selection_locus.flow) | Viability selection | Allele frequency follows the logistic closed form |
| [`mutation_selection.flow`](mutation_selection.flow) | Mutation-selection balance | Equilibrium p* = u/s for a deleterious allele |
| [`bottleneck.flow`](bottleneck.flow) | Census crash | Heterozygosity loss matches the product of (1 - 1/(2Nt)) |
| [`island_migration.flow`](island_migration.flow) | Wright island model | Fst settles near 1/(1 + 4 N m) |
| [`moran_process.flow`](moran_process.flow) | Moran birth-death | Neutral fixation probability is exactly 1/N |

## Evolutionary dynamics and games

| Example | Model | What it proves |
|---|---|---|
| [`fitness_landscape.flow`](fitness_landscape.flow) | NK rugged landscape | Adaptive walks reach a local peak; path length gated |
| [`quasispecies.flow`](quasispecies.flow) | Eigen quasispecies | Error threshold at u_c = ln(s)/(L-1) |
| [`hawk_dove.flow`](hawk_dove.flow) | Maynard Smith ESS (`flow HawkDove`, RK4) | `flowc` emits `HawkDove_step`; mixed ESS at V/C and invader assays pass |
| [`spatial_pd.flow`](spatial_pd.flow) | Spatial Prisoner's Dilemma (`flow PDMeanField`, RK4 control) | `flowc` emits `PDMeanField_step`; the lattice model stays discrete |
| [`rock_paper_scissors.flow`](rock_paper_scissors.flow) | Spatial RPS | Cyclic dominance; coexistence against mean-field extinction |
| [`replicator_dynamics.flow`](replicator_dynamics.flow) | Replicator equation (`flow Replicator`, RK4) | `flowc` emits `Replicator_step`; rest points and simplex mass are gated |

## Ecology (visual companions)

| Example | Model | What it proves |
|---|---|---|
| [`lotka_volterra_gfx.flow`](lotka_volterra_gfx.flow) | Predator-prey | First integral conserved; Volterra averages |
| [`sir_spatial.flow`](sir_spatial.flow) | Spatial SIR | Final size vs the final-size equation |

## Extended evolutionary genetics

| Example | Model | What it proves |
|---|---|---|
| [`mullers_ratchet.flow`](mullers_ratchet.flow) | Asexual deleterious load | Deterministic mean load U/s; Haigh-scale click rate |
| [`clonal_interference.flow`](clonal_interference.flow) | Competing beneficial clones | Fixation time ~ (2/s) ln N; weaker clone suppressed |
| [`hitchhiking.flow`](hitchhiking.flow) | Selective sweep | Diversity trough at the selected locus; flanks recover with rho |
| [`breeders_equation.flow`](breeders_equation.flow) | Quantitative genetics | Aggregate response R = h^2 S; realised h2 recovers h2 |
| [`allee_effect.flow`](allee_effect.flow) | Strong Allee threshold (`flow AlleePopulation`, RK4) | `flowc` emits `AlleePopulation_step`; below A extinct, above A approaches K |
| [`hamilton_rule.flow`](hamilton_rule.flow) | Spatial kin selection (`flow HamiltonMeanField`, RK4 control) | `flowc` emits `HamiltonMeanField_step`; seeded lattice gates test rB > C |
| [`red_queen.flow`](red_queen.flow) | Matching-alleles coevolution | Oscillations about 1/2; parasite tracks host |
| [`metapopulation.flow`](metapopulation.flow) | Levins occupancy (`flow Levins`, RK4) | `flowc` emits `Levins_step`; ODE and lattice match p* = 1 - e/c |
| [`competitive_lv.flow`](competitive_lv.flow) | Two-species competition (`flow CompetitiveLV`, RK4) | `flowc` emits `CompetitiveLV_step`; coexistence and competitive exclusion gates pass |
| [`runaway_selection.flow`](runaway_selection.flow) | Fisherian sexual selection | Strong preference escalates (z,y); weak a returns |

## Running them

```bash
./flow gfx examples/evoleco/wright_fisher.flow
./flow record examples/evoleco/wright_fisher.flow --frames 90 --gif docs/demos/evoleco/wright_fisher.gif
./flow tool record_demos --group evoleco
```

Every example labels itself on screen (title, parameters, live measurement).
Number keys switch presets, `R` reseeds, `P` pauses, Esc quits. Seeding is a
fixed LCG, so a preset replays identically.
