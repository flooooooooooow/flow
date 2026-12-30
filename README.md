<p align="center">
  <img src="docs/assets/flow-logo-with-text.png" alt="Flow" width="280">
</p>

<p align="center">
  A language for systems that evolve through time
</p>

<p align="center">
  <a href="https://flooooooooooow.github.io/flow/">Docs</a>
  ·
  <a href="docs/getting-started.md">Getting started</a>
  ·
  <a href="https://flooooooooooow.github.io/flow/#demos/overview.md">Galleries</a>
  ·
  <a href="docs/faq.md">FAQ</a>
  ·
  <a href="VISION.md">Vision</a>
  ·
  <a href="https://discord.gg/YK7VaHy24T">Discord</a>
  ·
  <a href="CONTRIBUTING.md">Contributing</a>
</p>

<p align="center">
  <a href="https://github.com/flooooooooooow/flow/actions/workflows/ci.yml"><img src="https://github.com/flooooooooooow/flow/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://flooooooooooow.github.io/flow/"><img src="https://img.shields.io/badge/docs-GitHub%20Pages-0A7EA4" alt="Docs"></a>
  <a href="https://github.com/flooooooooooow/flow/releases"><img src="https://img.shields.io/github/v/release/flooooooooooow/flow?include_prereleases&sort=semver" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-PolyForm%20Perimeter-1f6feb.svg" alt="License: PolyForm Perimeter"></a>
  <a href="https://discord.gg/YK7VaHy24T"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&logoColor=white" alt="Discord"></a>
</p>

<p align="center">
  <a href="docs/generated/repository-stats.json"><img src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Fflooooooooooow%2Fflow%2Fmain%2Fdocs%2Fgenerated%2Frepository-stats.json&query=%24.badges.loc&label=source&color=1f6feb" alt="Source lines"></a>
  <a href="lib/stdlib"><img src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Fflooooooooooow%2Fflow%2Fmain%2Fdocs%2Fgenerated%2Frepository-stats.json&query=%24.badges.stdlib&label=stdlib&color=8250df" alt="Standard library"></a>
  <a href="examples"><img src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Fflooooooooooow%2Fflow%2Fmain%2Fdocs%2Fgenerated%2Frepository-stats.json&query=%24.badges.examples&label=examples&color=8250df" alt="Examples"></a>
  <a href="tests"><img src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Fflooooooooooow%2Fflow%2Fmain%2Fdocs%2Fgenerated%2Frepository-stats.json&query=%24.badges.tests&label=tests&color=2da44e" alt="Tests"></a>
</p>

Flow is a statically typed, compiled systems language built around one idea: you describe how a system evolves through time, and that description is the program. The compiler, `flowc`, is written in Flow and produces portable C.

The core language is Stable. Algebraic effects, dynamics and control syntax, verification, advanced library domains and the other backends are Experimental, which means they can change in a minor release.

This is a separate project from Facebook's Flow, the JavaScript type checker.

| | |
|--|--|
| Version | 2.1.0 |
| Install | `brew tap flooooooooooow/flow && brew install flow` |
| Cost | Free to use for [your own programs](#license), which belong to you |
| License | [PolyForm Perimeter 1.0.0](LICENSE) from 2.0.0; [MIT](licenses/LICENSE-1.x-MIT) through 1.0.2 |
| Cite | [CITATION.cff](CITATION.cff) |

The compatibility promise is defined in [STABILITY.md](STABILITY.md). Linux x86-64 and macOS arm64 are the Tier-1 platforms; every published release is qualified from the exact tag before GitHub Release publication.

## Quickstart

[Install Flow](#installation), then save this as `hello.flow`:

```flow
function main() -> i32 {
    println("Hello, Flow!")
    return 0
}
```

```bash
flow run hello.flow
```

In a source checkout, type `./flow` instead of `flow`.

Next, read [Install and run Flow](docs/getting-started.md) or take [Flow in one hour](docs/tutorials/flow-in-one-hour.md). The [FAQ](docs/faq.md) answers common questions.

---

## Why Flow

Most languages are built around computation: sequences of instructions that transform inputs to outputs.

Flow is built around evolution. You describe how a system changes through time. That description is what runs.

An engineer working on a physical system today crosses Python for analysis, MATLAB for controller design, Simulink for block diagrams, C/C++ for deployment, Verilog for hardware, and vendor tools for the rest. Every handoff loses information. The mathematical model drifts from the deployed code.

Flow collapses those boundaries. The model is the program. The compiler understands units, sample rates, timing contracts, memory topology, and numeric precision as part of the type system, and emits portable C by default.

```flow
extern {
    function sin(x: f64) -> f64
}

flow Pendulum {
    state angle: f64 = 0.5
    state velocity: f64 = 0.0
    param damping: f64 = 0.3

    angle evolves as velocity
    velocity evolves as -9.81 * sin(angle) - damping * velocity
}

function main() -> i32 {
    let mut p: Pendulum = Pendulum_new()
    for step in 0..10000 {
        Pendulum_step(&p, 0.001)
    }
    printf("angle after 10 seconds: %.4f rad\n", p.angle)
    return 0
}
```

That is a complete program. The `flow` block is the model. The compiler generates `Pendulum_new` and `Pendulum_step` from it, and `main` runs 10 seconds of time. Steps use explicit Euler by default. Add `solver { dt 1 ms  method rk4 }` to the block for fourth-order Runge-Kutta.

Full thesis: [VISION.md](VISION.md). Vision mapped onto grammar: [docs/vision/north-star.md](docs/vision/north-star.md). Phase sequencing: [ROADMAP.md](ROADMAP.md).

---

## What you get

- A Stable systems-language core with a self-hosted `flowc` compiler and portable C backend.
- Dynamical systems, controllers, algebraic effects, autodiff, graphics and domain libraries available as shipped Experimental surfaces with explicit promotion boundaries.
- C backend by default; MLIR/JIT, CUDA and other specialised targets remain Experimental in 2.0.
- Games, morphogenesis, neurodynamics, and real-time DSP as ordinary examples under `examples/`.

---

## Installation

### Homebrew

```bash
brew tap flooooooooooow/flow
brew install flow
flow version
flow run examples/basics/hello_world.flow
```

Track `main` with `brew install --HEAD flow`. Formula: [`packaging/homebrew`](packaging/homebrew).

### From source

```bash
git clone https://github.com/flooooooooooow/flow.git
cd flow
./flow install --path
flow run examples/basics/hello_world.flow
```

You need Git and a C11 compiler such as Clang or GCC. The first command builds `flowc` from checked-in C, so it takes longer than later ones. The MLIR backend also needs `mlir-opt` and `mlir-translate` from LLVM.

`./flow install --path` links `flow` and `flow-lsp` into `~/.local/bin`. If that directory is missing from your PATH, the command prints the line to add.

Longer walkthrough: [Getting started](docs/getting-started.md).

New to programming: [Start here](docs/start-here.md) goes from an empty
terminal to a running simulation, and sets up an AI assistant to write Flow
with you.

### Working with an AI assistant

AI assistants may have outdated or incomplete knowledge of Flow's current
syntax and compiler behavior. Give them the versioned language reference and
verify generated examples with the actual compiler. Two resources help:

- [Working with AI on Flow](docs/AI_FLOW_HANDBOOK.md), the operating handbook.
- [flow-skills](https://github.com/flooooooooooow/flow-skills), a pack of
  skills, references, and command-line tools. `./install.sh` and your
  assistant knows the syntax, the compiler hosts, and how to verify its own
  work.

---

## Examples

Each GIF is a recording of the compiled program. Frames come from the real `gfx` backend.

| | | |
|:---:|:---:|:---:|
| **Games** |||
| ![Snake](docs/demos/games/snake.gif) | ![Asteroids](docs/demos/games/asteroids.gif) | ![Breakout](docs/demos/games/breakout.gif) |
| Snake | Asteroids | Breakout |
| ![Flappy](docs/demos/games/flappy.gif) | ![Invaders](docs/demos/games/invaders.gif) | ![Pong](docs/demos/games/pong.gif) |
| Flappy | Invaders | Pong |
| **Morphogenesis** |||
| ![Gray-Scott](docs/demos/morphogenesis/gray_scott.gif) | ![Turing spots](docs/demos/morphogenesis/turing_spots.gif) | ![Diffusion-limited aggregation](docs/demos/morphogenesis/dla.gif) |
| Gray-Scott | Turing spots | Diffusion-limited aggregation |
| ![L-system tree](docs/demos/morphogenesis/lsystem_tree.gif) | ![Slime mold](docs/demos/morphogenesis/slime_mold.gif) | ![Sandpile](docs/demos/morphogenesis/sandpile.gif) |
| L-system tree | Slime mold | Sandpile |
| **Neurons and networks** |||
| ![Hodgkin-Huxley](docs/demos/neuro/hodgkin_huxley.gif) | ![Izhikevich zoo](docs/demos/neuro/izhikevich_zoo.gif) | ![Balanced network](docs/demos/neuro/balanced_network.gif) |
| Hodgkin-Huxley | Izhikevich zoo | Balanced network |
| **Evolutionary biology** |||
| ![Lotka-Volterra](docs/demos/evoleco/lotka_volterra_gfx.gif) | ![Wright-Fisher](docs/demos/evoleco/wright_fisher.gif) | ![Red Queen](docs/demos/evoleco/red_queen.gif) |
| Lotka-Volterra | Wright-Fisher | Red Queen |
| ![Spatial SIR](docs/demos/evoleco/sir_spatial.gif) | ![Hawk-Dove](docs/demos/evoleco/hawk_dove.gif) | ![Rock-paper-scissors](docs/demos/evoleco/rock_paper_scissors.gif) |
| Spatial SIR | Hawk-Dove | Rock-paper-scissors |
| **Planet** |||
| ![Biomes](docs/demos/planet/planet_biomes.gif) | ![Tectonics](docs/demos/planet/planet_tectonics.gif) | ![Erosion](docs/demos/planet/planet_erosion.gif) |
| Biomes | Tectonics | Erosion |
| **Procedural generation** |||
| ![Wavefunction dungeon](docs/demos/procgen/wfc_dungeon.gif) | ![Voronoi sites](docs/demos/procgen/voronoi_sites.gif) | ![Heightmap fBm](docs/demos/procgen/heightmap_fbm.gif) |
| Wavefunction dungeon | Voronoi sites | Heightmap fBm |
| **3D** |||
| ![Voxel world](docs/demos/threed/voxel_world.gif) | ![FPS camera](docs/demos/threed/fps_camera.gif) | ![Physics 3D](docs/demos/threed/physics3d.gif) |
| Voxel world | FPS camera | Physics 3D |
| **Numerical and social** |||
| ![Adaptive FMM](docs/demos/numerical/fmm_adaptive.gif) | ![Voter model](docs/demos/social/voter_model.gif) | ![Majority rule](docs/demos/social/majority_rule.gif) |
| Adaptive FMM | Voter model | Majority rule |

```bash
flow gfx examples/games/tetris_gfx.flow
flow gfx examples/evolution/lorenz_gfx.flow
flow run examples/ml/models/mlp_xor.flow
flow gfx examples/morphogenesis/gray_scott.flow
flow gfx examples/neuro/hodgkin_huxley.flow
flow gfx examples/evoleco/lotka_volterra_gfx.flow
flow gfx examples/planet/planet_biomes.flow
flow gfx examples/procgen/wfc_dungeon.flow
flow gfx examples/threed/voxel_world.flow
```

| Domain | Gallery | Index |
|--------|---------|-------|
| Games (24) | [demos](docs/demos/games.md) | [`examples/games`](examples/games) |
| Morphogenesis | [demos](docs/demos/morphogenesis.md) | [`examples/morphogenesis`](examples/morphogenesis) |
| Neurons and networks | [demos](docs/demos/neuro.md) | [`examples/neuro`](examples/neuro) |
| Evolutionary biology | [demos](docs/demos/evoleco.md) | [`examples/evoleco`](examples/evoleco) |
| AI / ML training | [tutorials](docs/tutorials/game-ai.md) | [`examples/ai`](examples/ai), [`examples/ml`](examples/ml) |

Entrypoints by domain: [examples/README.md](examples/README.md).

---

## Language at a glance

### Core syntax

```flow-pseudocode
let x: i32 = 42              # Immutable
let mut counter: i32 = 0     # Mutable

function add(a: i32, b: i32) -> i32 {
    return a + b
}

struct Point { x: f32, y: f32 }

if x > 0 { ... } elif x < 0 { ... } else { ... }
while condition { ... }
for i in 0 to 10 { ... }
```

### Types

```flow-pseudocode
Primitives:  i32, i64, f32, f64, bool, string, void
Pointers:    ptr<T>, ptr<void>
Arrays:      array<T, N>
Generics:    function identity<T>(x: T) -> T
```

### Algebraic effects

```flow
effect Logger {
    log(msg: string) -> void
}

capability ConsoleLogger {
    effect Logger
    function log(msg: string) -> void {
        println(msg)
    }
}
```

Walkthrough: [docs/effects-showcase.md](docs/effects-showcase.md) · `examples/effects/showcase.flow`.

### Automatic differentiation

Forward-mode dual numbers and reverse helpers live in the stdlib (`lib/stdlib/autodiff.flow`). The XOR tourist demo trains via checked-in grad codegen in `examples/ml/models/mlp_xor.flow`. Compiler-integrated `loss.grad` is still on the roadmap.

### FFI

```flow
extern {
    function malloc(size: i64) -> ptr<void>
    function free(p: ptr<void>) -> void
}
```

---

## Documentation

| Resource | Description |
|----------|-------------|
| [Getting started](docs/getting-started.md) | Install, first program, basics |
| [FAQ](docs/faq.md) | Use, licence and contributing questions |
| [Language overview](docs/language/overview.md) | Features and design |
| [Language design](docs/language/language_design.md) | Idioms and why Flow favors fluid abstraction |
| [Language spec](docs/LANGUAGE_SPEC.md) | Full reference |
| [Effects showcase](docs/effects-showcase.md) | Algebraic effects end to end |
| [Examples index](examples/README.md) | Demos by domain |
| [Examples status](examples/STATUS.md) | Compile status of every example |
| [Vision](VISION.md) | Why Flow exists |
| [Roadmap](ROADMAP.md) | Near-term work |
| [Changelog](docs/project/CHANGELOG.md) | Version history |
| [Self-hosting](docs/project/self-hosting.md) | `flowc` in [`compiler/`](compiler/) |
| [Security](SECURITY.md) · [Conduct](CODE_OF_CONDUCT.md) · [Governance](GOVERNANCE.md) | Project policy |

Site: [flooooooooooow.github.io/flow](https://flooooooooooow.github.io/flow/)

---

## Project layout

| Path | Contents |
|------|----------|
| [`flow`](flow) | CLI entry point |
| [`compiler/`](compiler/) | `flowc`, the self-hosted compiler |
| [`lib/stdlib/`](lib/stdlib/) | Standard library |
| [`runtime/`](runtime/) | Native runtime (graphics, audio, recording) |
| [`examples/`](examples/) | Domain demos and verify corpus |
| [`tests/`](tests/) | Language and stdlib tests |
| [`apps/`](apps/) | Applications (`flowdb`, `flow-http`, …) |
| [`benchmarks/`](benchmarks/) | Microbenchmarks and harness |
| [`docs/`](docs/) | Spec, tutorials, demos, project docs |
| [`third_party/integrations/vscode/`](third_party/integrations/vscode/) | VS Code / Cursor extension |
| [`site/`](site/) | Wiki shell and site assets |

---

## Self-hosting status

The self-hosted compiler (`compiler/src/`, written in Flow) is the only C
compiler. `flow run`, `compile`, `test`, `gfx` and the other C commands all
use it. It compiles itself end to end: three
consecutive generation fixed-points are byte-identical, and a clean checkout
builds a working compiler using only cc.

The Python C backend is retired. On the repository corpus flowc matches it on
1037 of 1053 programs with `main()` and builds 6 that it could not
([report](compiler/corpus_parity/report.txt)). `FLOW_HOST=python` now stops
with an error. The MLIR backend is Flow too: `compiler/src/mlirgen.flow`
writes the MLIR text and shell scripts drive mlir-opt, mlir-translate and
clang, so `flow mlir`, `mlir-run` and `jit` run directly from flowc. The Python
compiler package `src/flow` is deleted. `flow python` still calls setuptools
to build the wheel. See
[docs/project/self-hosting.md](docs/project/self-hosting.md) and
[compiler/README.md](compiler/README.md).

---

## Build and develop

```bash
flow run <file>              # Compile and run with flowc
flow run <file> -- <args>    # Arguments after -- go to the program
flow compile <file>          # Compile only → build/
flow test                    # Test suite (strict by default)
flow test --strict --tier2   # + transpile / clang compile checks
flow fmt <file>              # Format
flow repl                    # Interactive mode
flow lsp                     # Language server (native, tools/lsp/main.flow; flow-lsp runs it too)
flow gfx <file>              # Compile and run with graphics
flow mlir <file>             # Emit MLIR (requires LLVM/MLIR tools)
```

`FLOWC_BIN=<path>` picks a flowc binary. `flow tool compiler/scripts/flowc_emit.flow IN.flow OUT.c` writes C only.

```bash
# Fuzz the compiler
flow tool tests/fuzz/run.flow --seconds 30

# Regenerate examples compile-status table
flow tool verify_examples
```

### Editor support

```bash
flow tool scripts/publish_vscode_extension.flow --install
# Or: cursor --install-extension quilio.flow-language
```

Extension source: `third_party/integrations/vscode/flow-language/`.

Other editor/tooling integrations:

- Vim / Neovim filetype, syntax and `flow lsp` bootstrap: `third_party/integrations/vim-flow/`
- Helix language-server configuration: `third_party/integrations/helix/`
- Zed integration handoff: `third_party/integrations/zed/`
- Tree-sitter grammar and highlight queries: `third_party/integrations/tree-sitter-flow/`
- Pygments lexer plugin: `third_party/integrations/pygments-flow/`

External recognition status and upstream acceptance criteria: [docs/project/ecosystem-recognition.md](docs/project/ecosystem-recognition.md).

### Python wheels from Flow

```bash
flow python mylib.flow --name mylib
pip install dist/mylib-*.whl
```

Details: [docs/python-target.md](docs/python-target.md).

### Compiler pipeline

```
Flow source → Parser → AST → C / MLIR / Metal → Clang / LLVM / shaders
```

---

## Project statistics

Counted from tracked files by CI so the numbers match the tree.

<!-- repo-stats:start -->
| Metric | Files / modules | Physical lines |
|---|---:|---:|
| **Tracked source** | 4,487 | 694,103 |
| **Flow language** | 3,754 | 493,704 |
| **Python compiler (`src/flow`)** | 0 | 0 |
| **Self-hosted compiler (`compiler/src`)** | 112 | 119,294 |
| **Standard library modules** | 131 | 44,588 |
| **Native runtime** | 49 | 10,175 |
| **Examples (excluding verify corpus)** | 463 | 117,143 |
| **Verify corpus** | 1,078 | 18,715 |
| **Tests (`.py` + `.flow`)** | 852 | 58,995 |
| **Application programs** | 8 | 1,537 |
| **Registry packages** | 19 | - |
| **Documentation pages** | 245 | 49,389 |

<details>
<summary>Tracked source by language</summary>

| Language | Files | Physical lines |
|---|---:|---:|
| Flow | 3,754 | 493,704 |
| C | 122 | 116,895 |
| HTML | 223 | 39,957 |
| C/C++ headers | 55 | 11,456 |
| JavaScript | 201 | 11,048 |
| C++ | 22 | 9,379 |
| Objective-C | 44 | 4,988 |
| CSS | 16 | 4,259 |
| Python | 35 | 1,351 |
| Rust | 10 | 606 |
| Objective-C++ | 1 | 327 |
| Shell | 4 | 133 |

</details>

*Generated by CI from tracked files at `c7040155f89c`. Proof documents: 1,080. [Raw JSON](docs/generated/repository-stats.json) · [Flow counter](scripts/tools/repo_stats/main.flow).*
<!-- repo-stats:end -->

---

## Contributing

People and their agents are welcome. Start with [Your first pull request](CONTRIBUTING.md#your-first-pull-request).

- **Your issues get priority.** After a merged pull request, issues you open are looked at ahead of others for 12 months. See the [issue order](GOVERNANCE.md#issue-priority-for-contributors).
- **One person decides.** Abhishek Shivakumar owns Flow and has the final say on every change. See [Governance](GOVERNANCE.md).
- **Terms apply.** You keep the copyright in your work and give the owner permission to use and relicense it. Read the [contributor terms](CONTRIBUTOR_TERMS.md) first.

Humans direct the design and agents write a lot of the code. See the [agentic loop](docs/project/agentic-loop.md) for how autonomous work moves through the repo, and the [repository structure contract](docs/project/repository-structure.md) for canonical ownership.

Priorities: [ROADMAP.md](ROADMAP.md) · [docs/NEXT.md](docs/NEXT.md).

---

## License

Version 2.0.0 and later use the
[PolyForm Perimeter License 1.0.0](LICENSE), with an added permission for the
programs you compile. The source is public and one use is reserved, so Flow is
source-available and does not meet the open source definition.

| You may | You may not |
|---|---|
| Use Flow for your own programs, at no charge, including at work | Provide a product that competes with Flow |
| Own, distribute and sell the programs you compile | Offer a modified Flow as a substitute language, compiler or toolchain |
| Fork, change and share Flow for any other purpose | |

Version 1.0.2 and earlier stay under the [MIT License](licenses/LICENSE-1.x-MIT).

The [FAQ](docs/faq.md#licence) has more detail.

Version 1.0.2 and all earlier versions remain available under the MIT License.
See [licenses/LICENSE-1.x-MIT](licenses/LICENSE-1.x-MIT).

For licensing inquiries, contact abhishek.shivakumar@gmail.com.

---

<p align="center">
  <img src="docs/assets/flow-mascot.png" alt="Flowy the Hedgehog, the Flow mascot" width="80">
  <br>
  <em>Made with care by humans and AI · mascot: <a href="docs/assets/mascot.md">Flowy the Hedgehog</a></em>
</p>
