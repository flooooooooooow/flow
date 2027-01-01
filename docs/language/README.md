# Reference

<!-- Retained fragment URLs for earlier editions. -->
<a id="language-reference"></a>
<a id="contents"></a>
<a id="quick-reference"></a>
<a id="variable-declaration"></a>
<a id="function"></a>
<a id="struct"></a>
<a id="control-flow"></a>

Use the specification for language rules. The API index lists exports from the standard library.

<nav class="reference-paths" aria-label="Reference manuals">
<a href="../LANGUAGE_SPEC.md"><strong>Language specification</strong><span>Syntax, semantics and implementation status</span></a>
<a href="../library/stdlib-api.md"><strong>Standard library API</strong><span>Modules, function signatures and source files</span></a>
<a href="../book/appendix-c-command-reference.md"><strong>Command reference</strong><span>CLI options and environment variables</span></a>
<a href="../book/appendix-a-language-card.md"><strong>Quick reference</strong><span>Common forms with short examples</span></a>
</nav>

## Language

| Topic | Look up |
|---|---|
| Syntax | [Keywords](../LANGUAGE_SPEC.md#11-keywords), [operators](../LANGUAGE_SPEC.md#12-operators), [precedence](../LANGUAGE_SPEC.md#42-operator-precedence-highest-to-lowest), [literals](../LANGUAGE_SPEC.md#13-literals), [grammar](grammar.md) |
| Declarations | [Variables](variables.md), [constants](../LANGUAGE_SPEC.md#33-constant-declaration), [functions](functions.md), [structs](../LANGUAGE_SPEC.md#34-struct-declaration), [attributes](../LANGUAGE_SPEC.md#36-attributes) |
| Types | [Primitive and composite types](types.md), [casts](../LANGUAGE_SPEC.md#25-explicit-casts), [units](../LANGUAGE_SPEC.md#26-units-of-measure), [generics](../book/08-types-and-declarations.md#88-generics), [type identity](type-identity.md) |
| Control flow | [Conditions](../LANGUAGE_SPEC.md#52-if-statement), [loops](../LANGUAGE_SPEC.md#54-for-loop), [ranges](ranges.md), [returns](../LANGUAGE_SPEC.md#55-return-statement) |
| Expressions | [Built-ins](../LANGUAGE_SPEC.md#43-built-in-functions), [closures](../LANGUAGE_SPEC.md#44-lambdas--closures), [pipelines](syntax.md#pipelines), [ordering](ordering.md) |
| Modules | [Imports](../LANGUAGE_SPEC.md#71-import-declaration), [exports](../LANGUAGE_SPEC.md#72-export-declaration), [resolution](../LANGUAGE_SPEC.md#74-module-resolution), [namespaces](modules-namespacing.md) |

[Specification index](spec-index.md) · [Language overview](overview.md) · [The Flow Book](../book/README.md)

## Memory and effects

| Task | Look up |
|---|---|
| Pass or borrow data | [Value semantics](value-semantics.md), [spans](spans.md), [pointer operations](../LANGUAGE_SPEC.md#83-pointer-operations), [aliasing](noalias.md) |
| Track storage lifetime | [Lifetime domains](lifetime-domains.md), [region inference](region-inference.md), [real-time summaries](rt-summaries.md) |
| Handle effects | [Effect declarations](../LANGUAGE_SPEC.md#61-effect-declaration), [capabilities](../effects-showcase.md), [continuations](effects-continuations.md), [signature rows](../LANGUAGE_SPEC.md#631-signature-effect-rows) |
| Coordinate work | [Concurrency](../LANGUAGE_SPEC.md#56-concurrency-language--stdlib), [asynchronous effects](async-effects.md), [orchestration](../library/orchestrate.md) |

## Standard library

| Area | Guides |
|---|---|
| Text and data | [Strings and parsing](../library/strings.md), [regex](../library/regex.md), [JSONPath](../library/json-path.md), [byte buffers](../library/bytebuf.md) |
| System interfaces | [Processes](../library/process.md), [HTTP](../library/http.md), [signals](../library/os.md), [memory](../library/memory.md) |
| Numerical work | [Automatic differentiation](../library/autodiff.md), [dynamics](../library/dynamics.md), [BLAS](../blas-bindings.md) |
| Audio | [DSP](../library/audio.md), [audio safety](../library/audio-safety.md), [real-time safety](../library/rt-safety.md) |

[Library guides](../library/stdlib-reference.md) · [All modules and signatures](../library/stdlib-api.md)

## Models and graphics

| Task | Look up |
|---|---|
| Advance a model | [State and evolution](../LANGUAGE_SPEC.md#101-flow--evolves-as--representation), [dynamics](dynamics-dsl.md), [physics](physics-dsl.md) |
| Render a scene | [Shaders](shaders.md), [graphics](graphics.md), [3D graphics](graphics-3d.md) |
| Manage GPU data | [GPU memory](../library/gpu-memory.md), [tensors](../library/gpu-tensor.md), [render jobs](../library/gpu-render.md) |

## Compiler and tools

| Task | Look up |
|---|---|
| Build and run | [Running Flow](flow-run.md), [compiler flags](../book/appendix-c-command-reference.md#compile-and-run), [environment variables](../book/appendix-c-command-reference.md#environment-variables) |
| Diagnose a program | [Testing](testing.md), [debugging](debugging.md), [explainable compilation](explainable-compilation.md), [safety profiles](safety-profiles.md) |
| Choose a backend | [Compilation targets](../LANGUAGE_SPEC.md#9-compilation-targets), [MLIR](mlir-opt-flags.md), [WebAssembly](wasm.md), [eBPF](bpf.md), [Python](../python-target.md) |
| Call native code | [Export ABI](export-abi.md), [FFI buffers](ffi-buffer.md), [C function pointers](c-fnptr-call.md) |
