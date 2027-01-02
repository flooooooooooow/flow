# Contribute to Flow

[Help without coding](https://flow.quilio.dev/help/). Try a lesson, run a browser check or draft a suggestion with Freebuff. For a code change, start with a small issue you can reproduce locally.

<nav class="reference-paths" aria-label="Contributor guides">
<a href="CONTRIBUTING.md"><strong>Your first pull request</strong><span>Claim an issue, build Flow and submit a regression test.</span></a>
<a href="checks.md"><strong>Checks by change</strong><span>Find the commands for the files you edited.</span></a>
<a href="repository-structure.md"><strong>Find the implementation</strong><span>Locate the compiler, runtime and library sources.</span></a>
<a href="release-outlook.md"><strong>Roadmap and stability</strong><span>Review release blockers and proposed work.</span></a>
</nav>

## Report a problem

[File a bug](https://github.com/flooooooooooow/flow/issues/new?template=bug_report.yml) with the smallest failing program, compiler revision, target and exact command. Include the expected result and the output you got. For a sensitive report, follow the [security policy](https://github.com/flooooooooooow/flow/blob/main/SECURITY.md).

[Propose a feature](https://github.com/flooooooooooow/flow/issues/new?template=feature_request.yml) with a concrete use case and the workaround you use today. Check [open design questions](Questions.md) first.

## Where to work

| Task | Start here | Check your work |
|---|---|---|
| Fix a compiler diagnostic | [Compiler development](../DEVELOPMENT.md) | [Language tests](checks.md#language-and-compiler) |
| Add a library function | [Ecosystem map](../ecosystem.md) | [API and completion checks](checks.md#standard-library) |
| Improve a tutorial | [Documentation maintenance](../wiki-strategy.md) | [Examples and links](checks.md#documentation-and-demos) |
| Change a command | [Tests in Flow](tests-in-flow.md) | [CLI fixtures](checks.md#cli-and-repository-tools) |
| Share a project | [Community projects](../community/projects.md) | [Submit a project](https://github.com/flooooooooooow/flow/issues/new?template=community-project.yml) |

## Review a patch

Check the issue against the [roadmap](../../ROADMAP.md). Reproduce the failure on the base revision, then run the same test on the proposed commit. Compare the diff with the [checks by change](checks.md) and flag generated files that lack a source change. See [standing decisions](standing-decisions.md) for merge responsibilities.

## Maintainer handbook

<details>
<summary>Development</summary>

- [Contributing](CONTRIBUTING.md)
- [Bootstrap regeneration](bootstrap-regeneration.md)
- [Self-Hosting](self-hosting.md)
- [Architecture](architecture-writeup.md)
- [Example Atlas](example-atlas.md)
- [Python in Flow](python-in-flow.md)
- [Tests in Flow](tests-in-flow.md)
- [Runtime in Flow](runtime-in-flow.md)

</details>

<details>
<summary>Performance</summary>

- [Benchmarks](benchmark-results.md)
- [Performance Scorecards](performance-scorecards.md)
- [Compile Profile](compile-profile.md)
- [Runtime Primitive Attribution](runtime-primitive-attribution.md)

</details>

<details>
<summary>Releases and packages</summary>

- [Changelog](CHANGELOG.md)
- [Moving from 2.1 to 3.0](migrating-to-3.0.md)
- [Release Process](RELEASING.md)
- [Release Qualification](release-qualification.md)
- [Package Registry](package-registry.md)
- [Maturity](maturity.md)

</details>

<details>
<summary>Coordination and review</summary>

- [Agentic Loop](agentic-loop.md)
- [Agent Trust Boundaries](agent-trust-boundaries.md)
- [AI Safety Architecture](../security/ai-safety-architecture.md)
- [Repository Structure](repository-structure.md)
- [Open Questions](Questions.md)
- [Issues Checklist](issues-checklist.md)

</details>

<details>
<summary>Modernization</summary>

- [Pattern Adoption](pattern-adoption.md)
- [Semantic Modernization Programme](idiom-modernization-program.md)
- [Modernization: Start Here](idiom-modernization/START-HERE.md)
- [Modernization: Feature Surfaces](idiom-modernization/FEATURE-SURFACES.md)
- [Modernization: Verification](idiom-modernization/VERIFICATION.md)
- [Modernization: Agent Evaluation](idiom-modernization/AGENT-EVAL.md)
- [Modernization: Evolution Syntax Inventory](idiom-modernization/FM-012-flow-evolution-inventory.md)
- [Modernization: Dynamics and Field Inventory](idiom-modernization/FM-012-dynamics-field-inventory.md)
- [Modernization: Symbolic Derivative Inventory](idiom-modernization/FM-012-symbolic-derivative-inventory.md)
- [Modernization: Algebraic DAE and MNA Inventory](idiom-modernization/FM-012-algebraic-dae-mna-inventory.md)

</details>

<details>
<summary>Design records</summary>

- [FIR-G](fir-g.md)
- [MLIR in Flow](../design/mlir-in-flow.md)
- [Denotational MLIR](../design/denotational-mlir.md)
- [Opaque symbol names](../design/symbol-obfuscation.md)
- [GPU layout algebra (CuTe research)](../design/gpu-cute-layout.md)
- [Representation Aware](../design/representation-aware.md)

</details>

<details>
<summary>Community integration</summary>

- [Ecosystem Recognition](ecosystem-recognition.md)
- [Linguist Registration](linguist.md)

</details>

<details>
<summary>Community & recognition</summary>

- [Rosetta Code](../community/rosetta-code.md)
- [Independent Tutorial Author Kit](../community/tutorial-author-kit.md)
- [Community Projects](../community/projects.md)
- [Launch and Outreach Kit](../community/launch-kit.md)

</details>

<details>
<summary>Documentation</summary>

- [Example status](example-status.md)
- [Documentation maintenance](../wiki-strategy.md)
- [Documentation work](../wiki-roadmap.md)
- [Language Roadmap](language-roadmap.md)

</details>

<details>
<summary>Research</summary>

- [Research Paper](../research/FLOW_RESEARCH_PAPER.md)
- [Turing Proof](../research/turing_proof.md)
- [Compiler Architecture](../research/flow_compiler_architecture/README.md)
- [Recognition-Indexed SSA](../research/recognition-ssa.md)
- [Schur Lattice Allpass](../research/schur_lattice_allpass/README.md)
- [Compiler Optimization Research](../research/compiler-optimization-2026.md)

</details>

<details>
<summary>Related guides</summary>

- [Working with AI on Flow](../AI_FLOW_HANDBOOK.md)
- [What's next](../NEXT.md)
- [Documentation maintenance](../wiki-strategy.md)
- [Verification tools](../third-party/README.md)

</details>
