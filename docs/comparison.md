# Compare Flow

Flow is a compiled language for systems that evolve through time. Its strongest case is a simulation or audio model whose state and equations remain visible in the source. Choosing a language also means choosing its libraries, tools and deployment constraints.

Reviewed 2026-12-27. Performance measurements below are dated separately.

<nav class="comparison-menu" aria-label="Language comparisons">
<a href="comparison.md#benchmarks">Benchmarks</a>
<a href="comparison.md#c">C</a>
<a href="comparison.md#cpp">C++</a>
<a href="comparison.md#rust">Rust</a>
<a href="comparison.md#zig">Zig</a>
<a href="comparison.md#go">Go</a>
<a href="comparison.md#python">Python</a>
<a href="comparison.md#julia">Julia</a>
<a href="comparison.md#mojo">Mojo</a>
<a href="comparison.md#rattle">Rattle</a>
<a href="comparison.md#blood">Blood</a>
<a href="comparison.md#funding-and-outlook">Funding and outlook</a>
</nav>

## What Flow offers today

Flow has a self-hosted compiler and a portable C backend. A `flow` declaration describes state, parameters and evolution equations; generated functions initialize and advance that state. Effects and capabilities describe side-effect boundaries. C interop connects the model to an application.

GPU and MLIR paths have their own limitations. Check the [stability policy](../STABILITY.md), [language reference](language/README.md) and [verification status](language/verification.md) before relying on a feature. A passing test suite establishes the behavior it exercises. It does not establish a general proof of compiler correctness.

One model is enough to show the distinction:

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

The generated `_new` and `_step` calls are the current API. Dot-call syntax is a proposed language change. This example continues to use the shipped spelling.

## Benchmarks

These charts reproduce the medians in the [2026-10-03 benchmark report](../benchmarks/RESULTS.md). They are a historical snapshot at commit `b57895b270760126a191777f6138bb938d8b940f`. Current compiler performance needs a new run.

![Historical runtime comparison of Flow, C, Rust and plain CPython across five kernels. Logarithmic axis, lower is faster.](assets/comparisons/runtime.svg)

| Workload | Flow seconds | C seconds | Rust seconds | CPython seconds |
| --- | ---: | ---: | ---: | ---: |
| Fibonacci | 0.0372 | 0.0373 | 0.0376 | 2.1813 |
| N-body | 0.0866 | 0.0760 | 0.0574 | 10.0939 |
| Matrix multiply | 0.0403 | 0.0426 | 0.0409 | 7.7846 |
| Spectral norm | 0.0159 | 0.0158 | 0.0162 | 3.9735 |
| Mandelbrot | 0.0190 | 0.0191 | 0.0313 | 0.9356 |

The report used an Intel Xeon at 2.30 GHz, Ubuntu clang 18.1.3, Rust 1.94.0 and Python 3.12.13. Flow and C used `-O3 -march=native`, with no fast-math. Each workload had one warmup and five timed repetitions; results were checked for agreement. Timings exclude compilation and process startup.

Flow was near C on four kernels and slower on N-body. Rust was fastest on N-body. Small differences need repeated measurement. CPython here uses plain loops; these results say nothing about NumPy, PyTorch or other native kernels called from Python. Equivalent measurements for C++, Zig, Go, Julia, Mojo and Rattle are absent from this dataset.

![Historical single-observation build times for Flow including its C compiler stage, C and Rust. Lower is faster.](assets/comparisons/build-time.svg)

| Workload | Flow transpile + clang, seconds | Hand C, seconds | Rust, seconds |
| --- | ---: | ---: | ---: |
| Fibonacci | 0.18 | 0.12 | 0.17 |
| N-body | 0.26 | 0.16 | 0.23 |
| Matrix multiply | 0.23 | 0.14 | 0.25 |
| Spectral norm | 0.30 | 0.17 | 0.24 |
| Mandelbrot | 0.19 | 0.11 | 0.18 |

Build times were measured once per workload. Flow totals add transpilation and clang time. These observations are too limited to establish incremental-build performance or a general compiler ranking. Reproduce the report with `flow tool bench_publish`. [Chart data and provenance](https://github.com/flooooooooooow/flow/blob/main/docs/assets/comparisons/data.json).

## C

C is Flow's most useful implementation baseline because Flow's production backend emits C. Both can use the same downstream compiler and native libraries. Flow adds a source language in which equations, effects and selected lifetime rules have explicit representations. C offers a standardized language and established systems toolchains. The choice depends on which layer needs to be maintained.

### Keeping three rows in cache

The [JPEG comparison](comparisons/blood.md#jpeg-with-identical-rgba-output-on-linux)
uses three strips to avoid full-image component planes. The same approach
works on three grayscale filters. Each horizontal pass computes a row
of 16-bit values. As soon as three rows are ready, the vertical pass
writes an output row and releases the oldest scratch row.

| 4K filter | Full-frame C | Three-row C | Three-row Flow | Full-frame C time / Flow time |
| --- | ---: | ---: | ---: | ---: |
| Binomial blur | 3.87 ms | 3.02 ms | 2.87 ms | 1.35× |
| Unsharp mask | 5.06 ms | 3.68 ms | 3.84 ms | 1.32× |
| Sobel edge magnitude | 8.50 ms | 4.55 ms | 4.34 ms | 1.96× |

The [Flow filters](https://github.com/flooooooooooow/flow/blob/main/benchmarks/blood/strip_filters.flow)
and two C implementations used the green plane of the decoded 4:2:0
photo above, excluding a one-pixel border from the output. All 8,282,404
interior bytes per filter matched. The blur uses weights 1, 2, 1 along
each axis, rounded once after both passes. Sharpening clamps twice the
input minus the blur. Sobel clamps the sum of absolute gradients.

These are median kernel times on one pinned EPYC 9V74 virtual CPU with
preallocated buffers. Clang 19.1.7 compiled both C and Flow's emitted C
with `-O3 -march=x86-64-v3 -mprefer-vector-width=256 -fwrapv`. Each of
18 rounds timed ten calls per implementation after warm-up. All six
orders ran three times. Flow beat full-frame C in 16, 17 and 16 rounds
respectively. Against three-row C, Flow won 8 of 18 rounds on each
filter. The repeatable gain here comes from reducing the working set.
For Sobel, two 16-bit intermediate planes shrink from 31.64 MiB to 45 KiB.

### Programming model and numerical meaning

Consider a decay model with initial value `1.0`, rate `0.5`, and derivative `-rate * value`. A C implementation stores the two numbers in a struct and implements an Euler update as `value += (-rate * value) * dt`. Flow's `flow Decay` declaration identifies state, a parameter and the derivative separately; the compiler emits initialization and stepping functions. The current call spelling is `Decay_new()` followed by `Decay_step(&model, dt)`. The [evolution tutorial](tutorials/evolution.md) documents explicit Euler as the default and an optional RK4 solver.

This comparison needs the same integration method, step size and floating-point settings. Replacing Euler with RK4 changes both numerical error and work per step. A shorter model declaration is an expressiveness benefit; a solver comparison must measure accuracy at a given cost. C libraries can also separate a derivative function from a reusable solver. Flow makes that distinction part of its source syntax. Its [book chapter](book/07-from-updates-to-flows.md) shows both ordinary update loops and generated model operations.

For a small arithmetic function or a fixed-layout record, C is already concise. Flow's greater opportunity is a model that changes frequently: modifying an equation without manually updating derivative storage or integration plumbing. That benefit should be assessed on a complete model, including initialization, boundary conditions and reporting.

### Memory, safety and real-time work

C has static, thread, automatic and allocated storage durations. Referring to an object after its lifetime ends is undefined behavior; the language does not generally prove that every pointer remains valid. These rules are specified in the [C23 working draft, section 6.2.4](https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3096.pdf).

Flow retains raw pointers and explicit allocation. Its [lifetime domains](language/lifetime-domains.md) add opt-in checks that reject selected escapes from shorter-lived to longer-lived storage. The same document lists gaps, including pointer laundering and use after an arena reset within a function. Those checks do not establish complete memory safety.

For audio callbacks, Flow's [`@rt_safe` policy](library/rt-safety.md) checks reachable allocation and known blocking or I/O calls. Unknown foreign calls are restricted on checked paths. Unbounded loops remain a review concern, so an accepted callback still needs deadline measurements. C developers can combine allocation discipline, static analysis and runtime instrumentation. [Clang AddressSanitizer](https://clang.llvm.org/docs/AddressSanitizer.html) detects several memory errors in instrumented executions; coverage depends on which paths run.

### Effects, errors and concurrency

In C, a logging or clock dependency can be passed as a function pointer plus context. The program author chooses how that context travels through intermediate calls. Flow's [effects and capabilities](effects-showcase.md) let a function declare a typed dependency and let an enclosing handler supply its implementation. This can make deterministic clocks, recording handlers and test doubles easier to substitute across a call chain.

C APIs commonly communicate failure through return values, output parameters and documented library conventions. A Flow effect declaration makes a dependency visible, but it does not itself specify retry policy, cancellation, cleanup or error recovery. Those behaviors need explicit contracts and tests in either language.

C supplies atomics and thread primitives, with data races producing undefined behavior under its memory model. Flow provides higher-level [concurrency APIs and effect-backed runtimes](language/concurrency-vs-go.md). That additional machinery requires platform and scheduler validation. Channel syntax alone does not prove race freedom, deadlock freedom or bounded latency. The [C23 working draft](https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3096.pdf) defines C's memory model and thread library.

### ABI, deployment and tools

C is attractive when an existing ABI, embedded toolchain or audited library is the main constraint. Its standard distinguishes hosted and freestanding environments. GCC documents the compiler options and the separate startup/linking work needed for freestanding programs in its [language standards guide](https://gcc.gnu.org/onlinedocs/gcc/Standards.html).

Flow's [export ABI](language/export-abi.md) provides stable aliases for selected functions. Its [FFI boundary audit](language/ffi-boundary-audit.md) documents pointer, span, string and buffer ownership. A successful call still requires matching layout, lifetime and calling conventions. Emitting C does not establish qualification on every target that has a C compiler; runtime dependencies and the generated subset must also work there. Flow's C path also includes an additional compilation stage. C retains a more established range of compiler diagnostics, debuggers and analysis tools, documented in the [Clang user manual](https://clang.llvm.org/docs/UsersManual.html).

### Measured performance and choice

The [2026-10-03 report](../benchmarks/RESULTS.md) used the same clang flags for Flow-generated and handwritten C. Flow was close to C on four kernels; N-body took `0.0866` seconds against C's `0.0760`. The report attributes that gap to linkage preventing a specialization. It is historical evidence for those kernels, machine and source revision. It cannot establish today's performance or a universal native-speed ranking.

Flow is worth evaluating when model declarations and checked callback boundaries reduce maintenance work. C is the stronger starting point when existing code, target qualification or direct control of an established binary interface dominates. A practical adoption trial can keep the C application and replace one measured model behind a small C ABI.

### Evidence still needed

A current matched corpus should measure complete build time, memory, startup and application latency alongside numerical accuracy. The available results do not quantify long-term maintenance savings, safety defect rates, or how funding would change those outcomes.

<h2 id="cpp">C++</h2>

C++ is a strong choice for an application built around an established engine, audio framework or vendor SDK. Flow is worth evaluating when typed state, evolution equations and effect boundaries describe a substantial part of the application. The decision should include the surrounding product, its libraries and its maintenance costs.

### Models and ordinary code

A coupled model exposes a useful distinction. Flow's [pendulum example](book/07-from-updates-to-flows.md#74-coupled-state-a-pendulum) declares angle and velocity as state, physical constants as parameters, and their derivatives as equations. The documented stepping behavior evaluates derivatives from a consistent pre-step state. A hand-written C++ Euler implementation can express the same rule directly:

```cpp
#include <cmath>

struct Pendulum {
    double angle = 2.0, velocity = 0.0;
    double gravity = 9.81, length = 1.0, damping = 0.5;

    void step(double dt) {
        const double da = velocity;
        const double dv = -(gravity / length) * std::sin(angle)
                          - damping * velocity;
        angle += dt * da;
        velocity += dt * dv;
    }
};
```

Both descriptions are compact. Flow records which fields are state, which are parameters and which expressions define evolution. C++ permits the application or a numerical library to choose that representation. Flow also documents solver selection separately from equations. A comparison must hold the solver, timestep and tolerances constant; replacing Euler with RK4 changes the numerical work.

### Ownership, cleanup and safety

C++ constructors and destructors support RAII: a resource follows the lifetime of its owning object. Standard containers and smart pointers can provide automatic cleanup, including during exception unwinding. Move semantics transfer ownership. These mechanisms make a well-designed C++ resource API concise. [C++ RAII reference](https://www.cppreference.com/cpp/language/raii).

RAII does not prevent every dangling reference, out-of-bounds access or data race. Projects combine ownership conventions, static analysis and runtime tools. Clang's AddressSanitizer detects several memory errors on executed paths; it does not prove all possible executions safe. [AddressSanitizer documentation](https://clang.llvm.org/docs/AddressSanitizer.html).

Flow has explicit pointers and borrowed spans, plus opt-in [lifetime domains](language/lifetime-domains.md). Its documented checker rejects particular escapes between callback, frame and longer-lived storage. The compiler checks selected annotated storage and call paths. Raw-pointer operations and intra-function arena-reset lifetime obligations remain. A Flow lifetime annotation should therefore be evaluated against those rules. General memory safety requires broader guarantees than those checks provide.

### Generics, effects and concurrency

C++ templates, specialization, compile-time evaluation and concepts support extensive library-defined abstractions. Concepts constrain which template arguments satisfy an interface; they do not establish arbitrary semantic properties of the implementation. [C++ draft: template constraints](https://eel.is/c++draft/temp.constr). Flow's [types chapter](book/08-types-and-declarations.md) documents monomorphized generic functions and structs, traits and overloads. That establishes useful generic programming, with no evidence here of parity across the whole C++ metaprogramming surface.

C++ can report failures through exceptions, error codes or `std::expected`, which holds either a value or an error. [C++ draft: expected objects](https://eel.is/c++draft/expected). Flow's [effects and capabilities](effects-showcase.md) let functions declare effect requirements and install implementations for a dynamic scope. That can make a test clock or alternate I/O implementation explicit. In C++, interfaces, callable parameters or templates can implement comparable dependency injection.

Concurrency needs a separate comparison. C++ supplies atomics and synchronization with specified memory-order rules; unsynchronized conflicting accesses can produce undefined behavior. [C++ draft: data races](https://eel.is/c++draft/intro.races). Flow's effects do not by themselves prove race freedom or determine scheduling. Compare the chosen runtime and synchronization protocol on the complete workload.

### Real-time audio

C++ has established audio integration through frameworks such as JUCE, whose documentation covers plugin formats, parameter automation, state persistence, DSP and user interfaces. [JUCE tutorials](https://juce.com/learn/tutorials/). Those are substantial parts of a shipping audio product.

Flow's [real-time safety policy](library/rt-safety.md) documents `@rt_safe` checks for known allocation, blocking and I/O paths, including transitive calls and contracted indirect callables. It also identifies limits, including unbounded loops. Passing this check does not prove a callback meets its deadline.

C++ tooling also addresses this problem. Clang provides [Function Effect Analysis](https://clang.llvm.org/docs/FunctionEffectAnalysis.html) and [RealtimeSanitizer](https://clang.llvm.org/docs/RealtimeSanitizer.html). Availability depends on the toolchain. A fair evaluation compares configured checking, callback tail latency and behavior under host load in both implementations.

### Interoperability and deployment

Flow's [C export ABI](language/export-abi.md) provides a practical boundary for a C++ application to call Flow code. A wrapper should define ownership, buffer lengths and error handling explicitly. C linkage does not automatically expose C++ classes, templates, virtual dispatch or exception machinery. The [Itanium C++ ABI](https://itanium-cxx-abi.github.io/cxx-abi/abi.html) illustrates the additional conventions C++ implementations require.

Flow's portable C backend still depends on a C compiler and the libraries its program uses. C++ projects have established debuggers, build systems and dependency ecosystems, with their own integration costs. Compare clean builds, incremental edits, source-level debugging and packaging on the intended platforms.

### Evidence and choice

The [2026-10-03 Flow benchmark report](../benchmarks/RESULTS.md) measures Flow, C, Rust and plain CPython. It contains no C++ implementation. Its C timings cannot establish a C++ ranking, and shorter model source cannot establish faster execution.

For an existing JUCE product, retaining C++ integration and trialing a Flow model behind a C boundary is a concrete evaluation path. For a new simulation, compare equivalent solver implementations and the amount of model-specific code maintained over several changes. Funding could improve Flow's tooling and libraries; a date for surpassing C++ would require defined targets and repeated measurements that are currently absent.

## Rust

Flow and Rust can both produce native programs without a garbage collector. Rust centers its memory model on ownership and borrowing. Flow centers its modeling surface on typed state, evolution equations and effects. That distinction matters most when choosing how a large program will express its invariants. [Rust ownership](https://doc.rust-lang.org/book/ch04-01-what-is-ownership.html), [Flow memory model](book/10-memory-and-lifetimes.md).

### Models and numerical semantics

For exponential decay, ordinary Rust needs a structure containing a value and a rate, plus a method that computes `value += (-rate * value) * dt`. The method takes `&mut self`, making exclusive access to the model explicit. This is a small, direct implementation; an elaborate framework would distort the comparison.

Flow's `flow Decay` declaration names state, parameters and the derivative. Its compiler generates storage and stepping functions. The [evolution chapter](book/07-from-updates-to-flows.md) separates the model from solver selection and documents that coupled derivatives use a consistent pre-step state. A Rust implementation can use the same separation through functions, traits or a solver library. Flow makes that structure part of its syntax.

For a pendulum, numerical equivalence requires the same integrator, step size, floating-point precision and update ordering. Comparing an Euler implementation with RK4 would mix language design with numerical method. Model declarations also leave application concerns such as input validation, persistence and device I/O to surrounding code.

### Memory, ownership and safety

Rust's compiler tracks ownership and reference lifetimes. A mutable reference provides exclusive access for its borrow. Safe abstractions depend on sound implementations of any underlying `unsafe` code; foreign calls and raw-pointer operations require particular care. Rust's reference states that `unsafe` code must still avoid undefined behavior, including data races and dangling-pointer access. [Ownership](https://doc.rust-lang.org/book/ch04-01-what-is-ownership.html), [undefined behavior](https://doc.rust-lang.org/reference/behavior-considered-undefined.html).

Flow supplies explicit pointers, borrowed spans and structured cleanup through `defer`. Its [memory chapter](book/10-memory-and-lifetimes.md) says pointer arithmetic cannot generally prove bounds, alignment, initialization or liveness. Its [lifetime domains](language/lifetime-domains.md) check annotated relationships such as callback storage escaping into longer-lived storage. These checks are opt-in. The compiler now checks selected parameter escapes and contracted closure captures; raw-pointer operations and intra-function arena-reset lifetime obligations remain.

This gives Flow useful checks for application-specific lifetimes. It does not establish Rust-equivalent ownership enforcement across arbitrary code. For a component whose primary requirement is safe shared ownership under refactoring, Rust has the stronger general-purpose contract. Flow's [safety profiles](language/safety-profiles.md) address a separate set of constraints, including allocation and loop bounds.

### Effects, errors and concurrent work

Rust represents recoverable failure with `Result<T, E>` and uses `panic!` for unrecoverable failure. Its generic functions and traits can pass alternate logging, clock or storage implementations explicitly. [Rust error handling](https://doc.rust-lang.org/book/ch09-00-error-handling.html).

Flow lets a function declare an effect row and perform typed operations. A surrounding handler chooses the capability implementation. That can make a deterministic clock or test logger available through a call chain with fewer dependency parameters. The [effects showcase](effects-showcase.md) provides executable examples and implementation limits. An effect declaration describes allowed operations; it does not by itself prove pointer safety or successful execution.

Rust async computations use futures, polling and wakeups; an executor drives them. Rust's threads, channels and `Send`/`Sync` traits connect concurrency with its type system. Flow offers effect-backed thread and fiber implementations, with documented differences between simulated, blocking and netpoll handlers. Compare cancellation, blocking behavior, shared-state rules and tail latency on the actual application. [Rust Future](https://doc.rust-lang.org/std/future/trait.Future.html), [Rust concurrency](https://doc.rust-lang.org/book/ch16-00-concurrency.html), [Flow async status](language/async-effects.md).

### Abstraction, tools and deployment

Rust combines generics, trait bounds and lifetimes to express reusable APIs. Flow supports monomorphized generics, nominal types and units, while its [types chapter](book/08-types-and-declarations.md) explicitly describes trait-driven dispatch as partial across backends. A shared keyword such as `trait` should therefore lead to a feature-level comparison. [Rust generics and traits](https://doc.rust-lang.org/book/ch10-00-generics.html).

Cargo integrates dependency resolution, compilation and package publication. Rust also publishes target tiers with specific build and test guarantees. Flow has its own CLI and package tooling, but a C backend's portability depends on the generated code, runtime and target qualification together. [Cargo](https://doc.rust-lang.org/cargo/), [Rust platform support](https://doc.rust-lang.org/rustc/platform-support.html).

A mixed application is possible: Flow can emit Rust bindings for exported functions and compatible record layouts. Its [export ABI](language/export-abi.md) documents this path and its type mappings. Rust callers still need to honor buffer ownership and foreign-function contracts. Generated bindings reduce transcription work; they do not prove those contracts. [Rust external blocks](https://doc.rust-lang.org/reference/items/external-blocks.html).

### Performance evidence and adoption

The [2026-10-03 report](../benchmarks/RESULTS.md) measured five kernels on one Xeon machine. Flow and Rust were close on Fibonacci, matrix multiply and spectral norm. Rust took 0.0574 seconds on N-body against Flow's 0.0866; Flow took 0.0190 seconds on Mandelbrot against Rust's 0.0313. These are historical workload medians, excluding compilation and startup. They cannot establish a general ranking or today's results.

Rust is a strong default for a native product that depends on ownership checking, established crates and broad tooling. Flow merits a focused trial when state evolution, units or effect boundaries make the model easier to inspect and maintain. A useful trial keeps the numerical workload and deployment target fixed, then measures development effort, runtime, failures and integration cost. The evidence currently supports workload-specific choices; an overall date when Flow would surpass Rust remains unsupported.

## Zig

Flow and Zig both appeal to developers who want native code and control over allocation. Their strongest abstractions differ. Zig makes compile-time programming and explicit library interfaces central. Flow gives state evolution and effects dedicated language forms. A useful comparison asks which approach makes a particular program easier to maintain, test and deploy.

### Models and compile-time programming

For a damped oscillator, Zig can use a struct holding position and velocity, a derivative function, and a reusable integration routine. Flow can declare the state and equations directly in a `flow` block. Flow's [model chapter](book/07-from-updates-to-flows.md) explains the generated initializer and step operation and separates the equations from solver selection.

Zig's `comptime` supports compile-time values, functions, type construction and reflection. A numerical library can specialize a solver for a known state type or dimension. That gives library authors substantial room to build domain abstractions. Flow's model syntax can make an equation easier to recognize across projects, while a Zig library gives its author control over the representation and API. See Zig's [compile-time programming overview](https://ziglang.org/learn/overview/).

Neither spelling determines solver quality. Compare the same equations, precision, step size and method. An explicit Euler loop and an RK4 implementation perform different work and have different accuracy. For a changing simulation, measure the effort to add state, change a solver and inspect an instability, alongside runtime.

### Allocation and resource ownership

Zig's standard-library convention makes an allocator an explicit input to operations that allocate. A caller can choose a fixed buffer, arena or general allocator. Its design also supports programs without libc or a heap allocator. The [Zig design rationale](https://ziglang.org/learn/why_zig_rust_d_cpp/) explains why allocator choice belongs to application and library code.

Flow also uses [manual memory management](library/memory.md), including typed allocation helpers and arenas. Its current helpers often expose allocation failure as `null`. Applications must release successful allocations or transfer ownership explicitly. An arena can simplify bulk cleanup in either language, but every retained pointer still needs a valid lifetime.

Zig's language reference requires APIs to document ownership and lifetime. Flow adds selected compiler checks through [lifetime domains](language/lifetime-domains.md), including some shorter-to-longer lifetime escapes. Flow's document also lists untracked cases, such as intra-function use after arena reset. Neither manual allocation nor an arena establishes a complete memory-safety guarantee. See Zig's [memory and lifetime rules](https://ziglang.org/documentation/0.17.1/#Memory).

### Runtime checks and errors

Zig distinguishes Debug, ReleaseSafe, ReleaseFast and ReleaseSmall. Debug and ReleaseSafe enable runtime safety checks by default; the performance-oriented modes disable them by default. This changes the behavior of certain invalid operations and must be recorded in any benchmark. The [Zig overview](https://ziglang.org/learn/overview/) documents the mode distinction.

Zig's error unions combine a value with an error set. `try` propagates failure, `catch` handles it, and `errdefer` schedules cleanup specifically for an error exit. These mechanisms help a library report allocation or I/O failure while keeping cleanup near acquisition. See the [Zig error reference](https://ziglang.org/documentation/0.17.1/#Errors).

Flow's [effects and capabilities](effects-showcase.md) address which operations a function may request and which implementation handles them. Error propagation and effect handling overlap in some designs, but a handler still needs a specified failure policy. For a callback, Flow's [`@rt_safe`](library/rt-safety.md) rejects documented allocation, blocking and I/O paths. It does not prove a worst-case execution time.

### I/O and concurrency

A current comparison must account for Zig's I/O interface. Zig 0.16.0 introduced an explicit `Io` parameter for I/O and other operations involving blocking or nondeterminism. The release documents a threaded implementation and an experimental evented implementation, with futures, task groups and cancellation. An asynchronous operation can run synchronously when the supplied implementation has no concurrency mechanism. These are library capabilities independent of the status of older `async` language syntax. See the [official 0.16.0 release notes](https://ziglang.org/download/0.16.0/release-notes.html).

Flow instead declares effects in function signatures and selects capabilities with scoped handlers. Its [async documentation](language/async-effects.md) distinguishes OS-thread, fiber and simulated implementations, and records incomplete continuation and I/O paths. Both designs support substituting implementations. Zig makes the I/O dependency an explicit value; Flow's handlers supply it through the effect mechanism. Test cancellation, resource cleanup and task lifetime in the actual selected runtime before choosing either for a service.

### C interoperability and deployment

Zig supports C-compatible exports and translated C interfaces. Its tooling has changed: the 0.16 release notes document moving C imports into build-system translation. Pin the compiler version and use its corresponding documentation when integrating headers. C pointer ambiguity and ownership still require attention. The [Zig release notes](https://ziglang.org/download/0.16.0/release-notes.html) explain the migration.

Flow's C backend and [export ABI](language/export-abi.md) offer a direct route into a C application. Zig offers an integrated build graph for executables, libraries, generated files and tests, including target-specific configurations. Its [build-system guide](https://ziglang.org/learn/build-system/) documents these operations. Flow's portable C output remains dependent on a working downstream compiler, libraries and runtime for the chosen target.

### Performance evidence and adoption

The [recorded Flow benchmark report](../benchmarks/RESULTS.md) contains no Zig measurements. It supports no runtime, binary-size or build-latency ranking between them. A comparison should record Zig's safety mode, backend and CPU settings alongside Flow's C compiler settings, and include equivalent checks on both sides.

Zig is a strong candidate when explicit allocators, compile-time specialization and integrated cross-target builds match the project. Flow is worth testing when equations and checked effect boundaries dominate the source. Both require version-aware adoption; neither a long feature list nor repository activity proves low maintenance cost.

### Evidence still needed

A matched simulation and I/O workload should measure correctness, memory, cold and incremental builds, and operational behavior. There is no evidence here for a date when Flow would overtake Zig, or for a predictable conversion from funding into that outcome.

## Go

Go is a strong default for a network service whose requirements fit its standard library and deployment model. Flow offers explicit native memory control, model declarations and selectable effect handlers. Its service runtime needs assessment at the level of cancellation, networking and operations, alongside the language syntax.

### Concurrency and scheduling

A Go `go` statement starts a goroutine. The runtime multiplexes goroutines over OS threads; channels and `select` provide coordination. `GOMAXPROCS` controls simultaneous Go execution, with current defaults considering available CPU resources. This gives applications a common runtime model. [Effective Go](https://go.dev/doc/effective_go#goroutines), [runtime documentation](https://pkg.go.dev/runtime#GOMAXPROCS).

Flow's current [async library](../lib/stdlib/async.flow) defines `Async` operations for spawn, join and delay, with simulated, OS-thread and fiber handlers. The [fiber runtime](../runtime/flow_fiber.c) has cooperative M:N scheduling and work-stealing deques. `NetpollAsyncIO` uses kqueue or epoll and can park a fiber during polling. Blocking operations and CPU work must still be evaluated against the chosen handler. A handler switch alone cannot make an arbitrary blocking library call fiber-aware.

There is also an API difference. Flow's public `Async.spawn` accepts a registered task ID; Go's `go` statement can call a function directly. The Flow library contains demonstration fallback behavior for unregistered tasks. `SimulatedAsync` performs no background work and returns a deterministic stand-in value from `join`. It is useful for examples, but equivalent behavior requires a test implementation that models the actual application. See [Async via Effects](language/async-effects.md).

Flow's [concurrency library](../lib/stdlib/concurrent.flow) separately provides generic `Chan<T>`, typed channels, OS threads and synchronization helpers. Its pthread-backed channels and the runtime's fiber channels have different implementations. Benchmark results for one should not be attributed to the other.

### Request lifetime and cancellation

Consider an HTTP request that starts two downstream calls and must stop work when the client disconnects. In Go, propagate the request's context, create a deadline where needed, and ensure workers observe cancellation. `context.Context` carries deadlines and a cancellation signal. Cancellation is cooperative: code must act on that signal and release resources. Returning from the parent function alone does not terminate every goroutine. [Context documentation](https://pkg.go.dev/context).

Flow can make an asynchronous operation explicit in an effect row and substitute an implementation through a capability. The current `Async` interface does not expose a corresponding general cancellation operation. Automatic cancellation of child tasks on scope exit therefore needs a separately established contract; `handle` by itself is insufficient evidence. Flow's [effects chapter](book/12-effects-and-concurrency.md) documents tail-resumptive handlers and distinguishes the supported async runtime from general delimited-continuation proposals.

For a service evaluation, test timeout propagation, bounded queues, partial failure and shutdown with work in flight. Those cases often determine whether a runtime fits better than a channel syntax example does.

### Memory and latency

Go's garbage collector simplifies shared object lifetimes. Collection consumes CPU and memory headroom, but Go performs much of its tracing concurrently. Its official guide describes short global pauses, allocation assists and scheduling effects, together with `GOGC` and memory-limit tuning. A blanket claim that Go has unpredictable long pauses misrepresents that design. [Go GC guide](https://go.dev/doc/gc-guide).

Flow's C path can use explicitly managed or arena-backed storage and avoid tracing-GC work. That shifts responsibility toward allocation policy and correct lifetimes. Allocator contention, locks, page faults and scheduler delays still affect latency. Flow's [lifetime-domain checks](language/lifetime-domains.md) have defined coverage and gaps; [real-time checks](library/rt-safety.md) restrict particular operations but cannot establish a worst-case deadline for arbitrary code.

Measure tail latency, resident memory and CPU under the same load, including overload. GC behavior is one design property. Service performance needs workload measurements.

### Errors, resources and races

Go commonly returns an `error` alongside results. `defer` schedules cleanup when a function returns, which works well for files, locks and cancellation functions. GC does not replace explicit resource management. The language also defines panic and recovery, with different behavior from ordinary error returns. [Go specification](https://go.dev/ref/spec#Defer_statements), [Effective Go: errors](https://go.dev/doc/effective_go#errors).

Flow's effect declarations identify operations and their implementations. They do not automatically define an application's failure recovery, ownership or cleanup rules. Those remain part of the chosen API.

Neither channels nor effect annotations make unrelated shared writes race-free. Go integrates a dynamic race detector through `go test -race`; it detects races on executed paths. Flow documents its own runtime hooks and supported ThreadSanitizer builds. Compare instrumentation coverage and test workloads before claiming equivalent assurance. [Go race detector](https://go.dev/doc/articles/race_detector), [Flow concurrency chapter](book/12-effects-and-concurrency.md#128-races-and-determinism).

### Services, tooling and integration

Go's standard `net/http` package includes clients, servers, timeouts and graceful shutdown. Its module tooling and diagnostics support routine dependency management, profiling and execution tracing. [HTTP package](https://pkg.go.dev/net/http), [modules](https://go.dev/doc/modules/managing-dependencies), [diagnostics](https://go.dev/doc/diagnostics).

Flow has networking code and runnable server examples, but a small HTTP benchmark does not establish the protocol coverage or operational behavior of `net/http`. Flow's C export path is useful for native integration. Go can call C through cgo, with documented pointer-lifetime rules and additional toolchain requirements. [Flow export ABI](language/export-abi.md), [cgo documentation](https://pkg.go.dev/cmd/cgo).

### Performance evidence and adoption

The shared October CPU chart contains no Go result. A separate [August 2026 concurrency report](../benchmarks/concurrency/RESULTS.md) records promising Flow fiber microbenchmarks and a Go lead in its loopback HTTP test. Its approximate timings and limited environment metadata justify treating it as historical exploratory evidence. Its forced single-worker ping-pong test cannot establish multicore service performance.

For an established Go service, start with one workload where native integration or controlled allocation matters. Require matching request semantics, operational tests and repeatable measurements before expanding that boundary. Funding could support this work; the existing evidence cannot assign a date when Flow becomes a generally better service platform.

## Python

Python is a strong choice for exploration, automation and applications built around existing packages. Flow targets typed native implementations, with dedicated syntax for state evolution and effects. A useful comparison separates three workloads: Python-level loops, Python calls into native libraries, and complete applications that include startup, conversion and deployment costs. [Python extensions](https://docs.python.org/3/extending/index.html), [Flow execution](language/flow-run.md).

### Expressing the same model

A Python decay model can be a function computing `-rate * value`, passed to a numerical solver. SciPy's `solve_ivp` accepts a derivative function, initial state and time interval, with explicit solver and tolerance choices. Flow's `flow` declaration places state, parameters and derivative equations together and generates the stepping functions. Its [evolution chapter](book/07-from-updates-to-flows.md) documents solver selection and consistent pre-step evaluation of coupled derivatives. [SciPy initial-value solvers](https://docs.scipy.org/doc/scipy/reference/generated/scipy.integrate.solve_ivp.html).

Both approaches can keep the mathematical model readable. Flow makes the declaration a compiler-recognized construct. Python gives the model access to established solvers, analysis tools and interactive inspection. Compare equal numerical work: the same integrator, precision, tolerances, initial conditions and outputs. A fixed-step Euler loop and an adaptive stiff solver solve different computational problems even when they share an equation.

### Types, memory and errors

Python objects carry runtime types. Type annotations support external checkers and editors; Python's runtime does not enforce those annotations. Flow checks declared types during compilation and exposes fixed-width numbers, explicit mutation and native layouts. This catches certain mismatches earlier while placing representation decisions directly in the source. [Python typing](https://docs.python.org/3/library/typing.html), [Flow types](book/08-types-and-declarations.md).

Python manages object lifetime. CPython uses reference counting with cyclic-garbage collection, although implementation details and reclamation timing vary. Flow has no garbage collector and exposes pointers, spans and explicit allocation. Its memory documentation states that raw-pointer operations cannot generally prove bounds, alignment or liveness. Python's managed object model and Flow's storage control carry different obligations for the programmer. [Python data model](https://docs.python.org/3/reference/datamodel.html), [Flow memory](book/10-memory-and-lifetimes.md).

Python exceptions propagate failure until handled, with `try`, `except` and `finally` supporting recovery and cleanup. Flow documents explicit result values and typed effects with scoped capability handlers. A handler can replace a clock or logging implementation for testing. It does not automatically supply Python-compatible exception behavior, memory safety or process isolation. [Python exceptions](https://docs.python.org/3/tutorial/errors.html), [Flow results](book/06-pipelines-and-results.md), [Flow effects](effects-showcase.md).

### Performance and the package boundary

The [2026-10-03 benchmark report](../benchmarks/RESULTS.md) compares the same five scalar algorithms in Flow and plain CPython 3.12.13 on one Xeon machine. Flow took 0.0403 seconds for naive matrix multiplication; CPython took 7.7846. The report excludes compilation and process startup and uses five timed repetitions after a warmup.

That result describes plain loops. NumPy's `matmul` uses optimized BLAS where possible, and Python extensions can execute native code without interpreter overhead in their inner loops. A comparison against NumPy must include its algorithm, thread count, dtype and memory layout. The existing scalar result cannot rank Flow against optimized Python applications. [NumPy matrix multiplication](https://numpy.org/doc/stable/reference/generated/numpy.matmul.html), [CPython extension interface](https://docs.python.org/3/extending/index.html).

Flow already offers two integration routes. `flow python` builds a CPython extension wheel for supported scalar and string signatures. Its documented exclusions include pointers, spans, arrays, callbacks and public structs with fields. For compatible bulk buffers, Python can consume Flow's separate C ABI through a wrapper. These routes have different contracts. [Python target](python-target.md), [FFI boundary audit](language/ffi-boundary-audit.md).

A zero-copy handoff requires a compatible contiguous layout, matching element size and alignment, and a valid lifetime. A transposed or strided NumPy view may require an explicit copy. Batch work into one native call where possible, and measure conversion and dispatch costs. A generated wrapper cannot make an invalid pointer safe; Python's `ctypes` documentation explicitly warns that incorrect native calls can corrupt memory. [Flow buffer ABI](language/ffi-buffer.md), [ctypes](https://docs.python.org/3/library/ctypes.html).

### Concurrency and timing

Python's `asyncio` provides coroutines and event-loop APIs for concurrent I/O. CPython also has optional free-threaded builds starting with 3.13. Some extension modules can re-enable the GIL, so concurrency claims must identify the interpreter build and dependencies. The blanket claim that Python cannot run threads in parallel is inaccurate. [asyncio](https://docs.python.org/3/library/asyncio.html), [free-threaded Python](https://docs.python.org/3/howto/free-threading-python.html).

Flow provides effect-backed thread and fiber implementations with documented blocking and scheduling limits. Its explicit storage and real-time checks can suit a native audio callback, but application deadlines still require runtime measurement. Compare actual cancellation, scheduling, allocation and latency behavior rather than counting concurrency keywords. [Flow async behavior](language/async-effects.md), [real-time safety](library/rt-safety.md).

### Workflow, deployment and adoption

Python lets a developer inspect data and change code without a native compilation step. Flow's deployment path includes compilation through C; its [cold-start tooling](language/cold-start.md) separately measures compilation and execution. Native execution can benefit repeated runs, while compile latency matters during iteration. Neither measurement substitutes for the other.

Python applications need an appropriate interpreter and dependencies. Binary extensions add platform and ABI packaging requirements; wheels make those artifacts distributable. Flow-generated wheels inherit those requirements. [Packaging binary extensions](https://packaging.python.org/en/latest/guides/packaging-binary-extensions/).

A realistic adoption path keeps Python's analysis and orchestration, profiles a costly operation, and moves a well-defined kernel or model into Flow. Retain a Python reference, compare results, then measure the entire call including copies. A full rewrite needs evidence that maintaining the new implementation is cheaper than the existing package-based solution. Funding could improve Flow's libraries and tooling; it cannot by itself establish a date when Flow would replace Python's ecosystem.

## Julia

Julia is a strong choice for scientific work that benefits from its numerical packages, interactive tools and extensible type system. Flow is worth evaluating for a bounded model deployed as a native component, particularly when its state equations and C interface describe most of the required system. The comparison depends heavily on the solver and deployment requirements.

### Equations and scientific abstractions

For the decay equation `dy/dt = -k*y`, Flow declares `y` as state and `k` as a parameter, then generates initialization and stepping functions. Its [evolution chapter](book/07-from-updates-to-flows.md) separates the equation from the solver. Current flow-block lowering accepts Euler and RK4 as solver methods. [Flow compiler source](../compiler/src/flow_blocks.flow).

Julia can represent the derivative with an ordinary function and solve an `ODEProblem` through SciML. Its ecosystem also supports a declarative approach: ModelingToolkit represents equations symbolically, composes models and performs transformations before numerical solution. Flow's equation syntax therefore overlaps with capabilities already available through Julia packages. The distinction is where the representation lives and which transformations and deployment paths each implementation supports. [ModelingToolkit documentation](https://docs.sciml.ai/ModelingToolkit/stable/).

For a small fixed-step model, Flow's declarations can be a compact implementation. For a stiff system, differential-algebraic equations, event handling or parameter estimation, inspect the available algorithms before choosing a language. DifferentialEquations.jl documents a broad solver selection with explicit recommendations for stiffness, accuracy and problem structure. [ODE solver documentation](https://docs.sciml.ai/DiffEqDocs/stable/solvers/ode_solve/).

### Accuracy is part of performance

A fixed number of steps is an incomplete benchmark when methods have different error behavior. Compare equal accuracy on the same equations, initial conditions, time interval and output requirements. For an adaptive solver, record absolute and relative tolerances, rejected steps, event handling and the returned solution's error against a suitable reference. SciML's solver options distinguish tolerances, adaptivity and output-saving behavior. [Common solver options](https://docs.sciml.ai/DiffEqDocs/stable/basics/common_solver_opts/).

A simple Euler loop may finish sooner while producing an unacceptable result. Conversely, saving a dense solution can add work absent from a final-state-only Flow program. The benchmark contract should state which result the application needs.

Flow's separate [dynamics DSL](language/dynamics-dsl.md) has a documented envelope for its shipped genetic-analysis path: two-state, single-input, single-output systems. That specific implementation should not be presented as covering SciML's full numerical scope.

### Types, dispatch and specialization

Julia chooses a method using the types of all arguments. This multiple-dispatch model lets packages extend common operations for new numerical types and representations. Julia also specializes compiled code for concrete argument types. Method ambiguity and unintended dispatch remain design concerns as interfaces grow. [Julia methods manual](https://docs.julialang.org/en/v1/manual/methods/).

Flow's [type system chapter](book/08-types-and-declarations.md) documents explicit types, generics, traits and overloads; generic functions and structs are monomorphized for used concrete types. These support native abstractions with a different extension model. Evidence for individual features does not establish equivalence to Julia's multiple-dispatch ecosystem.

Julia performance depends on inference and representation. Type-stable functions, concrete fields and preallocated outputs can avoid dynamic dispatch and unnecessary allocation in hot code. Dynamic language semantics do not imply that every numerical operation is interpreted. [Julia performance tips](https://docs.julialang.org/en/v1/manual/performance-tips/).

### Compilation, memory and concurrency

Julia's first execution can include loading and compilation work. Later calls may use compiled specializations. Its performance guide discusses precompilation and reducing time to first execution. Report cold startup, first-result latency and steady-state throughput separately. Flow's C backend incurs translation and C compilation before execution; those stages also belong in an edit-to-result measurement. [Julia performance tips](https://docs.julialang.org/en/v1/manual/performance-tips/), [Flow benchmark method](../benchmarks/RESULTS.md).

Julia manages heap objects through its runtime and garbage collector. Reducing allocation can matter for both throughput and latency. Flow provides explicit pointers, spans and arenas; that control carries lifetime and bounds obligations. Flow's [memory chapter](book/10-memory-and-lifetimes.md) explicitly describes unsafe pointer arithmetic. Neither model removes the need to measure memory behavior under the intended workload.

Julia supports tasks and multithreaded execution, and its documentation makes the programmer responsible for data-race freedom. Flow's parallel loops similarly require disjoint writes or synchronization. [Julia threading manual](https://docs.julialang.org/en/v1/manual/multi-threading/), [Flow concurrency chapter](book/12-effects-and-concurrency.md).

### Differentiation and deployment

SciMLSensitivity supplies forward and adjoint sensitivity methods for differential-equation solvers. Its supported equation and differentiation combinations must be checked for the problem. [SciMLSensitivity documentation](https://docs.sciml.ai/SciMLSensitivity/stable/). Flow offers dual-number operations and gradient-generation tools with documented input restrictions. The presence of those tools alone does not establish equivalent differentiation through every solver. [Flow autodiff](library/autodiff.md).

Julia can call C and Fortran, and PackageCompiler can produce application bundles and C-callable libraries. Those bundles include supporting Julia libraries and have relocatability requirements. Julia provides deployment paths with runtime packaging constraints. [Julia foreign calls](https://docs.julialang.org/en/v1/manual/calling-c-and-fortran-code/), [PackageCompiler apps](https://julialang.github.io/PackageCompiler.jl/stable/apps.html), [PackageCompiler libraries](https://julialang.github.io/PackageCompiler.jl/stable/libs.html).

Flow's [C export ABI](language/export-abi.md) may fit a small library embedded in an existing application. Compare the complete dependency bundle, initialization cost and supported targets. Julia's project environments and manifests also support reproducible package selection. [Pkg environments](https://pkgdocs.julialang.org/v1/environments/).

### Evidence and choice

The recorded Flow CPU benchmark contains no Julia implementation. It cannot establish either language's numerical speed advantage. For research relying on advanced solvers or sensitivity analysis, Julia's existing packages are a substantial reason to choose it. For a compact model with fixed deployment constraints, Flow deserves a matched implementation trial. Funding could improve that path, but an overtaking date needs a defined workload and repeated accuracy-controlled measurements.

## Mojo

Mojo combines native programming, ownership and compile-time specialization with Python interoperability. Its accelerator libraries expose GPU execution and memory management. Flow offers a portable C path and dedicated declarations for evolving systems, alongside experimental MLIR and GPU work. The overlap is substantial, but a shared interest in numerical computing does not establish equivalent supported targets or library coverage. [Mojo manual](https://mojolang.org/docs/manual/), [Flow stability](../STABILITY.md).

### Programming model and specialization

A scalar decay model in Mojo can use a struct for state and an ordinary function or method for its derivative and update. A generic solver can take that model as an input. Flow's `flow` declaration groups state, parameters and evolution equations, with generated initialization and stepping functions. Its [evolution chapter](book/07-from-updates-to-flows.md) separates the equation from solver selection.

The practical comparison is how easily a developer can change the model, test numerical properties and deploy it. A short Flow declaration can reduce repeated model plumbing. Mojo's compile-time parameters can specialize reusable functions and types for inputs known during compilation. Values as well as types can be parameters, which is useful for vector widths, dimensions and kernel configuration. [Mojo parameterization](https://mojolang.org/docs/manual/parameters/), [compile-time evaluation](https://mojolang.org/docs/manual/metaprogramming/comptime-evaluation/).

Flow also monomorphizes generic code and supports units of measure, while its [types chapter](book/08-types-and-declarations.md) describes trait-driven dispatch as partial across backends. Mojo's [trait system](https://mojolang.org/docs/manual/traits/) provides constraints for generic code. Compare the specific abstraction required by a numerical library before assuming that similar syntax supports the same designs.

### Ownership and lifetime behavior

Mojo's ownership model gives a value one owner, supports mutable and immutable references, and tracks initialization and transfer. It can destroy a value after its last use while extending lifetimes for live references. Unsafe APIs remain the programmer's responsibility. These rules affect resource wrappers and buffer lifetimes as much as ordinary local variables. [Mojo ownership](https://mojolang.org/docs/manual/values/), [lifetimes and origins](https://mojolang.org/docs/manual/values/lifetimes/).

Flow uses value semantics for records, explicit pointers and borrowed spans. Its lifetime-domain checks express application-specific boundaries such as callback and request storage. They are opt-in and cover selected annotated storage and call paths. Intra-function arena resets still require lifetime discipline. Raw-pointer safety remains an obligation. An effect annotation or successful GPU compile does not discharge that obligation. [Flow memory](book/10-memory-and-lifetimes.md), [lifetime domains](language/lifetime-domains.md).

Both systems need careful review at foreign interfaces. Mojo documents interop safety separately because external code can invalidate assumptions made by the compiler. Flow's C ABI similarly requires correct layouts, ownership and lifetime management. [Mojo interop safety](https://mojolang.org/docs/manual/interop/safety/), [Flow export ABI](language/export-abi.md).

### Effects, errors and execution

Mojo supports typed `raises` signatures and error handling with `try` and `except`. Its documentation describes errors as alternate return values and explains when type information is preserved or erased. Flow's effect rows and capability handlers let a call chain request typed operations under a selected implementation. Error propagation and scoped effect handling have different semantics; one should compare the actual API contract and failure path. [Mojo errors](https://mojolang.org/docs/manual/errors/), [Flow effects](effects-showcase.md).

GPU submission also carries execution semantics. Mojo's `DeviceContext` queues work on a stream, manages buffers and exposes synchronization before the CPU accesses results. Buffer lifetime must cover queued work. A timed kernel launch can finish before the GPU computation does, so benchmark boundaries must include the required synchronization. [Mojo GPU fundamentals](https://max.modular.com/gpu/fundamentals/).

### Accelerator support and deployment

Mojo's documented GPU path uses MAX and supports vendor APIs for NVIDIA, AMD and Apple hardware. The compatibility page separates device support from built-in kernel coverage and warns that coverage is incomplete. Driver versions and device-specific operations still matter. [Hardware compatibility](https://max.modular.com/gpu/hardware-compatibility/).

Flow's [GPU pipeline](gpu/lowering-pipeline.md) distinguishes generated artifacts from executed tests. Its recorded local paths run SPIR-V, Metal and MLX kernels on Apple GPUs; PTX, cubin and AMDGPU artifacts are generated or checked without being run in that documented environment. That is materially less evidence than executing equivalent workloads on each vendor's device. The [stability policy](../STABILITY.md) keeps MLIR and GPU surfaces experimental.

For host deployment, Mojo's current requirements include Linux and Apple-silicon macOS; Windows development uses WSL. Flow's C backend depends on a suitable C toolchain and runtime support for the target. Neither compiler's architecture alone guarantees that a particular application builds and behaves correctly on a new platform. [Mojo requirements](https://mojolang.org/docs/requirements/), [Flow targets](book/16-targets-and-distribution.md).

### Python integration and adoption

Mojo can call Python through CPython and expose Mojo code to Python. Operations on `PythonObject` retain interpreter overhead. Its documented NumPy span conversion requires a one-dimensional, C-contiguous array with a matching fixed-width dtype, and the owner must stay alive. Integration provides access to existing libraries; calling a Python function does not automatically compile that function into a native Mojo kernel. [Python from Mojo](https://mojolang.org/docs/manual/python/python-from-mojo/), [Mojo from Python](https://mojolang.org/docs/manual/python/mojo-from-python/).

Flow's generated Python-wheel target handles a narrower scalar/string boundary. Bulk buffers use the separate C ABI and its layout checks. [Python target](python-target.md), [FFI audit](language/ffi-boundary-audit.md).

There is no matched Mojo result in Flow's [historical benchmark corpus](../benchmarks/RESULTS.md). A useful evaluation would implement the same model or kernel, use identical precision and tolerances, include transfers and compilation separately, and run on the intended device. Mojo is a strong candidate for specialized kernels integrated with its accelerator stack. Flow merits a trial where model declarations and C deployment reduce application work. Claims about an eventual overall winner require evidence beyond release pace or funding.

## Rattle

Rattle is Anthropic's Rust-like language for verified systems programs. Flow's main user-facing strengths are typed models, state evolution, effects and native compilation. Rattle sets a more extensive verification objective. Flow has useful bounded checking work, but the available evidence does not establish equivalent general guarantees.

This comparison describes the published research preview and Flow's reviewed source baseline. Rattle's [upstream README](https://github.com/anthropics/rattle) says the preview is unmaintained, unaudited and unsuitable for production use.

### What the programmer writes

Rattle uses ownership, borrowing, structs, traits and other Rust-like constructs. A function can state preconditions with `requires` and postconditions with `ensures`. These propositions use AnTT, the accompanying proof language. The compiler generates obligations; automation handles some, and other cases need proofs. A contract such as "the result is the larger input" describes functional behavior beyond memory safety. Contracts still need human review: a proof establishes the statement supplied. The [Rattle guide](https://github.com/anthropics/rattle/blob/main/rattle/docs/GUIDE.md) explains the code, specifications and proof layout.

Flow's `flow` declaration captures a numerical model and its evolution law. Its [effects](effects-showcase.md) describe operations a function can request and handlers that supply them. These constructs can improve structure and testability. Describing a differential equation in source does not prove that its numerical integration is accurate or that the generated binary implements the intended mathematics.

### Where Rattle's proof applies

Rattle's contracts are interpreted over MIR, its intermediate representation. Its backend theorem carries that semantics to executable bytes for the supported program class without foreign code. Source-to-MIR lowering remains trusted for correctness. Consequently, verifying the produced MIR cannot independently establish that the frontend understood the programmer's source correctly. The compiler itself is self-hosted, but its executable also includes trusted components. These boundaries are stated in the [Rattle compiler README](https://github.com/anthropics/rattle/blob/main/rattle/README.md).

This distinction matters when comparing claims. Parser acceptance, a successful build, repeated bootstrap output, test parity and a semantics-preservation proof establish different things. A serious comparison must name the exact source, transformation, executable and assumptions covered by each result.

### Trusted components and limits

Rattle trusts its frontend, AnTT integration, semantic definitions, build driver and bootstrap. Its processor and Linux models are tested against systems; their correspondence to actual hardware and kernels is assumed. Verified programs can still exhaust resources. Timing, memory consumption and side-channel properties are outside the stated guarantee. The [threat model](https://github.com/anthropics/rattle/blob/main/rattle/docs/THREAT_MODEL.md) describes these limits.

Foreign code is a separate boundary: foreign function contracts become assumptions, and the resulting verification ends at MIR. The executable's foreign code and downstream handling remain trusted. Upstream also documents known soundness and tooling gaps. These limits belong beside every guarantee attributed to the research preview. See the same [threat model](https://github.com/anthropics/rattle/blob/main/rattle/docs/THREAT_MODEL.md).

AnTT's [README](https://github.com/anthropics/rattle/blob/main/antt/README.md) distinguishes its fast checker from a slower kernel and explains which surrounding components remain trusted. It also states that its elaborator must produce the intended proposition. Calling a system a proof assistant therefore leaves important questions about the checker, statement translation, cache and host toolchain.

### What Flow checks today

Flow's [`vs_bool_theorem`](third-party/flow-verify.md#boolean-theorems-from-source) extracts a restricted Boolean obligation and compares it with an independent reading of the source before evaluating its truth table. The [regression suite](../tests/scripts/vs_bool_theorem.flow) includes true claims, refuted claims and rejected unsupported inputs. A successful result covers the admitted Boolean assertion. Ordinary compilation erases proof statements before code generation.

Flow also has [finite scalar and executable-checking experiments](research/verified-synthesis-baseline.md). Their results bind particular sources, contracts, intermediate representations or machine fragments, with explicit domains and trusted components. For example, the [authored loop profile](../tests/scripts/fixtures/vs_authored_loop/README.md) admits a constrained byte-bounded loop and checks the source, typed MLIR and raw LLVM behavior over its finite inputs. Its documented claim ends at raw LLVM for that profile. Other profiles reach selected executable symbols, each with their own scope.

Those are substantive checks. They do not establish general Flow source-to-machine correctness, arbitrary pointer safety, unrestricted loop termination or a verified optimizer. The [Rattle-class roadmap PR](https://github.com/flooooooooooow/flow/pull/2029) tracks the broader work. Its linked draft dependency stack, including [typed import obligations](https://github.com/flooooooooooow/flow/pull/2131) and [typed loop obligations](https://github.com/flooooooooooow/flow/pull/2135), must be evaluated as proposals until reviewed and merged.

### Effects, targets and the development workflow

Flow already exposes typed effect operations and scoped handlers. Rattle can describe I/O and termination through contracts; upstream lists a unified surface effect system as an open design question. Rattle's current supported verification target is x86-64 Linux. Flow's [platform contract](../PLATFORMS.md) covers a broader native deployment effort, while its [stability policy](../STABILITY.md) distinguishes production and experimental surfaces. Target coverage and proof coverage are separate dimensions. See [Rattle's stated scope](https://github.com/anthropics/rattle).

Rattle uses Bazel to organize code, specifications and proofs. Its guide describes incremental checking for development and a full build for whole-program verification. An unproved build carries no verification guarantee. Flow's normal development loop centers on compilation, executable tests and selected checking tools. Comparing iteration speed must include the work each loop performs and the guarantee it returns. See the [Rattle build workflow](https://github.com/anthropics/rattle/blob/main/rattle/docs/GUIDE.md).

### Performance and adoption

Rattle states goals of tenfold faster debug compilation than Rust and incremental edit-to-binary latency below 100 milliseconds. Its published application examples include preliminary performance claims. These are upstream goals and measurements, with different workloads from Flow's [historical kernel report](../benchmarks/RESULTS.md). There is no matched Flow/Rattle corpus here, so a shared speed ranking would be unsupported. See the [Rattle README](https://github.com/anthropics/rattle).

Rattle is a substantial reference for verification research. Flow is worth evaluating for deployed numerical and audio models where its existing source constructs help. Funding could expand either project's engineering capacity, but a credible parity forecast needs accepted proof obligations, a measured implementation rate and independent validation. Commit volume cannot supply that missing evidence.

## Blood

[Flow vs Blood](comparisons/blood.md) sets Blood's eleven published examples beside the Flow programs that do the same jobs. The [RGBA comparison](comparisons/blood.md#jpeg-with-identical-rgba-output-on-linux) measures both 4K JPEG fixtures with byte-for-byte checks.

## Funding and outlook

Funding could support dedicated compiler work, independent verification, library maintenance and users deploying real applications. Flow could outperform alternatives on particular workloads. Becoming the preferred language across runtime speed, build latency, correctness and ecosystem breadth is a much larger claim. There is no single score or supported date for that outcome.

A useful funding plan would choose a workload and acceptance test first: for example, repeatable DSP deadline performance, a specified proof guarantee, or faster edit-to-result latency for a real application. Track engineer time, compute cost, regressions and external adoption alongside delivery. More commits alone do not measure workflow efficiency.

![Four complete weekly integration counts in Flow main. Activity varies rather than increasing steadily.](assets/comparisons/activity.svg)

| Complete UTC week | First-parent commits |
| --- | ---: |
| Nov 29 to Dec 5 | 49 |
| Dec 6 to Dec 12 | 90 |
| Dec 13 to Dec 19 | 37 |
| Dec 20 to Dec 26 | 84 |

The chart counts first-parent commits in four complete UTC weeks ending 2026-12-27, from repository history at `80b7bd863961c18f5cfce733323c7aef130b1398`. It measures integration activity. Commit size, review quality and effort vary, and some commits are generated updates. This history does not establish positive acceleration in useful work per hour or per unit cost.

![Illustrative six-period integration scenarios: half the recent rate, a constant recent rate, and an assumed ten percent increase per period. The curves show conditional integration volumes.](assets/comparisons/scenarios.svg)

| 28-day periods | Half rate | Constant rate | Assumed +10% each period |
| --- | ---: | ---: | ---: |
| 0 | 0 | 0 | 0 |
| 1 | 130 | 260 | 260 |
| 2 | 260 | 520 | 546 |
| 3 | 390 | 780 | 861 |
| 4 | 520 | 1040 | 1207 |
| 5 | 650 | 1300 | 1587 |
| 6 | 780 | 1560 | 2006 |

Rounded to whole integrations. The baseline is 260 integrations per 28 days.

The scenario chart starts at zero additional integrations after 2026-12-27. Each period is 28 days. The baseline is the observed count in the preceding 28 days. The lower scenario halves that rate; the upper scenario assumes a 10% increase each period. These multipliers are chosen assumptions. Funding effects and confidence bounds have not been estimated. The data file contains the exact inputs and formulas.

These curves predict a conditional volume of integrations. They cannot predict when Flow will exceed C, Rust, Rattle or another language. A credible forecast needs repeated matched benchmarks, a defined target, a measured improvement rate and evidence that the rate survives larger workloads. Competitors also continue to develop.
