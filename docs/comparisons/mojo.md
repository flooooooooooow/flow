# Flow vs Mojo

A model in two languages and a CPU experiment on Apple Silicon.

[All language comparisons](../comparison.md) · [Interactive CPU results](https://flow.quilio.dev/compare/mojo/) · [Download the measurements](https://flow.quilio.dev/compare/mojo/results.csv)

One line changed which compiler won a loop. For 65,536 doubles, Mojo took 18.41 microseconds to apply a gain and offset. Flow took 27.44. After both programs checked the input length, Flow took 7.19 microseconds and Mojo took 19.00. The same check barely moved a three-point stencil.

## One equation, two programs

A value starts at 1 and decays at half its current value per second. Advance it by 100 steps of 0.01 seconds. Both programs printed 0.605770 to six decimal places. The exact solution at one second is about 0.606531. That difference comes from the numerical step.

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Flow · decay.flow</p>

```flow
flow Decay {
    state value: f64 = 1.0
    param rate: f64 = 0.5
    value evolves as -rate * value
}

function main() -> i32 {
    let mut model: Decay = Decay_new()
    for i in 0..100 {
        Decay_step(&model, 0.01)
    }
    printf("%.6f\n", model.value)
    return 0
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Mojo · decay.mojo</p>

```mojo
def main():
    var value: Float64 = 1.0
    var rate: Float64 = 0.5
    var dt: Float64 = 0.01
    for _ in range(100):
        value += dt * (-rate * value)
    print(value)
```

</div>
</div>

Flow puts the rate and the evolution equation in a [model declaration](../book/07-from-updates-to-flows.md). The compiler supplies the constructor and step function. In this Mojo program the update is explicit. A larger Mojo model could put the state in a struct and specialize a solver with [compile-time parameters](https://mojolang.org/docs/manual/parameters/).

Try [decay.flow](https://flow.quilio.dev/compare/mojo/decay.flow) with `flow run decay.flow` and [decay.mojo](https://flow.quilio.dev/compare/mojo/decay.mojo) with `mojo decay.mojo`. Double the step count and halve the step duration. The final value should move closer to the exact solution. This exercise checks the model. The timings below use separate kernels.

## CPU results

Median microseconds per call at the middle input size. Lower is faster. The checked version adds an early return when the length is zero or negative. All timed inputs were positive.

| Float64 workload | Flow | Mojo | Flow checked | Mojo checked |
|---|---:|---:|---:|---:|
| Gain and offset, 65,536 values | 27.44 | 18.41 | 7.19 | 19.00 |
| Recursive smoother, 65,536 values | 62.49 | 58.72 | 58.58 | 60.65 |
| Three-point stencil, 65,536 values | 36.67 | 18.68 | 37.94 | 19.29 |
| Matrix square, 128 per side | 1,568.73 | 1,276.65 | 1,360.18 | 1,275.56 |

[Inspect all sizes and paired source files](https://flow.quilio.dev/compare/mojo/). The first three kernels also ran at 1,024 and 1,048,576 values. Matrix multiplication also ran at 64 and 256 per side. This is a direct triple loop, with no BLAS library.

### What the check changed

Flow supports descending ranges. In the original gain loop the generated LLVM IR selected a direction at runtime. The checked version let the optimizer establish an ascending range. Its Apple Silicon assembly included packed double instructions (`fmla.2d`) where the original used scalar `fmadd`. This observation applies to the tested compiler and loop.

The smoother carries state between samples. Its checked advantage was only a few percent. The stencil reads adjacent inputs and preserves both endpoints. Mojo took about half the time on that kernel in both variants. The relative order of the two matrix implementations also held across sizes.

## Choosing a language

| If your next task is... | Start with | What to verify |
|---|---|---|
| Changing a model while keeping the solver separate | Flow | Inspect the [evolution model](../book/07-from-updates-to-flows.md) and test convergence. |
| Calling an existing Python library from native code | Mojo | Check [Python interoperability](https://mojolang.org/docs/manual/python/python-from-mojo/) and measure conversion overhead. |
| Embedding a numerical routine in an existing host | Either | Test buffer ownership and layout at the [Flow ABI](../language/export-abi.md) or [Mojo ABI](https://mojolang.org/docs/manual/interop/passing-data-to-mojo/). |
| Making effects visible at call boundaries | Flow | Read the [effects examples](../effects-showcase.md) and check the [stability policy](../../STABILITY.md). |
| Specializing a kernel for a known width | Mojo | Test compile-time parameters and inspect the generated code for your target. |

The two programs use caller-owned buffers across a C ABI. Neither benchmark exercises Python calls, GPU transfers, application startup or sustained audio deadlines. See [Mojo ownership](https://mojolang.org/docs/manual/values/) and [Flow's interface audit](../language/ffi-boundary-audit.md) before passing buffers across a language boundary.

## Measurement record

Apple M4 Max, macOS 26.2, 31 December 2026, 01:13:40 to 01:13:57 UTC. Flow checkout `08984b873937b98c93fc326bcc9fbdee551d55fd`, including the compiler bootstrap rebuilt for this test. Flow used MLIR and Homebrew Clang 23.1.6 at `-O3 -mcpu=native`. Mojo 1.3.0 (`421b1046`) used `mojo build -O3 --emit object`. The local experiment and harness revision is `562d1d5c0a1d258746f7c615bae4bad57a0ff6b3`.

Each variant ran in four fresh processes. Each process discarded two warmup pairs and timed 24 pairs per case, reversing which language ran first each round. The harness checked every output byte after each batch. The median covers 96 batch times per language per case, divided by calls per batch. Setup and output checks ran outside the clock. Short calls include loop and dispatch overhead. Treat small differences cautiously.

[Reproduction instructions](https://flow.quilio.dev/compare/mojo/#reproduce) · [Back to Compare Flow](../comparison.md)
