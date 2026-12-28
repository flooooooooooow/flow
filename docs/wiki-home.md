<div class="wiki-hero">

<h1 class="wiki-hero-brand">Flow</h1>
<p class="wiki-hero-eyebrow">v2.0.0 · compiled systems language</p>

<p class="wiki-hero-title">The model is<br>the program.</p>

<p class="wiki-hero-lead">
Flow is a compiled language for systems that evolve through time.
Write a simulation or audio model as typed state and equations, then run it
as a native program. Ordinary functions and C interop handle the rest of
the application.
</p>

<div class="wiki-hero-actions">
  <a href="book/07-from-updates-to-flows.md" class="wiki-cta wiki-cta-primary">Run your first model</a>
  <a href="guides/README.md" class="wiki-cta">Build</a>
  <a href="getting-started.md" class="wiki-cta">Install</a>
  <a href="language/README.md" class="wiki-cta">Reference</a>
</div>

<pre class="wiki-hero-code"><code class="language-flow">extern {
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
        Pendulum_step(&amp;p, 0.001)
    }
    printf("angle after 10 seconds: %.4f rad\n", p.angle)
    return 0
}</code></pre>

<p>Save as <code>pendulum.flow</code> and run <code>flow run pendulum.flow</code>.
<a href="book/07-from-updates-to-flows.md">From update loops to flows</a>.</p>

</div>

<p>Flow has a self-hosted compiler with a portable C backend. GPU and MLIR paths
are available as <a href="../STABILITY.md">Experimental surfaces</a>.</p>

<div class="wiki-stat-row" aria-label="Documentation at a glance">
<span><strong>19</strong> book chapters</span>
<span><strong>257</strong> interactive lessons</span>
<span><strong>24</strong> effect patterns</span>
<span><strong>150+</strong> recorded demos</span>
<span><strong>12</strong> visual collections</span>
<span><strong>64</strong> photoreal FSL shaders</span>
</div>

## Documentation

Choose a destination for your next task.

<nav class="wiki-doc-index" aria-label="Documentation sections">

<a class="wiki-doc" href="getting-started.md">
<strong>Start</strong>
<span>Install Flow and run a first program.</span>
</a>

<a class="wiki-doc" href="book/README.md">
<strong>Learn</strong>
<span>Follow the book and practise with chapter exercises.</span>
</a>

<a class="wiki-doc" href="guides/README.md">
<strong>Build</strong>
<span>Find guides for simulations, audio, graphics, GPU work, ML, and systems.</span>
</a>

<a class="wiki-doc" href="language/README.md">
<strong>Reference</strong>
<span>Look up language rules, library functions, and commands.</span>
</a>

<a class="wiki-doc" href="project/README.md">
<strong>Contribute</strong>
<span>Work on the compiler, documentation, or project tools.</span>
</a>

</nav>

---

## Effects & capabilities

If you are evaluating Flow's effect system, start with the cookbook rather than the language spec.
It uses the syntax the current compiler accepts and links directly to runnable programs.

| I want to see… | Jump straight to |
|---|---|
| the smallest complete effect | [The model in 30 seconds](effects-showcase.md#the-model-in-30-seconds) |
| swapping production and test implementations | [Swap implementations](effects-showcase.md#5-swap-implementations-without-changing-business-code) |
| nested dynamic scoping | [Nested handler override](effects-showcase.md#6-override-a-handler-in-a-nested-dynamic-scope) |
| one capability handling several effects | [Multi-effect capability](effects-showcase.md#7-handle-several-effects-with-one-capability) |
| handlers calling other effects | [Handler composition](effects-showcase.md#8-let-one-handler-perform-another-effect) |
| dependency injection without a framework | [Database DI](effects-showcase.md#16-use-effects-for-dependency-injection) |
| strict effect rows | [Effect rows](effects-showcase.md#10-declare-an-effect-row-on-a-function) |
| stateful loops with stateless capabilities | [Explicit state + policy](effects-showcase.md#19-keep-mutable-state-explicit-use-the-effect-as-policy) |
| timeout and retry | [Timeout](effects-showcase.md#20-model-timeout-policy-as-an-effect) · [Retry](effects-showcase.md#21-model-retry-policy-as-an-effect) |
| async through effects | [Async](effects-showcase.md#22-express-async-operations-through-an-effect-interface) |
| every runnable effect example | [Runnable example map](effects-showcase.md#runnable-example-map) |

<p class="wiki-section-foot">
<a href="effects-showcase.md">Open the effects &amp; capabilities cookbook →</a>
<span class="wiki-dot">·</span>
<a href="../examples/effects/showcase.flow">Open the runnable checkout showcase →</a>
</p>

---

## What Flow looks like

Three signatures of the language. Full write-ups live under Language and Library.

<div class="wiki-showcase">

<div class="wiki-showcase-item">
<p class="wiki-showcase-label">Algebraic effects</p>
<p class="wiki-showcase-desc">Call sites name typed effect interfaces. Enclosing handlers swap I/O, inventory, logging, time, configuration, and test policy for a dynamic scope.</p>

```flow-pseudocode
effect Inventory {
    stock_of(sku: i32) -> i32,
    reserve(sku: i32, qty: i32) -> i32,
}

handle Inventory, Notify with TestBackend {
    let order_id: i32 = place_order(2002, 1)
}
```

<p class="wiki-showcase-more"><a href="effects-showcase.md">24-pattern effects cookbook →</a></p>
</div>

<div class="wiki-showcase-item">
<p class="wiki-showcase-label">Evolution</p>
<p class="wiki-showcase-desc"><code>flow</code> / <code>evolves</code> make continuous and hybrid dynamics syntax, with solvers attached.</p>

```flow
flow Pendulum {
    state angle: f64 = 0.5
    state velocity: f64 = 0.0
    param damping: f64 = 0.3

    angle evolves as velocity
    velocity evolves as -9.81 * sin(angle) - damping * velocity
}
```

<p class="wiki-showcase-more"><a href="book/13-evolution-and-dynamics.md">Book · Evolution →</a></p>
</div>

<div class="wiki-showcase-item">
<p class="wiki-showcase-label">Automatic differentiation</p>
<p class="wiki-showcase-desc">The standard library carries values and derivatives through dual-number operations. Gradient code generation and ML examples cover further training paths.</p>

```flow
import "stdlib/autodiff.flow"

function main() -> i32 {
    let x: Dual = dual_var(3.0)
    let y: Dual = dual_sq(x)
    printf("x*x = %.1f, derivative = %.1f\n", y.val, y.grad)
    return 0
}
```

<p class="wiki-showcase-more"><a href="library/autodiff.md">Autodiff guide →</a></p>
</div>

</div>

---

## See Flow moving

This is the curated **showcase**. The full example bank is larger. Each tile opens a proper gallery. GIFs are recordings of compiled Flow output: CPU `gfx` galleries use the headless framebuffer, while FSL shader GIFs come from the offscreen Metal renderer.

<div class="demo-showcase-grid">

<figure class="demo-tile demo-tile-featured">
<a class="demo-tile-media" href="demos/shaders.md"><img src="demos/shaders/photoreal_studio.gif" alt="Photoreal FSL studio scene" loading="lazy"></a>
<figcaption><div class="demo-tile-title"><strong>Photoreal FSL</strong><span class="demo-badge">GPU</span></div>64 procedural shader studies, from glass and metals to full ray-marched scenes.<div class="demo-actions"><a href="demos/shaders.md">Open gallery →</a></div></figcaption>
</figure>

<figure class="demo-tile">
<a class="demo-tile-media" href="demos/games.md"><img src="demos/games/tetris.gif" alt="Tetris running in Flow" loading="lazy"></a>
<figcaption><div class="demo-tile-title"><strong>Games</strong><span class="demo-badge">Playable</span></div>25 complete games with native and browser paths.<div class="demo-actions"><a href="demos/games.md">Open gallery →</a></div></figcaption>
</figure>

<figure class="demo-tile">
<a class="demo-tile-media" href="demos/morphogenesis.md"><img src="demos/morphogenesis/gray_scott.gif" alt="Gray-Scott reaction diffusion pattern" loading="lazy"></a>
<figcaption><div class="demo-tile-title"><strong>Morphogenesis</strong><span class="demo-badge">Dynamics</span></div>Pattern formation where the trajectory is the subject.<div class="demo-actions"><a href="demos/morphogenesis.md">Open gallery →</a></div></figcaption>
</figure>

<figure class="demo-tile">
<a class="demo-tile-media" href="demos/neuro.md"><img src="demos/neuro/hodgkin_huxley.gif" alt="Hodgkin-Huxley neuron simulation" loading="lazy"></a>
<figcaption><div class="demo-tile-title"><strong>Neurons &amp; networks</strong><span class="demo-badge">Science</span></div>Spikes, cables, plasticity, attractors and network dynamics with quantitative gates.<div class="demo-actions"><a href="demos/neuro.md">Open gallery →</a></div></figcaption>
</figure>

<figure class="demo-tile">
<a class="demo-tile-media" href="demos/planet.md"><img src="demos/planet/planet_spin.gif" alt="Procedurally generated Flow planet" loading="lazy"></a>
<figcaption><div class="demo-tile-title"><strong>Planet pipeline</strong><span class="demo-badge">Procedural</span></div>Tectonics through erosion, climate and biomes on a cubesphere.<div class="demo-actions"><a href="demos/planet.md">Open gallery →</a></div></figcaption>
</figure>

<figure class="demo-tile">
<a class="demo-tile-media" href="demos/threed.md"><img src="demos/threed/spinning_solids.gif" alt="Flow software rasterizer rendering spinning solids" loading="lazy"></a>
<figcaption><div class="demo-tile-title"><strong>3D renderer</strong><span class="demo-badge">CPU</span></div>A software rasterizer written in Flow, down to the packed RGB framebuffer.<div class="demo-actions"><a href="demos/threed.md">Open gallery →</a></div></figcaption>
</figure>

</div>

<nav class="wiki-paths" aria-label="Browse demo collections by intent">
<a class="wiki-path" href="demos/overview.md#rendering"><span class="wiki-path-kicker">Render</span><strong>Visual &amp; GPU</strong><span>FSL shaders, 3D, planets and procedural generation.</span></a>
<a class="wiki-path" href="demos/overview.md#systems-through-time"><span class="wiki-path-kicker">Evolve</span><strong>Systems through time</strong><span>Morphogenesis, neurons, evolutionary biology, social dynamics and the evolution suite.</span></a>
<a class="wiki-path" href="demos/overview.md#interactive"><span class="wiki-path-kicker">Play</span><strong>Interactive</strong><span>Complete games and the live WebAssembly collection.</span></a>
</nav>

<p class="wiki-section-foot">
<a href="demos/overview.md">Open the full demo showcase →</a>
<span class="wiki-dot">·</span>
<a href="demos/shaders.md">64-shader FSL gallery →</a>
<span class="wiki-dot">·</span>
<a href="wasm/index.html">Live WASM demos →</a>
</p>

---

## Install in five minutes

```bash
git clone https://github.com/flooooooooooow/flow.git
cd flow
./flow run examples/basics/hello_world.flow
./flow gfx examples/evolution/lorenz_gfx.flow   # native window
./flow test --strict --tier2                    # type-check + corpus
```

More detail: [Quick start](getting-started.md) · [CLI reference](book/appendix-c-command-reference.md) · [Terminal help](start-here.md)

Everyday commands:

```bash
./flow run program.flow        # C backend (default)
./flow mlir-run program.flow   # MLIR pipeline
./flow lsp                     # editor support
```

---

## Project

| | |
|---|---|
| Version | 2.0.0 · [changelog](project/CHANGELOG.md) |
| License | PolyForm Perimeter 1.0.0 (MIT through 1.0.2) |
| Source | [github.com/flooooooooooow/flow](https://github.com/flooooooooooow/flow) |
| Community | [Discord](https://discord.gg/YK7VaHy24T) · [Discussions](https://github.com/flooooooooooow/flow/discussions) |
| Optional proofs | [flow-verify](third-party/flow-verify.md) (third-party, not required to use Flow) |