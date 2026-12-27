# Reference

<!-- Retained fragment URLs for earlier editions. -->
<a id="language-reference"></a>
<a id="contents"></a>
<a id="quick-reference"></a>
<a id="variable-declaration"></a>
<a id="function"></a>
<a id="struct"></a>
<a id="control-flow"></a>

| Look up | Read |
|---|---|
| Language syntax and semantics | [Language specification](../LANGUAGE_SPEC.md) |
| A section of the specification | [Specification index](spec-index.md) |
| Standard-library modules | [Standard-library reference](../library/stdlib-reference.md) |
| Function signatures | [Generated API reference](../library/stdlib-api.md) |
| Command options | [Command reference](../book/appendix-c-command-reference.md) |
| Formal syntax | [Grammar](grammar.md) |

## Language topics

| Topic | Focused guides |
|---|---|
| Values and declarations | [Types](types.md), [enums](enums.md), [methods and traits](traits.md), [variables](variables.md), [functions](functions.md), [type identity](type-identity.md) |
| Expressions and iteration | [Syntax](syntax.md), [ranges](ranges.md), [ordering](ordering.md) |
| Modules | [Imports and exports](modules.md), [namespacing](modules-namespacing.md) |
| Memory | [Value semantics](value-semantics.md), [spans](spans.md), [lifetime domains](lifetime-domains.md), [region inference](region-inference.md) |
| Effects | [Effects and capabilities](../effects-showcase.md), [continuations](effects-continuations.md), [asynchronous work](async-effects.md) |
| Native boundaries | [Export ABI](export-abi.md), [FFI buffers](ffi-buffer.md), [C function pointers](c-fnptr-call.md) |
| Targets | [WebAssembly](wasm.md), [eBPF](bpf.md), [MLIR options](mlir-opt-flags.md) |
| Program diagnosis | [Debugging](debugging.md), [explainable compilation](explainable-compilation.md), [testing](testing.md) |

The specification owns language rules. These guides provide examples and
implementation detail. For an ordered introduction, read
[the Flow Book](../book/README.md). For domain-specific work, use
[Build with Flow](../guides/README.md).
