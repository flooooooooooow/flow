# WASM examples

[Install Flow](https://flooooooooooow.github.io/flow/#getting-started.md) · [WebAssembly gallery](https://flooooooooooow.github.io/flow/wasm/) · [Ecosystem map](https://flooooooooooow.github.io/flow/#ecosystem.md)

Near-term path: **Flow → C|MLIR → emcc (Emscripten) → .wasm + JS**.

`emcc` is optional. Flow→C / Flow→MLIR always works; WASM linking needs Emscripten on `PATH`.

## hello_wasm.flow

```bash
# Native smoke (no emcc)
flow run examples/wasm/hello_wasm.flow
flow run --backend=mlir examples/wasm/hello_wasm.flow

# Flow→C→WASM (+ HTML)
flow wasm examples/wasm/hello_wasm.flow --backend=c

# Flow→MLIR→LLVM→WASM (+ HTML)
flow wasm examples/wasm/hello_wasm.flow --backend=mlir --out build/wasm/hello_mlir

# Documented CI-safe hello script (skips cleanly without emcc)
flow tool scripts/build_wasm_hello.flow
# Optional: FLOW_WASM_FROM_FLOW=1 flow tool scripts/build_wasm_hello.flow
```

See [docs/language/wasm.md](../../docs/language/wasm.md) and `wasm/wasm_demo/`.
