# Flow ecosystem

Explore Flow by domain. Pick a branch to see its libraries and tools, or search for a module, package or function. Lines show how the catalog is organized.

<div id="flow-map"></div>

## Engineering libraries

These libraries publish their own documentation. The [dependency diagram](https://github.com/flooooooooooow#dependencies) shows how vehicle simulation connects the physics layer to rendering and telemetry.

| Domain | Library | Scope |
|---|---|---|
| Audio and DSP | [Flow Audio](https://flow.quilio.dev/audio/) | Real-time signal processing and DSP benchmarks. |
| Application UI | [flow-eacp](https://github.com/flooooooooooow/flow-eacp) | Windows, widgets and graphics through eacp bindings. |
| Vehicle simulation | [Herbie](https://flooooooooooow.github.io/herbie/) | Vehicle and powertrain models for engineering research. |
| Vehicle simulation | [flow-physics](https://flow.quilio.dev/ecosystem/flow-physics/) | Rigid bodies, contact forces, joints and deformation. |
| Vehicle simulation | [flow-vehicle-sim](https://flow.quilio.dev/ecosystem/flow-vehicle-sim/) | Tires, powertrain dynamics and thermal models. |
| Rendering and telemetry | [flow-game-engine](https://flow.quilio.dev/ecosystem/flow-game-engine/) | Roadframe world generation, weather and rendering. |
| Rendering and telemetry | [flow-drive-ui](https://flow.quilio.dev/ecosystem/flow-drive-ui/) | Driving displays and telemetry panels. |

## Source and scope

The [standard library](library/stdlib-api.md) supplies the module and function index. The build reads Flow files in [runtime](https://github.com/flooooooooooow/flow/tree/main/lib/runtime) and [verification](https://github.com/flooooooooooow/flow/tree/main/lib/verify) alongside the [package registry](project/package-registry.md). The compiler and application branches link to selected entry points.

See [repository structure](project/repository-structure.md) for file placement and [the proof graph](third-party/proof-graph.md) for proof dependencies.
