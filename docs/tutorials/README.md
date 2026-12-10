# FLOW Tutorials

Step-by-step tracks with **browser compile & run** on every complete `main`
example, plus native-only tracks for gfx / shaders / `flow` blocks / `@rt_safe`.

- **[Interactive app](index.html)**: lesson picker with live editor
- **Written guides**: embedded runners on each `main` program
- **Native surfaces**: `./flow run` · `./flow gfx` · `./flow shader` · `./flow record`

## Tracks

| Track | Focus |
|-------|--------|
| [flow-in-one-hour.md](flow-in-one-hour.md) | Fast tour from Hello World to evolution models |
| [beginner.md](beginner.md) | First programs |
| [control.md](control.md) | If / while / for |
| [functions.md](functions.md) | Params, recursion |
| [pipelines.md](pipelines.md) | `\|\>`, `_`, declarative sort |
| [structs.md](structs.md) | Records & mutation |
| [arrays.md](arrays.md) | Fixed arrays & algos |
| [spans.md](spans.md) | Borrowed views (`span<T>`): browser shape + native |
| [strings.md](strings.md) | printf & parsing |
| [pointers.md](pointers.md) | `ptr<T>`, null |
| [memory.md](memory.md) | **Manual memory**: malloc, free, arenas |
| [errors.md](errors.md) | Return codes / Result pipelines |
| [intermediate.md](intermediate.md) | Generics, traits, modules |
| [concurrency.md](concurrency.md) | Mutex / channel shapes (browser) + native next steps |
| [algorithms.md](algorithms.md) | Search, sort, numerics |
| [systems.md](systems.md) | Rings, pools, bits |
| [effects-basics.md](effects-basics.md) | Effect-shaped design + native effects |
| [autodiff-basics.md](autodiff-basics.md) | Dual numbers → MLP / MacBook |
| [ml-on-macbook.md](ml-on-macbook.md) | Digits MLP, parallel SGD, Metal status |
| [audio-basics.md](audio-basics.md) | Sample / DSP loops |
| [rt-audio.md](rt-audio.md) | `@rt_safe` callbacks |
| [advanced.md](advanced.md) | Effects deep-dive, SIMD, POSIX |
| [wasm.md](wasm.md) | Same source → WASM / crossings |
| [evolution.md](evolution.md) | `flow` / `evolves` / hybrid / `field` |
| [dynamics.md](dynamics.md) | Integrators, `dsys`, sense, GA / LQR |
| [first-window.md](first-window.md) | From an empty folder to a window with a moving square |
| [gfx-basics.md](gfx-basics.md) | Native windows, games, `flow record` |
| [shaders.md](shaders.md) | FSL fill shaders (`./flow shader`) |
| [game-ai.md](game-ai.md) | Q-learning, GA, policy gradients |
| [domains.md](domains.md) | Morphogenesis, circuits, neuro capstones |
| [projects.md](projects.md) | Mini projects |

## Learning paths

1. **New to Flow:** [flow-in-one-hour](flow-in-one-hour.md) → [beginner](beginner.md) → [control](control.md) → [functions](functions.md) → [pipelines](pipelines.md) → [structs](structs.md) → [arrays](arrays.md) → [spans](spans.md) → [projects](projects.md)  
2. **Systems / C background:** [pointers](pointers.md) → [memory](memory.md) → [systems](systems.md) → [algorithms](algorithms.md) → [spans](spans.md) → [rt-audio](rt-audio.md)  
3. **ML / DSP:** [autodiff-basics](autodiff-basics.md) → [ml-on-macbook](ml-on-macbook.md) → [audio-basics](audio-basics.md) → [rt-audio](rt-audio.md)  
4. **Vision / control:** [pipelines](pipelines.md) → [evolution](evolution.md) → [dynamics](dynamics.md) → [effects-basics](effects-basics.md) → [autodiff-basics](autodiff-basics.md)  
5. **Graphics:** [first-window](first-window.md) → [gfx-basics](gfx-basics.md) → [evolution](evolution.md) (Lorenz) → [shaders](shaders.md) → [domains](domains.md) (morphogenesis)  
6. **Web / portable:** [wasm](wasm.md) → [systems](systems.md) → [concurrency](concurrency.md) (native next steps)

## Manual memory (native)

```bash
./flow run examples/systems/manual_memory.flow
```

See [library/memory.md](../library/memory.md) for the real `malloc` / arena API.
