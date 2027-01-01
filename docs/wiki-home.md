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
<a class="wiki-doc" href="library/stdlib-reference.md"><strong>Standard library</strong><span>Look up common modules and functions.</span></a>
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

## Built with Flow

These recordings come from compiled Flow programs. Open a collection for source code and instructions.

<div class="wiki-projects">
<a class="wiki-project" href="demos/morphogenesis.md"><img src="demos/morphogenesis/gray_scott.gif" alt="Gray-Scott reaction diffusion patterns" loading="lazy"><strong>Reaction and diffusion</strong><span>Explore pattern formation in evolving systems.</span></a>
<a class="wiki-project" href="demos/shaders.md"><img src="demos/shaders/photoreal_studio.gif" alt="A rendered studio scene made with Flow shaders" loading="lazy"><strong>Shader studies</strong><span>Explore procedural materials and rendered scenes.</span></a>
<a class="wiki-project" href="demos/neuro.md"><img src="demos/neuro/hodgkin_huxley.gif" alt="A Hodgkin-Huxley neuron simulation" loading="lazy"><strong>Neural dynamics</strong><span>Explore spikes, networks, and plasticity.</span></a>
</div>

[Browse all examples](demos/overview.md) · [Try interactive tutorials](tutorials/README.md)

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

```bash
git clone https://github.com/flooooooooooow/flow.git
cd flow
./flow install --path
flow run examples/basics/hello_world.flow
```

[Installation guide](getting-started.md) · [Command reference](book/appendix-c-command-reference.md) · [Release history](project/CHANGELOG.md)
