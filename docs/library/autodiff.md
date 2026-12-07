# Autodiff

FLOW currently supports **automatic differentiation as library code**. There is no compiler pass for it yet.

## What exists today

- **Forward mode (dual numbers)**: `lib/stdlib/autodiff.flow`
  - Best when you have **few parameters**
  - Demo: `examples/autodiff_demo.flow`
  - NN training (slow but simple): `examples/neural_network.flow`

- **Reverse-mode helpers (local gradients)**: `lib/stdlib/autodiff_reverse.flow`
  - Best when you have **many parameters**
  - This is not a tape engine yet; it provides primitives like `op_sigmoid` returning value + local derivative.
  - Demo: `examples/neural_network_backprop.flow`

## Gradient Codegen Tools

A prototype tool, `scripts/tools/grad` (written in Flow), can **auto-generate
gradient code** from a scalar loss function. It has two output modes.

### 1. C code generator (`flow tool grad c`)

Generates C code that computes value + gradients using a reverse-mode tape:

```bash
./flow tool grad c scripts/tools/grad/demo.flow f > build/grad_demo.c
clang -O2 build/grad_demo.c -lm -o build/grad_demo
./build/grad_demo 1.0 2.0
```

Supports: `sin`, `cos`, `exp`, `log`, `sqrt`, `sigmoid`, `let` bindings.

### 2. FLOW code generator (`flow tool grad flow`)

Generates **FLOW code** with a gradient struct and function:

```bash
./flow tool grad flow lib/stdlib/nn_xor_loss_clean.flow xor_loss_clean > lib/stdlib/nn_xor_loss_clean_grad.flow
```

Supports:
- All the above primitives
- **Multi-arg function calls** (inlined automatically)

The generated code can be imported and used for NN training:
- Input loss: `lib/stdlib/nn_xor_loss_clean.flow`
- Generated grads: `lib/stdlib/nn_xor_loss_clean_grad.flow`
- Wrapper: `lib/stdlib/nn_autogen.flow`
- Training demo (tourist): `examples/ml/models/mlp_xor.flow`
- Hand-backprop twin: `examples/ml/models/mlp_xor_from_scratch.flow`

### 3. Loops over fixed-size arrays (`--wrt` and `--max-tape`)

```bash
./flow tool grad flow loss.flow loss --wrt w --max-tape > loss_grad.flow
```

The generated module keeps `for i in 0 to N` loops as loops and records the
arithmetic on a runtime tape. `rev_grad_loss(..., max_tape_nodes: i32)` returns
`RevGrad_loss { value, grad, status, tape_nodes }`. `grad` has the shape of the
trainable argument (one `f32` or `f64`, or `array<T, N>`). A status other than
0 means the tape was too small, the limit was not positive, allocation failed
or an index left the array. Ignore every other field in that case.

The tool refuses recursion, extern calls, pointers, array aliases, writes to
arguments, `while` loops and any loop bound or branch condition that uses a
floating-point value. The accepted subset is listed at the top of
`scripts/tools/grad/reverse.flow`. Tests are in `tests/scripts/grad_reverse.flow`
and run the generated code through the C and MLIR backends.

## NN stdlib (`lib/stdlib/nn.flow`)

Provides fixed-shape MLP structs with manual backprop:

- **Net2x2x1**: 2 inputs → 2 hidden → 1 output
- **Net2x4x1**: 2 inputs → 4 hidden → 1 output
- **Net2x8x1**: 2 inputs → 8 hidden → 1 output

Each includes: `_predict`, `_loss_xor`, `_grads_xor`, `_step`, and gradient checking (`net2x2x1_gradcheck_xor`).

Examples:
- `examples/nn_xor.flow` (2x2x1)
- `examples/nn_xor_2x4.flow` (2x4x1)
- `examples/nn_xor_2x8.flow` (2x8x1)
- `examples/nn_gradcheck.flow` (numerical gradient verification)

## Why reverse-mode isn't a full tape yet

A true tape-based reverse-mode needs:
- ergonomic array/struct mutation for tape storage
- a real semantic/type pass (so we can transform code safely)

See `docs/STRUCTURAL_GAPS.md` for the "IR + typechecker" path that unlocks this.
