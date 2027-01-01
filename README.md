<p align="center">
  <img src="docs/assets/flow-logo-with-text.png" alt="Flow" width="140">
</p>

<p align="center">
  A language for systems that evolve through time
</p>

<p align="center">
  <a href="https://flooooooooooow.github.io/flow/">Docs</a>
  ·
  <a href="https://flooooooooooow.github.io/flow/#getting-started.md">Install</a>
  ·
  <a href="https://flooooooooooow.github.io/flow/#language/README.md">Reference</a>
  ·
  <a href="https://flooooooooooow.github.io/flow/#ecosystem.md">Ecosystem</a>
  ·
  <a href="https://flooooooooooow.github.io/flow/#demos/overview.md">Galleries</a>
  ·
  <a href="https://flooooooooooow.github.io/flow/#project/CHANGELOG.md">Changelog</a>
  ·
  <a href="https://flooooooooooow.github.io/flow/#project/release-outlook.md">Roadmap</a>
  ·
  <a href="https://discord.gg/YK7VaHy24T">Discord</a>
  ·
  <a href="CONTRIBUTING.md">Contributing</a>
</p>

<p align="center">
  <a href="https://github.com/flooooooooooow/flow/actions/workflows/ci.yml"><img src="https://github.com/flooooooooooow/flow/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/flooooooooooow/flow/releases"><img src="https://img.shields.io/github/v/release/flooooooooooow/flow?include_prereleases&sort=semver" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-PolyForm%20Perimeter-1f6feb.svg" alt="License: PolyForm Perimeter"></a>
</p>

Flow is a statically typed, compiled systems language. You describe how a system evolves through time, and that description is the program. The compiler, `flowc`, is written in Flow and produces portable C.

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

The `flow` block is the model. The compiler generates `Pendulum_new` and `Pendulum_step` from it, and `main` runs 10 seconds of time. Steps use explicit Euler by default. Add `solver { dt 1 ms  method rk4 }` to the block for fourth-order Runge-Kutta.

| | |
|--|--|
| Version | 2.1.0 |
| Platforms | Linux x86-64 and macOS arm64 are Tier 1 |
| Stability | Stable core, Experimental extensions. See [STABILITY.md](STABILITY.md). |
| License | [PolyForm Perimeter 1.0.0](LICENSE). The programs you compile [belong to you](#license). |
| Cite | [CITATION.cff](CITATION.cff) |

This project is separate from Facebook's Flow, the JavaScript type checker.

## Installation

### Homebrew

```bash
brew tap flooooooooooow/flow
brew install flow
```

This installs the latest published release. `brew install --HEAD flow` builds `main`.

### From source

You need Git and a C11 compiler such as Clang or GCC.

```bash
git clone https://github.com/flooooooooooow/flow.git
cd flow
export PATH="$PWD:$PATH"
flow install --path
```

The first run of `flow` builds the compiler from checked-in C, so it takes longer than later ones. `install --path` links `flow` and `flow-lsp` into `~/.local/bin`. The MLIR backend also needs `mlir-opt` and `mlir-translate` from LLVM.

## Quickstart

Save this as `hello.flow`:

```flow
function main() -> i32 {
    println("Hello, Flow!")
    return 0
}
```

```bash
flow run hello.flow
```

Continue with [Getting started](docs/getting-started.md) or [Flow in one hour](docs/tutorials/flow-in-one-hour.md). If you are new to programming, [Start here](docs/start-here.md).

## Why Flow

Work on a physical system often crosses several tools: Python for analysis, MATLAB for controller design, Simulink for block diagrams, C or C++ for deployment. Each handoff loses information, and the model drifts from the deployed code.

In Flow the model is the program. The compiler checks [units](lib/stdlib/units_si.flow) in arithmetic, and a [signal type](lib/stdlib/rf.flow) can carry its sample rate. [VISION.md](VISION.md) gives the full thesis and [ROADMAP.md](ROADMAP.md) shows what is built and what is next.

## Features

| Area | What is there |
|---|---|
| Core language | Static types, structs, generics, [modules](docs/language/modules.md) and C interop |
| Compiler | Self-hosted `flowc` with portable C output |
| Dynamics | `flow` blocks with solvers, and a [control DSL](docs/language/dynamics-dsl.md) for linear systems |
| Effects | [Algebraic effects and capabilities](docs/effects-showcase.md) |
| Testing | Named `test` blocks, run by [`flow test`](docs/language/testing.md) |
| Standard library | Includes [HTTP and TLS](docs/library/http.md), JSON, graphics, audio and autodiff |
| Other targets | MLIR, [WebAssembly](docs/language/wasm.md), [eBPF](docs/language/bpf.md), [GPU](docs/gpu-host.md), [Python wheels](docs/python-target.md) |

The core language is Stable. Algebraic effects, dynamics and control syntax, verification, advanced library domains and the other backends are Experimental, which means they can change in a minor release.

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

### C interop

```flow
extern {
    function malloc(size: i64) -> ptr<void>
    function free(p: ptr<void>) -> void
}
```

## Examples

Games, simulations, neuron models, procedural generation and real-time DSP are written as ordinary programs under [`examples/`](examples/README.md).

```bash
flow run examples/ml/models/mlp_xor.flow
flow gfx examples/games/tetris_gfx.flow
flow gfx examples/evolution/lorenz_gfx.flow
```

Recordings of the compiled programs are in the [galleries](docs/demos/overview.md).

## Tools

```bash
flow run <file>       # Compile and run
flow compile <file>   # Compile to build/
flow test             # Run tests
flow fmt <file>       # Format
flow repl             # Interactive mode
flow lsp              # Language server
flow help             # Every command
```

Editor support is in [`third_party/integrations/`](third_party/integrations/) for VS Code, Cursor, Vim, Neovim, Helix and Zed, with a Tree-sitter grammar and a Pygments lexer.

AI assistants may know an older Flow. Give them the [AI handbook](docs/AI_FLOW_HANDBOOK.md) or [flow-skills](https://github.com/flooooooooooow/flow-skills), and check what they write with the compiler.

## Documentation

| Resource | Description |
|----------|-------------|
| [Getting started](docs/getting-started.md) | Install, first program, basics |
| [Language overview](docs/language/overview.md) | Features and design |
| [Language spec](docs/LANGUAGE_SPEC.md) | Full reference |
| [Standard library](docs/library/stdlib-api.md) | Modules and functions |
| [FAQ](docs/faq.md) | Use, licence and contributing questions |
| [Changelog](docs/project/CHANGELOG.md) | Version history |
| [Self-hosting](docs/project/self-hosting.md) | How `flowc` builds itself |
| [Security](SECURITY.md) · [Conduct](CODE_OF_CONDUCT.md) · [Governance](GOVERNANCE.md) | Project policy |

## Repository layout

| Path | Contents |
|------|----------|
| [`compiler/`](compiler/) | `flowc`, the self-hosted compiler |
| [`lib/stdlib/`](lib/stdlib/) | Standard library |
| [`runtime/`](runtime/) | Native runtime for graphics, audio and recording |
| [`examples/`](examples/) | Example programs and verify corpus |
| [`tests/`](tests/) | Language and library tests |
| [`apps/`](apps/) | Applications such as `flowdb` and `flow-http` |
| [`benchmarks/`](benchmarks/) | Benchmarks and harness |
| [`docs/`](docs/) | Specification, tutorials and project documents |

<details>
<summary>Repository statistics</summary>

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

</details>

## Contributing

People and their agents are welcome. Start with [Your first pull request](CONTRIBUTING.md#your-first-pull-request).

- **Your issues get priority.** After a merged pull request, issues you open are looked at ahead of others for 12 months. See the [issue order](GOVERNANCE.md#issue-priority-for-contributors).
- **One person decides.** Abhishek Shivakumar owns Flow and has the final say on every change. See [Governance](GOVERNANCE.md).
- **Terms apply.** You keep the copyright in your work and give the owner permission to use and relicense it. Read the [contributor terms](CONTRIBUTOR_TERMS.md) first.

Humans direct the design and agents write much of the code. The [agentic loop](docs/project/agentic-loop.md) describes how that work moves through the repository.

## License

Version 2.0.0 and later use the [PolyForm Perimeter License 1.0.0](LICENSE), with an added permission for the programs you compile. The source is public and one use is reserved, so Flow is source-available and does not meet the open source definition.

| You may | You may not |
|---|---|
| Use Flow for your own programs, at no charge, including at work | Provide a product that competes with Flow |
| Own, distribute and sell the programs you compile | Offer a modified Flow as a substitute language, compiler or toolchain |
| Fork, change and share Flow for any other purpose | |

Version 1.0.2 and earlier remain under the [MIT License](licenses/LICENSE-1.x-MIT). The [FAQ](docs/faq.md#licence) has more detail. For licensing inquiries, contact abhishek.shivakumar@gmail.com.
