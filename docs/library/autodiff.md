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
trainable argument. A status other than 0 means the tape was too small, the
limit was not positive, allocation failed or an index left the array. Ignore
every other field in that case.

The trainable argument (`--wrt NAME`) can be:

- one `f32` or `f64`;
- a fixed array `array<T, N>`;
- a matrix `array<array<T, N>, M>`;
- a struct whose fields are any of these, or arrays of structs, nested to any
  depth. The struct is read from its declaration in the same file.

All floats in one function share one width. The loss body reads leaves with
field access and indexing in any order, as in `p.layers[i].w[j]` or `wm[o][f]`.
Every index is bounds checked at run time and a bad index gives status 4.

`grad` has the same shape as the trainable argument. A struct gradient is the
same struct type with the same field names. A matrix gradient is an array of
`RevRow_<f>` structs with one field `v`, so `grad[o].v[f]` is the derivative
for `wm[o][f]`. The backends do not lay out an array of arrays as a struct
field, which is why the row has its own struct. For the same reason a struct
field cannot itself be an array of arrays, and nesting deeper than a matrix is
refused.

The other arguments are read-only data. They can be floats, integers, arrays,
matrices and structs of floats.

Arrays and structs that the function owns are allowed as locals, for example
`let mut h: array<f64, 8> = [0.0; 8]` or `let mut a: Acc = Acc { sum: 0.0, sq: 1.0 }`.
The function can write their float elements with `=`, `+=`, `-=`, `*=` and
`/=`. A local needs a type annotation and a value for every element, written
as a list, a `[x; N]` repeat of a float, or a struct literal naming every
field. Whole-aggregate assignment and copies are refused.

`while COND { ... }` loops are accepted when the condition uses only integers
and booleans. Every executed iteration records one tick node on the tape, and
the loop also stops once the tape has failed. The `max_tape_nodes` budget
therefore bounds the work, and a loop that never ends returns status 2
instead of hanging. A loop count is not differentiated, as with `for`.

A function of the same file can be called from the differentiated function
when it takes floats, integers and read-only data arrays or structs and
returns a float of the same width. The generator emits it as a helper that
records on the same tape, so the gradient flows through it. Helpers can call
other helpers and run inside loops. A float argument is any float expression,
for example `p.a` or `p.b[i]`. A data aggregate is passed by its name. A
trainable aggregate cannot be passed whole, so pass its float elements. The
helper body follows the same rules as the differentiated function.

The tool refuses direct and mutual recursion (the message names the cycle,
such as `recursion: ping -> pong -> ping`), extern calls, pointers, aliases of
arrays or structs, writes to arguments (including `p.field = x` and
`w[i] = x`), `loop` statements, calls to functions that are not in the file,
and any loop bound, `while` condition or branch condition that uses a
floating-point value or a local derived from the trainable argument. The
accepted subset is listed at the top of `scripts/tools/grad/reverse.flow`.

### Tape allocation ceiling

Each generated module carries `REV_<f>_MAX_ALLOC_NODES`. A call with a larger
`max_tape_nodes` returns status 3, the same status a failed `calloc` returns.
The default is the largest `i32`, so it never triggers. `--max-alloc-nodes N`
sets a lower ceiling when the module is generated. The tests use it to reach
status 3 without exhausting memory. This exercises the status mapping and the
caller handling of the allocation failure path. The `calloc` failure branch
itself shares that return path.

Tests are in `tests/scripts/grad_reverse.flow`,
`tests/scripts/grad_reverse_tree.flow` and
`tests/scripts/grad_reverse_while_calls.flow`. They run the generated code through the
C and MLIR backends and compare each gradient leaf with analytic values and
finite differences.

`tests/scripts/stable_kl_grad_crosscheck.flow` applies the generator to a
smooth restatement of the categorical logits KL (the max shifts are data
arguments, because a comparison on a trainable value is refused). It compares
the tape gradient with `stable_kl_logits_grad` from `lib/stdlib/stable_kl.flow`
and with central finite differences of `stable_kl_logits`, for both logit
vectors, on shifted logits.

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
