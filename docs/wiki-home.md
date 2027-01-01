<div class="wiki-hero">
<div class="wiki-hero-intro">
<h1 class="wiki-hero-brand">Flow documentation</h1>
<p class="wiki-hero-lead">Flow is a compiled language for systems that evolve through time. Write typed state and equations, then run your model as a native program.</p>
<div class="wiki-start">
<a href="getting-started.md">Install Flow</a>
<a href="book/01-a-complete-program.md">First program</a>
</div>
<nav class="wiki-doc-index" aria-label="Documentation sections">
<a class="wiki-doc" href="book/README.md"><strong>The Flow book</strong><span>Work through the language, from functions to evolving systems.</span></a>
<a class="wiki-doc" href="guides/README.md"><strong>Guides</strong><span>Use Flow for simulations, audio, graphics, and systems.</span></a>
<a class="wiki-doc" href="language/README.md"><strong>Language reference</strong><span>Look up syntax, types, and language rules.</span></a>
<a class="wiki-doc" href="library/stdlib-api.md"><strong>Standard library</strong><span>Search modules and function signatures.</span></a>
<a class="wiki-doc" href="book/appendix-c-command-reference.md"><strong>Command reference</strong><span>Look up commands and flags for the Flow CLI.</span></a>
</nav>
</div>
<div class="wiki-hero-example">
<p class="wiki-example-label">pendulum.flow</p>
<pre class="wiki-hero-code"><code class="language-flow">extern {
    function sin(x: f64) -> f64
}&#10;
flow Pendulum {
    state angle: f64 = 0.5
    state velocity: f64 = 0.0
    param damping: f64 = 0.3&#10;
    angle evolves as velocity
    velocity evolves as -9.81 * sin(angle) - damping * velocity
}&#10;
function main() -> i32 {
    let mut p: Pendulum = Pendulum_new()
    for step in 0..10000 {
        Pendulum_step(&amp;p, 0.001)
    }
    printf("angle after 10 seconds: %.4f rad\n", p.angle)
    return 0
}</code></pre>
<p class="wiki-example-caption">Run with <code>flow run pendulum.flow</code>.<br><a href="book/07-from-updates-to-flows.md">Learn how evolution works</a></p>
</div>
</div>

## Engineering examples

With [Flow installed](getting-started.md), run these programs from the repository root. Each program checks its result.

<div class="case-study">
<div>
<small>Feedback control</small>
<h3>Keep an inverted pendulum upright</h3>
<p>The cart must return to center while the pole balances. The program linearizes the model and solves the discrete Riccati equation at startup. It compares the uncontrolled motion with a run under feedback and checks that the cart and pole settle.</p>
<a href="../apps/cartpole/model.flow">Plant model</a> · <a href="../apps/cartpole/control.flow">Controller</a> · <a href="../apps/cartpole/main.flow">Simulation</a>
</div>
<svg viewBox="0 0 320 245" role="img" aria-label="Cart on a rail with pole angle measured from vertical. The controller reads the state and applies force to the cart." fill="none" stroke="currentColor" stroke-width="1.6">
<path d="M20 151H300 M144 123V14" stroke-dasharray="4 4" opacity=".55"/>
<rect x="102" y="112" width="84" height="26" rx="3" fill="var(--surface-3)"/>
<circle cx="118" cy="144" r="6"/><circle cx="170" cy="144" r="6"/>
<g stroke="var(--accent)"><path d="M144 119L190 23" stroke-width="5"/><circle cx="190" cy="23" r="8" fill="var(--accent)"/><path d="M144 67Q157 67 167 73M186 125H272L264 119M272 125L264 131"/></g>
<path d="M102 125H50V212H113L105 206M113 212L105 218M209 212H247V130L241 138M247 130L253 138"/>
<rect x="113" y="196" width="96" height="32" rx="4" stroke="var(--accent)"/>
<g stroke="none" fill="currentColor" font-family="monospace" font-size="12"><text x="90" y="58">angle</text><text x="213" y="113">force</text><text x="59" y="187">state</text><text x="124" y="216">controller</text></g>
</svg>
</div>

```sh
flow run apps/cartpole/main.flow
```

### Contain a faulty audio signal

A single NaN can propagate through a signal chain. The [audio safety test](../tests/stdlib/audio/test_safety.flow) injects invalid samples and overdrives the limiter. It checks muting, fades and the final clamp against the [output requirements](library/audio-safety.md).

```sh
flow run tests/stdlib/audio/test_safety.flow
```

### Check a response cache offline

The [HTTP cache](../apps/http_json_cache/src/main.flow) uses fixed response bodies to isolate cache behavior from the network. It checks the first miss and subsequent hit, then reads nested fields with the [JSON package](../registry/packages/json/src/lib.flow).

```sh
flow run apps/http_json_cache/src/main.flow
```

[Explore the ecosystem](ecosystem.md) · [Changelog](project/CHANGELOG.md) · [Browse all examples](demos/overview.md) · [Try interactive tutorials](tutorials/README.md)

[Compare languages](comparison.md) · [Contribute to Flow](project/README.md)

## Technical topics

| Topic | Start here |
|---|---|
| State and equations | [Evolution and dynamics](book/13-evolution-and-dynamics.md) |
| Typed effects and handlers | [Effects and capabilities cookbook](effects-showcase.md) |
| Derivatives in numerical code | [Automatic differentiation](library/autodiff.md) |
| Current compiler support | [Stability guarantees](../STABILITY.md) |

GPU and MLIR paths are Experimental. Check the stability guide when choosing a backend.

## Run a first program

[Install Flow](getting-started.md) and save the example above as `pendulum.flow`. Run these commands in the same directory.

```bash
flow version
flow run pendulum.flow
```

[Installation guide](getting-started.md) · [Command reference](book/appendix-c-command-reference.md) · [Release history](project/CHANGELOG.md)
