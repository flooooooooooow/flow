<div class="wiki-hero">
<div class="wiki-hero-intro">
<h1 class="wiki-hero-brand">Flow</h1>
<p class="wiki-hero-eyebrow">v2.0.0 / Documentation</p>
<p class="wiki-hero-title">The model is<br>the program.</p>
<p class="wiki-hero-lead">A compiled language for systems that evolve through time. Write typed state and equations, then run your model as a native program.</p>
<div class="wiki-hero-actions">
<a href="getting-started.md" class="wiki-cta wiki-cta-primary">Install Flow</a>
<a href="book/README.md" class="wiki-cta">Read the book</a>
</div>
<p class="wiki-hero-note">Self-hosted compiler. Portable C output.<br><a href="comparison.md">Compare Flow with other languages</a></p>
</div>
<div class="wiki-hero-example">
<p class="wiki-example-label">pendulum.flow</p>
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
<p class="wiki-example-caption">Run with <code>flow run pendulum.flow</code>.<br><a href="book/07-from-updates-to-flows.md">Learn how evolution works</a></p>
</div>
</div>

## Find your next step

<nav class="wiki-doc-index" aria-label="Documentation sections">
<a class="wiki-doc" href="getting-started.md"><strong>01 / Start</strong><span>Install the compiler and run your first program.</span></a>
<a class="wiki-doc" href="book/README.md"><strong>02 / Learn</strong><span>Work through the language, from functions to evolving systems.</span></a>
<a class="wiki-doc" href="guides/README.md"><strong>03 / Build</strong><span>Use Flow for simulations, audio, graphics, and systems.</span></a>
<a class="wiki-doc" href="language/README.md"><strong>04 / Reference</strong><span>Find language rules, library APIs, and compiler commands.</span></a>
<a class="wiki-doc" href="comparison.md"><strong>05 / Compare</strong><span>Read detailed language comparisons and recorded benchmarks.</span></a>
<a class="wiki-doc" href="project/README.md"><strong>06 / Contribute</strong><span>Follow the compiler roadmap and contribute a change.</span></a>
</nav>

## Built with Flow

These recordings come from compiled Flow programs. Open a collection for source code and instructions.

<div class="wiki-projects">
<a class="wiki-project" href="demos/morphogenesis.md"><img src="demos/morphogenesis/gray_scott.gif" alt="Gray-Scott reaction diffusion patterns" loading="lazy"><strong>Reaction and diffusion</strong><span>Explore pattern formation in evolving systems.</span></a>
<a class="wiki-project" href="demos/shaders.md"><img src="demos/shaders/photoreal_studio.gif" alt="A rendered studio scene made with Flow shaders" loading="lazy"><strong>Shader studies</strong><span>Explore procedural materials and rendered scenes.</span></a>
<a class="wiki-project" href="demos/neuro.md"><img src="demos/neuro/hodgkin_huxley.gif" alt="A Hodgkin-Huxley neuron simulation" loading="lazy"><strong>Neural dynamics</strong><span>Explore spikes, networks, and plasticity.</span></a>
</div>

[Browse all examples](demos/overview.md) · [Try interactive tutorials](tutorials/README.md)

## Go deeper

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
