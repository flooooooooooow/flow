# AhmedML run 1 source pin

This record pins one AhmedML comparison candidate for issue #1653. It does
not identify the inputs used by the Sofia showcase and does not establish a
reproduction.

## Immutable source

The files below are from the AhmedML Hugging Face dataset at revision
`02688c727cdb8dc8678e28abc6bbbb7e93c5fa15` (the `main` target recorded on
2026-11-29). The dataset card declares CC BY-SA 4.0. Attribute the dataset
and retain that licence when redistributing derived material.

| File | Pinned source | SHA-256 |
|---|---|---|
| Run 1 geometry | [ahmed_1.stl](https://huggingface.co/datasets/neashton/ahmedml/resolve/02688c727cdb8dc8678e28abc6bbbb7e93c5fa15/run_1/ahmed_1.stl) | `3c8a4d3c6959a94b2e2451204d77a0b41e4f5253e3f40926a2ffa461f3d9641f` |
| Geometry parameters | [geo_parameters_all.csv](https://huggingface.co/datasets/neashton/ahmedml/resolve/02688c727cdb8dc8678e28abc6bbbb7e93c5fa15/geo_parameters_all.csv) | `b4ebb961d4d78e797983684657a76c99cc2df25d60e6010db840e9b7a9cbaf9a` |
| Constant reference area forces | [force_mom_all.csv](https://huggingface.co/datasets/neashton/ahmedml/resolve/02688c727cdb8dc8678e28abc6bbbb7e93c5fa15/force_mom_all.csv) | `4ea2da40e5003e60cb16300155092641dac16c8b4be82ddf44d87db5bd062ee6` |
| Geometry-specific reference area forces | [force_mom_varref_all.csv](https://huggingface.co/datasets/neashton/ahmedml/resolve/02688c727cdb8dc8678e28abc6bbbb7e93c5fa15/force_mom_varref_all.csv) | `5696347228924a8f59bdb0fb1aae85efb25db4f53f2eb298f860fab2a61f306e` |

## Run 1 values

The pinned parameter row identifies run 1 with a rear-slant angle of
`61.203893601097136` degrees. Its body length is `1187.9759519038075 mm`,
body height `253.38677354709418 mm`, and width `369.3386773547094 mm`.
The constant-reference-area force table gives `Cd=0.23848566658` and
`Cl=-0.094516081781`. The geometry-specific reference-area table gives
`Cd=0.2854115695` and `Cl=-0.1131136459`.

The rounded constant-area drag agrees with the showcase's cited AhmedML
reference value of `0.238`. Changing the reference-area convention changes
the run 1 coefficient materially. The normalization must therefore be
identified before a coefficient comparison is meaningful.

The AhmedML paper describes a geometry range of 10 to 60 degrees, while the
consolidated run 1 parameter row is 61.2039 degrees. The paper also describes
an approximately 15 to 20 million cell OpenFOAM v2212 SA-DDES study. The
Sofia showcase describes a 56 million cell wall-modelled LES case with 4 mm
near-body spacing. These are distinct reported configurations.

Sources: [AhmedML dataset card](https://huggingface.co/datasets/neashton/ahmedml/tree/02688c727cdb8dc8678e28abc6bbbb7e93c5fa15),
[AhmedML paper](https://arxiv.org/abs/2407.20801), and
[Sofia incompressible-flow showcase](https://sofia-showcase.fermioniq.com/use-cases/incompressible-flow/).

## Status for #1653

- [x] Pin the AhmedML run 1 geometry and the two published force normalizations.
- [x] Record file checksums, source revision, dataset licence, and observed metadata discrepancy.
- [ ] Establish whether this is the showcase's geometry and reference-area convention.
- [ ] Reconcile the paper's angle range with the consolidated run 1 metadata.
- [ ] Obtain the showcase's domain, boundary conditions, fluid inputs, and run record.
- [ ] Resolve the showcase page's 78 minute versus 3.6 hour runtime conflict.
- [ ] Implement and validate the target solver, then report drag statistics with uncertainty.
