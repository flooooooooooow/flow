# C/WASM export ABI (#396)

Flow provides a stable export path so WASM and FFI consumers do not need to
know the compiler's overload-mangling scheme.

flowc emits the aliases (#1030). The retired Python C backend emitted the
same shape.

## Flags

```
flow tool compiler/scripts/flowc_emit.flow --export foo --export bar prog.flow prog.c
FLOWC_EXPORT="foo,bar" FLOWC_IN=prog.flow FLOWC_OUT=prog.c flowc
```

- `--export NAME` (repeatable, or a comma list; `FLOWC_EXPORT`): emit a
  visible alias `flow_export_<name>` for each named function. The alias
  forwards to the C symbol. A name no module defines gets a
  `/* --export NAME: not found in this TU */` comment.
- `--library` (`FLOWC_LIBRARY=1`): emit a unit to link next to a program.
  It has no runtime checks and no fault handler, keeps plain C names with
  external linkage, needs no `main`, and never moves `main` onto a fiber.
- `--module-name NAME`: accepted for older command lines. It does not change
  the C.

## Generated aliases

flowc keeps the plain name of a function that is not overloaded and mangles
overloads by parameter type (`pick(a: i32)` becomes `pick_i32`). A function
named like a C library or POSIX function, such as `send` or `write`, is
emitted as `__flowc_libc_<name>` so the library keeps its own. `@flow_api`
functions and `--library` units keep plain names. With
`--export add --export pick`, the generated C ends with:

```c
/* Flow export aliases (#396) */
__attribute__((visibility("default"))) int32_t flow_export_add(int32_t a, int32_t b) { return add(a, b); }
__attribute__((visibility("default"))) int32_t flow_export_pick(int32_t a) { return pick_i32(a); }
```

An overloaded name aliases its first definition. A `void` function's alias
calls it without `return`. In a bundle, each module aliases the names it
defines.

The consumer links against `flow_export_add`, which is stable across
overload-resolution changes.

## Rust bindings (#1995)

`flowc` writes a Rust file for the same exports, so the Rust crate needs no
hand-written `extern "C"` block or C headers:

```
flow tool compiler/scripts/flowc_emit.flow --rust-ffi --export add prog.flow prog.rs
FLOWC_EMIT=rust-ffi FLOWC_EXPORT="add" FLOWC_IN=prog.flow FLOWC_OUT=prog.rs flowc
```

`--rust-ffi` (`FLOWC_EMIT=rust-ffi`) emits:

- `#[repr(C)] pub struct` with fields for each non-generic struct an export
  reaches.
- `#[repr(C)] pub enum Name_Tag` and `pub struct Name { pub tag: Name_Tag }`
  for each enum, matching the C emitter's tag enum and wrapper struct.
- `pub fn flow_export_NAME(...)` with `#[link_name = "flow_export_NAME"]` for
  each name in `--export`, plus every non-overloaded `@flow_api` function
  under its plain C name. A Rust keyword name gains a trailing `_`; the C
  symbol keeps the Flow name through `#[link_name]`.
- The zero-copy FFI buffer ABI from [ffi-buffer.md](ffi-buffer.md):
  `#[repr(C)] FlowFfiLayout` and `FlowFfiBuffer`, the `FLOW_FFI_*` constants,
  and the ownership helpers `FlowFfiLayout::contiguous`,
  `FlowFfiBuffer::layout_compatible`, `FlowFfiBuffer::try_borrow`,
  `FlowFfiBuffer::try_own`, `FlowFfiBuffer::empty` and
  `FlowFfiBuffer::clear`. This section is always written, so a Rust caller
  needs no C header. `try_borrow` and `try_own` return
  `Result<FlowFfiBuffer, i32>` with the C status codes as errors and never
  copy payload bytes.
- `#[repr(C)] FlowSpan<T> { pub data: *mut T, pub len: i32 }` when an export
  or needed struct uses a span. The layout matches the C backend's
  `flowc_span_<ctype>` typedef.

Boundary types map as follows:

| Flow | Rust |
|---|---|
| `i8`, `i16`, `i32`, `i64` | `i8`, `i16`, `i32`, `i64` |
| `u8`, `u16`, `u32`, `u64` | `u8`, `u16`, `u32`, `u64` |
| `f32`, `f64`, `bool` | `f32`, `f64`, `bool` |
| `string`, `str` | `*const core::ffi::c_char` |
| `ptr<T>` | `*mut T` |
| `ptr<void>` | `*mut core::ffi::c_void` |
| `array<T, N>`, `[T; N]` (struct field) | `[T; N]` |
| `array<T, N>`, `[T; N]` (function parameter) | `*mut T`; nested rows as `*mut [T; M]` |
| `array<T, N>`, `[T; N]` (function return) | `__flowc_arr_<mangle> { pub v: [T; N] }` |
| `array<T>` | `*mut T` |
| `span<T>`, `span<mut T>`, `span<T, N>`, `&[T]`, `&mut [T]` | `FlowSpan<T>` |
| `cfn(A) -> R` (parameter, field or nested type) | `Option<unsafe extern "C" fn(A) -> R>` |
| `cfn(A) -> R` (function return) | `*mut core::ffi::c_void` |
| `ptr<Opaque>` for `extern type Opaque` | `*mut Opaque` |
| `extern type Opaque` | `#[repr(C)] pub struct Opaque { _private: [u8; 0] }` |
| struct, enum | the same name, declared above the extern block |

Sized arrays follow the C backend's ABI: a parameter decays to a pointer to
its row, and a return value is the `__flowc_arr_<mangle>` wrapper struct,
which the Rust file declares next to the Flow structs. A `cfn` return value
is `*mut core::ffi::c_void` for the same reason: the C backend returns a
function pointer as `void*`.

A type alias (`type Name = Base`) and a unit declaration (`unit Name`) map to
their underlying boundary type. Rust writes the resolved Rust type and the C
header writes the resolved C type. An alias to an array maps to a pointer,
matching the C backend's pointer typedef.

An `extern type` is opaque: only a pointer to it is valid at the boundary.
Rust emits a zero-sized `#[repr(C)]` struct with a private field, so a caller
cannot construct it by value. A by-value `extern type` stops the emit.

A closure, vector, generic type, unknown type or overloaded export stops the
emit with `flowc rust-ffi: line N: ...` and a nonzero exit status. A span
whose element type is not a scalar, `bool`, non-generic struct or enum also
stops the emit. A span element that is a type alias or unit resolves to its
underlying type: `span<Scalar>` maps to `FlowSpan<f64>` in Rust and to the
`flowc_span_double` typedef in the C header. An alias to a string, pointer,
array, span, closure, generic struct, extern type or alias cycle stops the
emit.

With imports or bundle mode, the emitter reads the entry module and its
imports in C bundle order (dependencies first). `--export` names are matched
across all modules, and struct and enum types come from every module.
`@flow_api` declarations come from the entry module, because an imported
module's function name can change in the C bundle. An error in a module
names that module path and its own line:
`flowc rust-ffi: path: line N: ...`.

Build the Flow side with `--library` and the same `--export` list so the
Rust names resolve; see `FlowFfiBuffer` in
[the zero-copy FFI buffer ABI](ffi-buffer.md) for pointer and length pairs
and for the generated Rust ownership helpers.

## C header (#1998)

`flowc` also writes a C header for the same exports and types:

```
flow tool compiler/scripts/flowc_emit.flow --c-header --export add prog.flow prog.h
FLOWC_EMIT=c-header FLOWC_EXPORT="add" FLOWC_IN=prog.flow FLOWC_OUT=prog.h flowc
```

The header has the include guard `FLOW_EXPORT_H`, includes `<stdbool.h>`,
`<stddef.h>` and `<stdint.h>`, and wraps declarations in `extern "C"` for
C++. It writes:

- The zero-copy FFI buffer ABI from [ffi-buffer.md](ffi-buffer.md):
  `FlowFfiLayout`, `FlowFfiBuffer`, the `FLOW_FFI_*` constants, and the
  inline helpers `flow_ffi_buffer_clear`, `flow_ffi_layout_compatible`,
  `flow_ffi_buffer_try_borrow` and `flow_ffi_buffer_try_own`. It uses the
  same `FLOW_FFI_BUFFER_H` guard as `runtime/flow_ffi_buffer.h`, so a C
  consumer can include both headers in any order.

- `typedef struct Name Name;` for each needed opaque `extern type`.
- `typedef enum { Name_V0, ... } Name_Tag;` and
  `typedef struct { Name_Tag tag; } Name;` for each needed enum.
- `typedef struct Name { ... } Name;` for each needed non-generic struct,
  in by-value dependency order. Fixed arrays appear as `T field[N]`, dynamic
  arrays as `T*`, `string`/`str` as `const char*`, `ptr<T>` as `T*`, and
  `cfn(...) -> R` parameters and fields as `R (*)(...)` or `R (*field)(...)`.
  A pointer to an opaque `extern type` is `struct Name*`; the opaque type
  itself has no by-value size.
- A sized array parameter is `T*`, and a nested sized array parameter keeps
  its row shape as `T [N][M]`. A sized array return type is the guarded
  `__flowc_arr_<mangle>` wrapper typedef, written once before the
  prototypes and matching the C backend's wrapper struct.
- A span parameter or return type is `flowc_span_<ctype>`, with the guarded
  typedef `typedef struct { <ctype>* data; int32_t len; } flowc_span_<ctype>;`
  matching the C backend. `span<T>`, `span<mut T>`, `span<T, N>`, `&[T]` and
  `&mut [T]` share one typedef per element type, written before the
  prototypes.
- Prototypes `R flow_export_NAME(...)` for each name in `--export`, plus
  each non-overloaded `@flow_api` function under its plain C name. Zero
  parameters are written as `(void)`. A `cfn` return type is `void*`, as
  the C backend emits it.

A by-value `extern type`, closure, vector, generic type, unknown type or
overloaded export stops the emit with `flowc c-header: line N: ...` and a
nonzero exit status. A span whose element type is not a scalar, `bool`,
non-generic struct or enum also stops the emit.

With imports or bundle mode, the header emitter reads the entry module and
its imports in C bundle order. `--export` names are matched across all
modules, types come from every module, and `@flow_api` declarations come
from the entry module. An error in a module names that module path and its
own line: `flowc c-header: path: line N: ...`.

## Emscripten usage

```
flow tool compiler/scripts/flowc_emit.flow --library --export add prog.flow build/prog.c
emcc build/prog.c -o build/prog.js \
  -sEXPORTED_FUNCTIONS=_flow_export_add \
  -sEXPORTED_RUNTIME_METHODS=ccall,cwrap
```

In JavaScript:

```js
const Module = await Module();
const add = Module.cwrap("flow_export_add", "number", ["number", "number"]);
console.log(add(1, 2));  // 3
```

## ABI versioning

The export prefix `flow_export_` is version 1 of the ABI. Future breaking
changes will use a new prefix (e.g. `flow_export2_`). The `--module-name`
flag does not affect the prefix; it is reserved for Emscripten MODULARIZE
and Python package naming.

Buffer arguments that are already contiguous should use the
[zero-copy FFI buffer ABI](ffi-buffer.md) rather than copying into a packed
scratch buffer.
