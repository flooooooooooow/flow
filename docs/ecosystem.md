# Flow ecosystem

Choose a domain under Repositories, or search for a project, module or function.

<div id="flow-map"></div>

<a id="engineering-libraries"></a>

## Repositories by domain

Domain links open the [project directory](https://flow.quilio.dev/ecosystem/). Projects with private source link to their published guides. The [dependency diagram](https://github.com/flooooooooooow#dependencies) shows which simulation libraries build on each other.

<!-- domains -->

| Domain | Project | Purpose |
|---|---|---|
| [Audio and DSP](https://flow.quilio.dev/ecosystem/?domain=audio-and-dsp#projects) | [Flow Audio](https://flow.quilio.dev/audio/) | Process sound in real time and compare DSP benchmarks. |
| [Developer tools](https://flow.quilio.dev/ecosystem/?domain=developer-tools#projects) | [Flow Skills](https://github.com/flooooooooooow/flow-skills) | References and command-line tools for working on Flow with an AI coding assistant. |
| [Developer tools](https://flow.quilio.dev/ecosystem/?domain=developer-tools#projects) | [Homebrew](https://github.com/flooooooooooow/homebrew-flow) | Install and update Flow on macOS or Linux. |
| [Developer tools](https://flow.quilio.dev/ecosystem/?domain=developer-tools#projects) | [Organization Profile](https://github.com/flooooooooooow/.github) | Maintain the GitHub profile and the simulation dependency diagram. |
| [Developer tools](https://flow.quilio.dev/ecosystem/?domain=developer-tools#projects) | [TextMate Grammar](https://github.com/flooooooooooow/flow-textmate) | Syntax highlighting for editors that support TextMate grammars. |
| [Developer tools](https://flow.quilio.dev/ecosystem/?domain=developer-tools#projects) | [Tree-sitter Grammar](https://github.com/flooooooooooow/tree-sitter-flow) | Tree-sitter grammar for the Flow programming language. |
| [Graphics and UI](https://flow.quilio.dev/ecosystem/?domain=graphics-and-ui#projects) | [Doom in Flow](https://github.com/godofecht/doom-flow) | A port of the Doom engine to Flow. |
| [Graphics and UI](https://flow.quilio.dev/ecosystem/?domain=graphics-and-ui#projects) | [Drive UI](https://flow.quilio.dev/ecosystem/flow-drive-ui/) | Display vehicle telemetry and inspect powertrain behavior. |
| [Graphics and UI](https://flow.quilio.dev/ecosystem/?domain=graphics-and-ui#projects) | [EACP Bindings](https://github.com/flooooooooooow/flow-eacp) | Build windows with native widgets and embedded web views. |
| [Graphics and UI](https://flow.quilio.dev/ecosystem/?domain=graphics-and-ui#projects) | [Roadframe](https://flow.quilio.dev/ecosystem/flow-game-engine/) | Render procedural roads and landscapes with changing weather. |
| [Language](https://flow.quilio.dev/ecosystem/?domain=language#projects) | [Flow](https://github.com/flooooooooooow/flow) | Language reference, compiler and standard library. |
| [Language](https://flow.quilio.dev/ecosystem/?domain=language#projects) | [Flow Idioms](https://github.com/flooooooooooow/flow-idioms) | Worked programs for scoped effects, memory ownership and simulation. |
| [Language](https://flow.quilio.dev/ecosystem/?domain=language#projects) | [Standalone Compiler](https://github.com/flooooooooooow/flow-compiler) | Explore the standalone compiler and its test suite. |
| [Machine learning](https://flow.quilio.dev/ecosystem/?domain=machine-learning#projects) | [Flow Scikit](https://github.com/godofecht/flow-scikit) | Machine learning algorithms in Flow with a scikit-learn interface. |
| [Machine learning](https://flow.quilio.dev/ecosystem/?domain=machine-learning#projects) | [FlowRat](https://github.com/godofecht/flowrat) | Rat navigation and hippocampal dynamics in real time. |
| [Mathematics](https://flow.quilio.dev/ecosystem/?domain=mathematics#projects) | [Flow Numerics](https://flow.quilio.dev/docs/#packages/flow-numerics.md) | Solve ordinary and partial differential equations with numerical methods. |
| [Mathematics](https://flow.quilio.dev/ecosystem/?domain=mathematics#projects) | [Project Euler](https://github.com/godofecht/flow-euler) | Project Euler used as a compiler test suite. |
| [Simulation](https://flow.quilio.dev/ecosystem/?domain=simulation#projects) | [Flow Physics](https://flow.quilio.dev/ecosystem/flow-physics/) | Rigid bodies, contacts, joints, soft bodies, shell deformation and frame analysis in Flow. |
| [Simulation](https://flow.quilio.dev/ecosystem/?domain=simulation#projects) | [Herbie](https://github.com/flooooooooooow/herbie) | Vehicle and powertrain models for engineering research. |
| [Simulation](https://flow.quilio.dev/ecosystem/?domain=simulation#projects) | [Vehicle Simulation](https://flow.quilio.dev/ecosystem/flow-vehicle-sim/) | Vehicle dynamics, tires, powertrains, thermal models, aerodynamics and engine sound in Flow. |
| [Systems](https://flow.quilio.dev/ecosystem/?domain=systems#projects) | [Flow Kernel](https://github.com/flooooooooooow/flow-kernel) | Flow systems integration on a Tiny Core Linux base, with cgroups, perf and eBPF underneath. |

<!-- end domains -->

## Source and scope

The [standard library](library/stdlib-api.md) supplies the module and function index. The build reads Flow files in [runtime](https://github.com/flooooooooooow/flow/tree/main/lib/runtime) and [verification](https://github.com/flooooooooooow/flow/tree/main/lib/verify) alongside the [package registry](project/package-registry.md). The compiler and application branches link to selected entry points.

See [repository structure](project/repository-structure.md) for file placement and [the proof graph](third-party/proof-graph.md) for proof dependencies.
