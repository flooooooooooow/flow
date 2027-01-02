# FLOW Language Specification

> **Version**: 2.2.0
> **Last Updated**: 2027-01-02

## Overview

FLOW is a statically-typed, systems programming language with first-class support for:
- **Algebraic effects** for modular side-effect handling
- **Evolution / dynamics DSLs** (`flow` / `evolves as`, units of measure, `field` PDE, `analyze` LQR): see [§10](#10-domain--dsl-surfaces)
- **Native graphics** (macOS Metal/Cocoa; Linux/Windows SDL2) and **fill shaders** (`shader fill`): see [graphics.md](language/graphics.md) / [shaders.md](language/shaders.md)
- **GPU memory helpers** via Metal on macOS (stdlib); CUDA/OpenCL are **not** shipping
- **Automatic differentiation** as library dual/reverse helpers (see [autodiff.md](library/autodiff.md))
- **WebAssembly** via Flow→C→Emscripten (see [wasm.md](language/wasm.md))

## Quick Reference

### Commands

Installation is documented in [Install and run Flow](getting-started.md).
Command options are maintained in the
[command reference](book/appendix-c-command-reference.md).

This specification owns syntax and semantics. Focused guides provide examples
and implementation detail; [the Flow Book](book/README.md) provides the learning
sequence. Target support must be checked against the relevant backend tests.

## Table of Contents

1. [Lexical Structure](#1-lexical-structure)
2. [Types](#2-types) (incl. [§2.6 Units](#26-units-of-measure))
3. [Declarations](#3-declarations)
4. [Expressions](#4-expressions)
5. [Statements](#5-statements)
6. [Effect System](#6-effect-system)
7. [Module System](#7-module-system)
8. [Memory Model](#8-memory-model)
9. [Compilation Targets](#9-compilation-targets)
10. [Domain / DSL Surfaces](#10-domain--dsl-surfaces)

---

## 1. Lexical Structure

### 1.1 Keywords

| Keyword | Status | Category |
|---------|--------|----------|
| `function` | ✅ | Declaration |
| `let` | ✅ | Declaration |
| `const` | ✅ | Declaration |
| `struct` | ✅ | Declaration |
| `effect` | ✅ | Effect System |
| `capability` | ✅ | Effect System |
| `handle` | ✅ | Effect System |
| `with` | ✅ | Effect System |
| `import` | ✅ | Module |
| `export` | ✅ | Module |
| `extern` | ✅ | FFI |
| `return` | ✅ | Control Flow |
| `if` | ✅ | Control Flow |
| `else` | ✅ | Control Flow |
| `elif` | ✅ | Control Flow |
| `while` | ✅ | Control Flow |
| `for` | ✅ | Control Flow |
| `in` | ✅ | Control Flow |
| `parallel` | ✅ | Control Flow (`parallel for` → OpenMP when available; serial fallback) |
| `step` | ✅ | Control Flow |
| `match` | ⚠️ | Pattern Matching (literals, structs, guards, `\|` alternation, nested literal fields; real exhaustiveness checking for `bool` and enum/ADT variants via path/const patterns, minimal stub for integers) |
| `default` | ✅ | Pattern Matching |
| `mut` | ✅ | Mutability (`let mut`) |
| `to` | ✅ | Range (`for i in 0 to n`), preferred over `..` |
| `break` | ✅ | Control Flow |
| `continue` | ✅ | Control Flow |
| `defer` | ✅ | Control Flow (run on scope exit) |
| `enum` | ✅ | Declaration |
| `trait` | ✅ | Declaration |
| `impl` | ✅ | Declaration |
| `type` | ✅ | Type alias |
| `distinct` | ✅ | Nominal / distinct type |
| `as` | ✅ | Explicit cast |
| `and` / `or` / `not` | ✅ | Logical (alongside `&&` / `\|\|` / `!`) |
| `null` | ✅ | Null pointer literal |
| `dbg` | ⚠️ | Prints to stderr and yields its operand in the C backend; evaluation-only in MLIR (§3.6.1) |
| `expect` | ⚠️ | Aborts with a diagnostic in the C backend; evaluation-only in MLIR (§3.6.1) |
| `test` | ⚠️ | Parses to a `bool` function; no backend or harness calls it (§3.6.1) |
| `inline` | ✅ | Optimization hint; emits `static inline` (§3.6) |
| `noinline` | ✅ | Emits `__attribute__((noinline))` (§3.6) |
| `always_inline` | ✅ | Emits `__attribute__((always_inline))` plus the inline specifier (§3.6) |
| `target` | ✅ | Emits `__attribute__((target("…")))`; the string's shape is checked, its meaning is the C compiler's (§3.6) |
| `module` | ⚠️ | `module X { ... }` is parsed, then flattened: the block name is discarded and the inner declarations become globals. Two blocks declaring the same name emit duplicate C. Accepts 7 declaration forms; `import` inside a block is never resolved. See [modules-namespacing.md](language/modules-namespacing.md) |
| `theorem` / `assume` / `therefore` | ⚠️ | Verification surface (`flow-verify` / design; see [verification.md](language/verification.md)) |
| `unit` | ✅ | Units of measure (§2.6) |
| `flow` | ✅ | Evolution block (§10.1), contextual keyword |
| `ui_layout` / `ui_row` / `ui_column` / `ui_stack` / `ui_grid` | ⚠️ | UI layout sugar (parsed; host-dependent) |

### 1.2 Operators

| Operator | Type | Status |
|----------|------|--------|
| `+` | Arithmetic | ✅ |
| `-` | Arithmetic | ✅ |
| `*` | Arithmetic | ✅ |
| `/` | Arithmetic | ✅ |
| `%` | Arithmetic | ✅ |
| `==` | Comparison | ✅ |
| `!=` | Comparison | ✅ |
| `<` | Comparison | ✅ |
| `>` | Comparison | ✅ |
| `<=` | Comparison | ✅ |
| `>=` | Comparison | ✅ |
| `&&` / `and` | Logical | ✅ |
| `\|\|` / `or` | Logical | ✅ |
| `!` / `not` | Logical | ✅ |
| `&` `|` `^` `~` `<<` `>>` | Bitwise | ✅ |
| `=` | Assignment | ✅ |
| `to` | Range keyword | ✅ (canonical `for` range) |
| `..` | Range | ✅ (accepted alias of `to`) |
| `\|>` | Pipe | ✅ (declarative ordering, §4.5) |
| `&` / `*` | Address-of / deref | ✅ (unary; see §8.3) |
| `->` | Type Arrow | ✅ |
| `=>` | Match Arrow | ✅ |
| `::` | Scope Resolution | ✅ (effects only) |
| `.` | Field Access | ✅ |

### 1.3 Literals

| Literal Type | Syntax | Status |
|--------------|--------|--------|
| Integer | `42`, `-17`, `0x1F` | ✅ decimal and hex |
| Integer (binary) | `0b1010` | ❌ not lexed (use decimal/hex) |
| Float | `3.14`, `-0.5`, `1e-6` | ✅ |
| Boolean | `true`, `false` | ✅ |
| String | `"hello"`, `"line\n"` | ✅ |
| Array | `[1, 2, 3]` | ✅ |
| Struct | `Point { x: 1.0, y: 2.0 }` | ✅ |

### 1.4 Comments

```flow-pseudocode
# Single-line comment (hash style)
// Single-line comment (C style) - NOT SUPPORTED
/* Block comment */ - NOT SUPPORTED
```

Status: ✅ Hash comments only

---

## 2. Types

### 2.1 Primitive Types

| Type | Size | Description | Status |
|------|------|-------------|--------|
| `i8` | 1 byte | Signed 8-bit integer | ✅ |
| `i16` | 2 bytes | Signed 16-bit integer | ✅ |
| `i32` | 4 bytes | Signed 32-bit integer | ✅ |
| `i64` | 8 bytes | Signed 64-bit integer | ✅ |
| `i128` | 16 bytes | Signed 128-bit integer | ✅ (C backend emits `__int128`; literals wider than 64 bits are composed from halves) |
| `u8` | 1 byte | Unsigned 8-bit integer | ✅ |
| `u16` | 2 bytes | Unsigned 16-bit integer | ✅ |
| `u32` | 4 bytes | Unsigned 32-bit integer | ✅ |
| `u64` | 8 bytes | Unsigned 64-bit integer | ✅ |
| `u128` | 16 bytes | Unsigned 128-bit integer | ✅ (C backend emits `unsigned __int128`; MLIR backend unsupported) |
| `f32` | 4 bytes | IEEE 754 single precision | ✅ |
| `f64` | 8 bytes | IEEE 754 double precision | ✅ |
| `bool` | 1 byte | Boolean true/false | ✅ |
| `void` | 0 bytes | No value | ✅ |
| `string` | ptr | String literal (const char*) | ✅ |

#### Integer overflow

Integer arithmetic wraps: the largest `i32` plus one is the smallest `i32`. The
MLIR backend computes this directly. Signed overflow is undefined in C, so the
`flow` commands compile the C backend's output with `-fwrapv`. Pass the same flag when you compile
emitted C yourself.

`FLOW_SANITIZE=ub` builds without the flag and reports each signed overflow at
run time. Test: `tests/scripts/i32_overflow_wraps.flow`.

#### Unsigned arithmetic

Arithmetic on values of an unsigned type stays in that type and wraps. With
`let z: u16 = 0`, the expression `z - 1` is a `u16` and its value is 65535.
This holds whether the result is stored, compared, shifted, divided, printed
or passed on. It holds for `u8`, `u16`, `u32` and `u64`, and for `+`, `-`,
`*`, `<<`, unary `-` and `~`.

- An integer literal beside an unsigned value takes its type.
- Two unsigned values of different widths give the wider type.
- To compute in a wider type, cast an operand first: `(a as i32) + (b as i32)`,
  or `(hi as u32) << 8` to join two bytes.

What a signed value and an unsigned value give together is still open (#2116).
Test: `tests/lang/test_unsigned_wrap.flow`.

A pointer and an integer add in either order: `p + n` and `n + p` are the same
pointer.

#### Float comparison: two relations

`f32` and `f64` have two distinct comparison relations, and which one applies
depends on the operation.

| Operation | Relation | NaN | `-0.0` vs `+0.0` | Status |
|-----------|----------|-----|------------------|--------|
| `<` `>` `<=` `>=` `==` `!=` | IEEE 754 | Every comparison is false, `x == x` is false | Equal | ✅ |
| `\|> sort`, `sortBy`, `sort unique`, `\|> find` | IEEE 754-2008 totalOrder (clause 5.10) | Ordered by sign then payload: `-NaN` first, `+NaN` last | `-0.0` sorts strictly before `+0.0` | ✅ |

Arithmetic keeps IEEE semantics unchanged. Ordering needs a relation that is
reflexive, antisymmetric and transitive, which IEEE comparison is not, so
declarative ordering uses totalOrder:

```
-NaN < -inf < ... < -0.0 < +0.0 < ... < +inf < +NaN
```

`sort unique` compacts elements the *ordering* calls equal, so for floats that
is bitwise equality: two NaNs with the same payload collapse to one, and
`-0.0` and `+0.0` both survive.

Rationale, alternatives considered, and the implementation are in
[ordering.md](language/ordering.md). Tests: `tests/lang/test_sort_nan.flow`.

### 2.2 Composite Types

| Type | Syntax | Status |
|------|--------|--------|
| Array (dynamic) | `array<T>` | ✅ |
| Array (fixed) | `array<T, N>` | ✅ |
| Pointer | `ptr<T>` | ✅ |
| Struct | `struct Name { ... }` | ✅ |
| Vector (SIMD) | `vec<T, N>` | ⚠️ (parsed, limited codegen) |
| Span (immutable view) | `span<T>`, `&[T]` | ✅ concrete element types: [spans.md](language/spans.md) |
| Span (mutable view) | `span<mut T>`, `&mut [T]` | ✅ concrete element types |
| Span (static extent) | `span<T, N>`, `&[T; N]` | ✅ length checked at the call site |
| Span (inferred) | `span`, `span<mut>`, `span<number>` | ❌ layer 2: parser reports "not yet implemented" |

The size of `array<T, N>` is part of its type. An array held in a variable or
returned by a function can only be used where an array of the same size is
expected. An array literal may be shorter than the array it fills, and the
remaining elements are zero. A longer literal is an error. `array<T>` accepts
any size.

```flow
let a: array<i32, 3> = [1, 2, 3]
let b: array<i32, 5> = [1, 2]    # 1, 2, 0, 0, 0
```

`N` is a number or the name of a constant. The constant is declared in the same
file or exported by a file it imports, and its value is an integer expression
over literals and other constants. A name that is no such constant, or a value
under 1, is a compile error.

```flow
const BANDS: i32 = 4
const TAPS: i32 = BANDS * 8

struct Bank { gain: array<f32, BANDS>, taps: array<f32, TAPS> }
```

### 2.3 Type Syntax

```flow-pseudocode
# Basic type annotation
let x: i32 = 42

# Array types
let arr: array<i32> = [1, 2, 3]
let fixed: array<f32, 4> = [1.0, 2.0, 3.0, 4.0]

# Pointer types
let p: ptr<i32> = &x

# Nested types
let matrix: array<array<f32>> = ...

# Borrowed views (spans). Both spellings are the same type.
function analyse(samples: span<f32>) -> f32
function analyse(samples: &[f32]) -> f32
function clear(samples: span<mut f32>)
function fft(frame: &[f32; 1024])

# Contiguous sources borrow implicitly; a slice expression produces a span.
let window: span<f32> = signal[128..256]
analyse(signal)
analyse(signal[0..64])
```

### 2.4 Type Aliases and Distinct Types

Flow supports two modern type declaration forms:

```flow id=userid
# Transparent alias (structural)
type Bytes = array<u8>

# Distinct (nominal) type
distinct type UserId = i64
```

- **Type aliases** are transparent and interchangeable with their base type.
- **Distinct types** are nominal and incompatible with their base type unless explicitly cast.
- **Refinement types** add a predicate: `type Month = u8 where self >= 1 and self <= 12`. Integer literals are checked against it at compile time, `let m: Month = n else { ... }` is the checked conversion, and a `match` over the type with integer arms needs no fallback arm once every value is covered. See the book, section 8.4.

### 2.5 Explicit Casts

Use `as` to convert between compatible types (including to/from distinct types):

```flow uses=userid
let raw: i64 = 42
let id: UserId = raw as UserId
let back: i64 = id as i64
```

### 2.6 Units of Measure

**Status:** ✅ Shipped (dimensional analysis at check time; erase to `f64` / `typedef double` at runtime)

A `unit` declaration creates a numeric type that carries a physical dimension:

```flow
unit Meter
unit Second
unit Velocity = Meter / Second
unit Accel    = Meter / Second^2
unit Hertz    = 1 / Second

let d: Meter  = 100.0 as Meter
let t: Second = 8.0 as Second
let v: Velocity = d / t
```

- Bare `unit Name` declares a base dimension; `unit Name = expr` derives via `*`, `/`, and integer `^`.
- Literals take a unit with `as`. Addition/subtraction require matching dimensions; `*`/`/` compose them.
- `Radian` may pass through trig builtins as dimensionless.
- Focused write-up: [types.md: Units](language/types.md); example: `examples/evolution/units_kinematics.flow`; design: [north-star.md](vision/north-star.md).

---

## 3. Declarations

### 3.1 Function Declaration

**Grammar:**
```
function_decl := 'function' IDENTIFIER '(' parameters? ')' ('->' type)? block
parameters := parameter (',' parameter)*
parameter := IDENTIFIER ':' type
```

**Status:** ✅ Fully implemented

**Example:**
```flow
function add(a: i32, b: i32) -> i32 {
    return a + b
}

function greet(name: string) -> void {
    printf("Hello, %s!\n", name)
}
```

### 3.1.1 Function Guards (Build Modes)

Flow supports lightweight build guards to include/exclude functions per mode:

```flow-pseudocode
@only(hot)
function dev_overlay() -> void { ... }

@guard(jit, compile)
function shared_path() -> void { ... }

@compile
function release_only() -> void { ... }
```

A guard lists modes. The function is part of the build when at least one of
them is active, and is dropped before type checking otherwise. A function
without a guard is always kept. The modes are:
- `compile` (always active)
- `c` (active for a C build) or `mlir` (active for an MLIR build)
- `jit`, `hot`, `interp` (active only when named with `FLOWC_MODE`)

A C build therefore keeps `@only(compile)`, `@only(c)` and `@guard(jit, c)`
and drops `@only(jit)` and `@hot`. Two definitions of one function under
different guards compile to a single function. Set `FLOWC_MODE=hot` (the
old `--mode hot`) to add one more mode.

### 3.2 Variable Declaration

**Grammar:**
```
var_decl := 'let' 'mut'? IDENTIFIER (':' type)? '=' expression
```

**Status:** ✅ Fully implemented (type annotation optional with inference; `mut` for mutation)

**Example:**
```flow
let x: i32 = 42          # Immutable
let mut counter: i32 = 0 # Mutable
let y = 3.14             # Inferred as f32
let name = "Alice"       # Inferred as string
```

### 3.3 Constant Declaration

**Grammar:**
```
const_decl := 'const' IDENTIFIER ':' type '=' expression
```

**Status:** ✅ Fully implemented

**Example:**
```flow
const PI: f32 = 3.14159
const MAX_SIZE: i32 = 1024
```

### 3.3.1 Module Statics

**Grammar:**
```
static_decl := 'let' 'mut' IDENTIFIER ':' type '=' expression
```

A top-level `let mut` declares module-level mutable state. Functions in the
same module read and write it like a normal variable. The type annotation is
required and the initializer must be a compile-time constant.

Allowed types: primitives (`i32`/`i64`/`u8`/`u32`/`f32`/`f64`/`bool`), fixed
arrays of primitives (`array<T, N>` with a full literal initializer), and
`ptr<T>` initialized to `null`. Anything else is a type error.

**Status:** ✅ C backend. The MLIR backend reports "module statics not yet
supported in MLIR backend" instead of compiling them.

**Example:**
```flow-pseudocode
let mut counter: i32 = 0
let mut table: array<i32, 4> = [0, 0, 0, 0]
let mut head: ptr<Node> = null

function bump() -> i32 {
    counter = counter + 1
    return counter
}
```

**C lowering:** always a file-scope `static`, so each translation unit keeps
its statics private. Arrays lower to C static arrays with brace initializers;
an all-zero array literal lowers to `{0}`. A top-level `let` without `mut` is
a syntax error; use `const` for immutable module-level values.

### 3.4 Struct Declaration

**Grammar:**
```
struct_decl := 'struct' IDENTIFIER '{' (field (',' field)*)? '}'
field := ('@' 'lifetime' '(' IDENTIFIER ')')? IDENTIFIER ':' type
```

**Status:** ✅ Fully implemented

**Example:**
```flow
struct Point {
    x: f32,
    y: f32
}

struct Rectangle {
    origin: Point,
    width: f32,
    height: f32
}
```

### 3.5 Extern Declaration

**Grammar:**
```
extern_decl := 'extern' STRING? '{' extern_item* '}'
           | 'extern' 'const' extern_const
extern_item := function_signature | 'type' IDENTIFIER | 'const' extern_const
extern_const := IDENTIFIER ':' type ('=' STRING)?
function_signature := 'function' IDENTIFIER '(' parameters? ')' ('->' type)?
```

**Status:** ✅ Fully implemented

**Example:**
```flow
extern "C" {
    function malloc(size: i32) -> ptr<void>
    function free(ptr: ptr<void>) -> void
}
```

**C constants.** `const NAME: T` in an extern block declares a C macro or
constant with a Flow type. It emits nothing: the name reaches the C
compiler as written, so its value is the one in this platform's headers
(`SIGCHLD` is 20 on macOS and 17 on Linux). `const NAME: T = "expr"` binds
`NAME` to a C expression the C compiler evaluates, which is how a program
reads struct sizes and field offsets. The header must be included, through
`@cImport`, `@cInclude`, `@cEmbed` or a module such as `std.os`.

```flow-pseudocode
@cEmbed("#include <stddef.h>
#include <netinet/in.h>")

extern {
    const SIGINT: i32
    const SOCKADDR_IN_SIZE: i64 = "(int64_t)sizeof(struct sockaddr_in)"
    const SIN_PORT_OFFSET: i64 = "(int64_t)offsetof(struct sockaddr_in, sin_port)"
}

extern const EAGAIN: i32
```

`std.os` declares the common signal and errno constants this way, and
reads `errno` and installs signal handlers through a small runtime shim.
See [library/os.md](library/os.md).

### 3.6 Attributes

An attribute is written `@name` or `@name(arg, …)` immediately before a
`function` declaration, a module static, or a struct field, or before a
`struct` / `enum` / `type` alias (`@schema_revision`). Several may be
stacked. The full vocabulary lives in `compiler/src/attributes.flow`. A name
outside it is a type error, so a misspelled attribute gets reported. Under
`--lenient` it is a warning and the attribute is ignored; it never reaches
the C. `@lifetime` is the only attribute allowed on a static or a field.

```flow-pseudocode
@always_inline
@target("avx2")
function dot4(a: ptr<f32>, b: ptr<f32>) -> f32 { ... }
```

| Attribute | Status | Notes |
|-----------|--------|-------|
| `@only` / `@guard` | ✅ | Build-mode guards (§3.1.1) |
| `@rt_safe` | ✅ | Real-time safety annotation; see [rt-safety.md](library/rt-safety.md) |
| `@flow_api` | ✅ | Keep the plain, unmangled name for a stable C ABI |
| `@gpu` | ✅ | Device code generation |
| `@workgroup_size(X[, Y[, Z]])` | ✅ | On an `@gpu` function: threads per workgroup, at most 1024 in all; default 64 x 1 x 1 (#1885). See [lowering-pipeline.md](gpu/lowering-pipeline.md#workgroups-and-workgroup-memory) |
| `@shared` | ✅ | On `let mut NAME: [T; N]` at the top of an `@gpu` function: one array per workgroup, no initializer, 16 KiB in all (#1885). On the CPU, import `std.gpu_cpu` |
| `@inline` | ✅ | Inline hint (below) |
| `@noinline` | ✅ | Inline barrier (below) |
| `@always_inline` | ✅ | Forced inline (below) |
| `@target("…")` | ✅ | Per-function C target features (below) |
| `@lifetime(D)` | ✅ | Function, static, or struct field; see [§8.4](#84-lifetime-domains) |
| `@schema_revision(N)` | ✅ | Type-level schema revision; feeds `type_schema_id` (#775) |

#### Code-generation attributes

These four change the C the backend emits. The specifier appears on both the
forward declaration and the definition, so the two always agree.

| Flow | Emitted C |
|------|-----------|
| `@inline` | `static inline int32_t add(int32_t a, int32_t b)` |
| `@noinline` | `__attribute__((noinline)) int32_t sub(int32_t a, int32_t b)` |
| `@always_inline` | `__attribute__((always_inline)) static inline int32_t mul(int32_t a, int32_t b)` |
| `@target("crypto")` | `__attribute__((target("crypto"))) int32_t bump(int32_t a)` |

Caveats worth knowing before you reach for them:

- **`@inline` is a hint.** The C compiler decides. At `-O0` nothing is inlined;
  at `-O2` a small function is usually inlined with or without the attribute.
- **`@inline` and `@always_inline` add `static`.** That is what makes the
  inline definition self-contained. Some symbols have to stay visible to
  another object file: `main`, an `export function` and a `@flow_api`
  function. For those the backend emits C99 `extern inline`, which keeps the
  external definition and the hint.
- **`@always_inline` is honored at every optimization level,** including
  `-O0`. If the compiler cannot inline the call, it reports an error.
- **`@always_inline` combined with `@target(…)` usually fails to build.** A
  caller without the named features cannot absorb a body that requires them,
  and clang says so. Flow emits both attributes as written and lets the C
  compiler make the call.
- **`@noinline` cannot be combined with `@inline` or `@always_inline`;** the
  type checker rejects the pair. Under `--lenient` it warns and `@noinline`
  wins.
- **`@target` is platform-specific and unverified at compile time.** Flow
  checks only the string's shape: comma-separated items, each a bare feature
  (`avx2`, `crypto`), a signed feature (`+avx2`, `-sse`, `no-sse`) or a
  `key=value` pair (`arch=haswell`, `tune=native`,
  `branch-protection=standard`). Whether those features exist is decided by the
  host C compiler for the machine it is targeting. Clang warns on an
  unrecognized feature and ignores it, so an x86 target string still compiles
  on arm64 and does nothing there. A string of any other shape is a type
  error, and it never reaches the C, even under `--lenient`.
- **Attributes on `extern` and forward declarations are dropped.** There is no
  body in that translation unit, so an inline specifier would promise a
  definition the backend never emits.
- None of these change what a program computes. They only steer the C
  compiler.

#### 3.6.1 Debug and test helpers

`dbg`, `expect` and `test` are keywords, and their support genuinely differs
by backend. What each one does today:

| Form | C backend | MLIR backend | JS backend |
|------|-----------|--------------|------------|
| `dbg <expr>` | Evaluates `<expr>` once, writes `dbg: <value>` to stderr, yields the value | Lowers to `<expr>`; no printing | Not supported |
| `expect <cond>` | `if (!cond) { fprintf(stderr, "expect failed (line N)"); exit(1); }` | Emits the condition for its side effects; no abort | Not supported |
| `test "name" { … }` | Becomes `bool test_name(void)` in the output | Same function, same non-use | Not supported |

The Python packaging target goes through the C backend, so it inherits the C
behaviour. `expect` requires a `bool` condition in every backend; that check is
in the type checker.

A `test` block is run by `flow test`, the project test runner. It rewrites
each block of a file into a function, adds a `main` that calls the selected
one, and compiles and runs that program, so a failing `expect` fails the
case. Outside `flow test` a block is inert: `flow compile` and `flow run`
never call it. A block that takes a tape,
`test "name" (random: ptr<Tape>) { ... }`, is a property: the runner calls
it on random tapes and shrinks a failing one.

The kind of a test is how its parameters get their values.
`(some x: T)` draws values from the tape. `(every x: T)` runs each value of a
finite type. `(reach s: State from INIT, by a: Action -> EXPR)` runs each
state the model can get to, where `EXPR` has type `State` or
`Option<State>`. A finite type is `bool`, an enum with no payload, an integer
refinement with a bounded range, or a struct of finite types. The compiler
skips a block with a parameter list when the file is compiled directly. See
[testing](language/testing.md). Flow's own language suite is the
`tests/lang/*.flow` programs run by `flow test-lang`, where `main` returns
0 on success and a distinct nonzero code per failing check.

Enums (`enum`), traits (`trait` / `impl`), and `flow` / `unit` declarations are covered in §1.1 and §10; full field grammars live in the focused pages and EBNF.

An enum variant can carry values: `enum Action { Deposit(u8), Withdraw(u8), Lock }`.
`Action.Deposit(5)` builds a value and `Action.Lock` needs no parentheses. In
`match action { Action.Deposit(n) => { ... } ... }` each arm binds the values of
its variant by position, and `_` skips one. flowc lowers the declaration before
parsing (`compiler/src/enum_payload.flow`) to a tag enum `Action__Tag`, a struct
`Action` with one field for each value and a constructor function for each
variant, so both backends see ordinary declarations. An enum can take type
parameters: `enum Option<T> { None, Some(T) }`, built with `Option.Some(x)`,
`Option.None` or `Option<T>.None`. An enum with no payloads accepts the same
spelling: `Door.Open`, `Door.Open => { ... }` and `x == Door.Open`.
`let Option.Some(d) = value else { return ... }` binds one variant and leaves
on any other. `value?` yields the value of an `Ok(x)` or `Some(x)` and returns
any other variant from the function. The limits
are listed in [chapter 8.7 of the book](book/08-types-and-declarations.md).

`"${price(qty)} USD each"` is the value of `price(qty)` joined to the text. A
string is read this way when every `${...}` in it is one complete expression,
so shell text such as `${TMPDIR:-/tmp}` stays as written. `$${` writes a
literal `${`.

A function can list the types it fails with: `function load(p: string) -> u64
fails { IoError, Usage }`. In it `return v` succeeds and `fail IoError { }`
fails. A caller writes `?` at the end of a statement to pass the failure on,
or puts that statement in `try { } catch { IoError(e) => { } _ => { } }`.
Dropping the result of such a call is an error. The file has `import std.sum`,
and the call is an ordinary `Result` to `match`. Such a function cannot yet be
exported or generic.

A file with `import std.tuple` can write tuples of 2 to 6 values. `(A, B)` is
a type, `(a, b)` is a value, and `let (a, b) = value` binds each part to a
name. `_` skips one. The fields are `_0`, `_1` and so on.

A read through a pointer after `free(p)` is an error when straight line code
in the same block makes it certain. So is a read through a copy or a slice of
`p` taken before the `free`.

---

## 4. Expressions

### 4.1 Expression Types

| Expression | Syntax | Status |
|------------|--------|--------|
| Literal | `42`, `3.14`, `"str"`, `true` | ✅ |
| Variable | `x`, `name` | ✅ |
| Binary Op | `a + b`, `x && y` | ✅ |
| Unary Op | `-x`, `!flag` | ✅ |
| Function Call | `foo(a, b)` | ✅ |
| Effect Call | `Effect.method(args)` | ✅ |
| Field Access | `point.x` | ✅ |
| Array Access | `arr[i]` | ✅ |
| Array Literal | `[1, 2, 3]` | ✅ |
| Struct Literal | `Point { x: 1.0, y: 2.0 }` | ✅ |
| Vector Literal | `<1.0, 2.0, 3.0, 4.0>` | ⚠️ |
| Lambda | `\|x: i32\| -> i32 { x + n }` | ✅ |
| If-expression | `if cond { a } else { b }` | ✅ |

### 4.2 Operator Precedence (highest to lowest)

1. `()` Parentheses
2. `.` `[]` Field/Array access
3. `!` `-` (unary) Unary operators
4. `*` `/` `%` Multiplicative
5. `+` `-` Additive
6. `<<` `>>` Shifts
7. `<` `>` `<=` `>=` `in` Relational / membership
8. `==` `!=` Equality
9. `&` Bitwise AND
10. `^` Bitwise XOR
11. `|` Bitwise OR
12. `&&` Logical AND
13. `||` Logical OR

The ordering matches `tests/lang/test_operator_precedence.flow` (whose header
comment lists the same levels loosest-to-tightest). `in` shares the relational
level; shifts bind tighter than additive operators.

### 4.3 Built-in Functions

| Function | Signature | Status |
|----------|-----------|--------|
| `printf` | `(format: string, ...) -> i32` | ✅ |
| `print` | `(msg: string) -> void` | ✅ |
| `length` | `(arr: array<T>) -> i32` | ✅ |
| `sqrt` | `(x: f32) -> f32` | ✅ |
| `sin` | `(x: f32) -> f32` | ✅ |
| `cos` | `(x: f32) -> f32` | ✅ |
| `abs` | `(x: i32) -> i32` | ✅ |
| `min` | `(a: T, b: T) -> T` | ✅ |
| `max` | `(a: T, b: T) -> T` | ✅ |
| `sum` | `(range) -> i32` | ✅ |
| `sizeof` | `<T>() -> i64` | ✅ host ABI size |
| `alignof` | `<T>() -> i64` | ✅ host ABI alignment |
| `embed_file` | `(path) -> string` | ✅ the bytes of a file, read by the compiler |
| `embed_size` | `(path) -> integer` | ✅ the number of bytes in that file |
| `type_family_id` | `<T>() -> u64` | ✅ nominal family identity (#775) |
| `type_schema_id` | `<T>() -> u64` | ✅ target-independent schema digest (#775) |
| `type_schema_revision` | `<T>() -> i32` | ✅ `@schema_revision(N)` or 0 (#775) |
| `type_member_count` | `<T>() -> i32` | ✅ public field count (#775) |
| `type_member_table` | `<T>() -> u64` | ✅ member description digest (#775) |
| `type_transport_safe` | `<T>() -> bool` | ✅ conservative cross-target payload predicate (#775) |
| `type_sizeof_native64` / `type_sizeof_wasm32` | `<T>() -> i64` | ✅ size for pointer width 8 / 4 (#775) |
| `type_alignof_native64` / `type_alignof_wasm32` | `<T>() -> i64` | ✅ alignment for those ABIs (#775) |
| `type_layout_native64` / `type_layout_wasm32` | `<T>() -> u64` | ✅ layout certificate (#775) |

`sizeof<T>()` and `alignof<T>()` are the host ABI. `type_family_id<T>()` and
`type_schema_id<T>()` are compile-time `u64` constants derived from the Flow
type, independent of C/MLIR/Wasm lowering. Member tables, `@schema_revision`,
and native64/wasm32 layout certificates are in
[type-identity.md](language/type-identity.md).

`embed_file` and `embed_size` put a file into the program when it is compiled:

```flow ignore="excerpt; the paths are relative to the test it comes from" from="tests/lang/test_embed_file.flow"
const NOTE: string = embed_file("../fixtures/embed/note.txt")
const NOTE_SIZE: i64 = embed_size("../fixtures/embed/note.txt")
const BYTES: string = embed_file("../fixtures/embed/bytes.bin")
```

The path is a string literal, relative to the source file it is written in. The
program does not need the file when it runs. Every byte arrives unchanged, so
use `embed_size` for a file that can hold a zero byte, where a string ends. The
size is a constant and can name the size of an array. A file that is missing is
a compile error at the line of the call. The files of one source file have to
fit in about 1 MB, and a byte that is not plain text counts four times.

`sum` takes a range rather than a value: `sum(0..1000 step 3)`. It applies the
closed form for an arithmetic progression, so it does not iterate. Inside
`sum(...)`, `|` and `&` between two ranges mean union and intersection instead
of the bitwise operators. See [Ranges and range algebra](language/ranges.md).

### 4.4 Lambdas / Closures

Pipe-lambda syntax captures free local variables **by value** at creation
time (snapshot semantics). The C backend lowers capturing lambdas to a
`{ fn, env }` closure struct; non-capturing lambdas remain C function
pointers.

A function-pointer or closure type may carry a compile-time `with rt_safe`
contract. `@rt_safe` / `@lifetime(callback)` code may call through that
type only when the bound function or closure is proven callback-safe (no
forbidden ops, no unproven/escaping captures). The contract is erased
before codegen.

A trait method signature written after `@rt_safe` inside a `trait` block is
the same contract on the trait: every `impl` of that method is checked as
if it were marked `@rt_safe`, and a violation names the impl function and
the trait method (#766).

```flow
let n: i32 = 5
let add_n: (i32) -> i32 = |x: i32| -> i32 { return x + n }
let result: i32 = add_n(10)  # 15
```

**Status notes:**
- Automatic free-variable capture is implemented (C backend).
- Escaping HOF ABI: declare `(T) -> R` (fat pointer `{fn, env}`); capturing
  lambdas heap-copy their env so they can be returned or passed to HOFs.
- Prefer `|params| -> Ret { … }` over the older manual
  `struct + self` closure idiom.

### 4.5 Pipe / Declarative Ordering and Search

**Status:** ✅

```flow-pseudocode
let ys = xs |> sort
let zs = xs |> sortBy [asc .key, desc .tie]
let i  = xs |> find(target)     # index of the first match, or -1
```

These name an intent. The compiler picks the implementation from a registry
of lowerings with cost models and applicability predicates
(`compiler/src/sort_plans.flow`).

| Surface | Meaning | Status |
|---------|---------|--------|
| `\|> sort`, `sort by`, `sortBy`, `descending`, `unique` | Order, in place, on `array<T, N>` | ✅ |
| `\|> find(t)` | First index equal to `t` under the same total order, else `-1` | ✅ |
| Plan selection (6 sort plans, 2 search plans) | Cheapest applicable, with a scratch budget | ✅ |
| Ordering hints (sortedness, integer range) through straight-line code | Skip-sort, reverse-only, counting sort, binary search | ✅ |
| `adaptive`, `general` | Shift the run estimate; pin the general plan | ✅ |
| `stable` / `unstable` | Parsed; every plan is stable today, so `unstable` buys nothing | ⚠️ |
| `with entropy`, `parallel`, `gpu`, `simd`, `compact`, … | Parsed, no specialization | ⚠️ |
| `flow explain` (`FLOWC_EXPLAIN=1`) | Print the plan, the costs, and every failed constraint | ✅ |

### 4.6 If-expressions

Value-producing conditionals (issue #252):

```flow-pseudocode
let x: i32 = if n > 0 { n } else { -n }
```

- Arms are **expressions** (not statement blocks).
- `else` is **required**.
- Lowers to a C ternary / MLIR `scf.if` with a value.

See [ordering.md](language/ordering.md),
[explainable-compilation.md](language/explainable-compilation.md), and
`examples/basics/declarative_sort.flow`.

**Related (library, not core syntax):** Dual / Tensor arithmetic overloads (`+ - * /`, scale, add_scalar) are implemented in the C generator + stdlib. See pattern-adoption notes and `examples/ml/autodiff/tensor_ops.flow`.

---

## 5. Statements

### 5.1 Statement Types

| Statement | Status |
|-----------|--------|
| Variable Declaration | ✅ (`let` / `let mut`) |
| Assignment | ✅ |
| Return | ✅ |
| If/Elif/Else | ✅ |
| While Loop | ✅ |
| For Loop | ✅ (`to` preferred; `..` alias) |
| `break` / `continue` | ✅ |
| `defer` | ✅ |
| Handle Statement | ✅ |
| Match Statement | ⚠️ (literals/structs/guards/`\|`/nested-literal fields/struct-in-struct patterns work; exhaustiveness is real for `bool` and enum/ADT variants via path/const patterns, minimal stub for plain integers) |
| Expression Statement | ✅ |

### 5.2 If Statement

**Grammar:**
```
if_stmt := 'if' expression block ('elif' expression block)* ('else' block)?
block := '{' statement* '}'
```

**Status:** ✅ Fully implemented

**Example:**
```flow-pseudocode
if x > 0 {
    printf("Positive\n")
} elif x < 0 {
    printf("Negative\n")
} else {
    printf("Zero\n")
}
```

### 5.3 While Loop

**Grammar:**
```
while_stmt := 'while' expression block
```

**Status:** ✅ Fully implemented. A counted `while i < n { ...; i = i + k }`
with `k` a positive integer constant lowers to the same C `for` as
`for i in … to n`, including SIMD hints and `memmove` copies; see
[C SIMD loops](language/c-simd-loops.md). `@max_iterations` and `continue`
keep the `while`.

**Example:**
```flow
let mut i: i32 = 0
while i < 10 {
    printf("%d\n", i)
    i = i + 1
}
```

### 5.4 For Loop

**Grammar:**
```
for_stmt := 'parallel'? 'for' IDENTIFIER 'in' expression ('..' | 'to') expression
            ('step' expression)? block
```

**Status:** ✅ Fully implemented. Prefix `parallel for` emits
`#pragma omp parallel for` under `#ifdef _OPENMP` in the C backend;
`flow` passes `-fopenmp` when the toolchain supports it, otherwise the
loop is correct and serial. Straight-line counted loops also get portable
SIMD hints, and recognized f32/f64 kernels lower to 128-bit `vector_size`
loops on x86-64 and arm64. See [C SIMD loops](language/c-simd-loops.md) and
[concurrency-vs-go.md](language/concurrency-vs-go.md).

**Example:**
```flow-pseudocode
# Basic for loop (both `to` and `..` are accepted)
for i in 0 to 10 {
    printf("%d\n", i)
}

# With step
for i in 0 to 100 step 5 {
    printf("%d\n", i)
}

# Data-parallel (OpenMP when available)
parallel for i in 0 to 1000 {
    data[i] = i * 2
}
```

### 5.5 Return Statement

**Grammar:**
```
return_stmt := 'return' expression?
```

**Status:** ✅ Fully implemented

### 5.6 Concurrency (language + stdlib)

There is **no** language-level `go` / `select` / `async` keyword. Concurrency
surfaces as:

| Surface | Where | Notes |
|---------|-------|-------|
| `parallel for` | Language (§5.4) | OpenMP when available |
| Channels, WaitGroup, mutex, threads | `lib/stdlib/concurrent.flow` | `channel_i32_select2` and `channel_i32_select4` |
| `Async` / `AsyncIO` effects | `lib/stdlib/async.flow` | `FiberAsync` (M:N), `ThreadedAsync`, `NetpollAsyncIO` |

Design + measured Go comparison: [language/concurrency-vs-go.md](language/concurrency-vs-go.md).
Async honesty: [language/async-effects.md](language/async-effects.md).

---

## 6. Effect System

The effect system provides capability-based side effect management through algebraic effects.

### 6.1 Effect Declaration

**Grammar:**
```
effect_decl := 'effect' IDENTIFIER '{' effect_operation* '}'
effect_operation := IDENTIFIER '(' parameters? ')' '->' type ','
```

**Status:** ✅ Fully implemented

**Example:**
```flow id=effects
effect Log {
    emit(message: string) -> void,
    level(lvl: i32) -> void,
}

effect FileSystem {
    read(path: string) -> string,
    write(path: string, content: string) -> void,
}

effect Notify {
    send(message: string) -> void,
}
```

### 6.2 Capability Declaration

**Grammar:**
```
capability_decl := 'capability' IDENTIFIER '{' 'effect' IDENTIFIER ',' method* '}'
method := 'function' IDENTIFIER '(' parameters? ')' '->' type block
```

**Status:** ✅ Fully implemented

**Example:**
```flow uses=effects id=logger
capability ConsoleLogger {
    effect Log,
    
    function emit(message: string) -> void {
        printf("%s\n", message)
    },
    
    function level(lvl: i32) -> void {
        printf("Log level: %d\n", lvl)
    },
}

capability ConsoleNotifier {
    effect Notify,

    function send(message: string) -> void {
        printf("notify: %s\n", message)
    },
}
```

### 6.3 Handle Statement

**Grammar:**
```
handle_stmt := 'handle' IDENTIFIER (',' IDENTIFIER)* 'with' IDENTIFIER (',' IDENTIFIER)* block
```

**Status:** ✅ Fully implemented with runtime dispatch (multi-effect /
multi-handler forms supported)

**Example:**
```flow uses=effects,logger
function place_order() -> void with Log, Notify {
    Log.emit("order placed")
    Notify.send("your order is on its way")
}

function main() -> i32 {
    handle Log with ConsoleLogger {
        Log.emit("Hello from effects!")
        Log.level(3)
    }
    # Multi-effect install (one capability may cover several effects)
    handle Log, Notify with ConsoleLogger, ConsoleNotifier {
        place_order()
    }
    return 0
}
```

### 6.3.1 Signature Effect Rows

**Grammar (function declaration):**
```
function_decl := 'function' IDENTIFIER '(' parameters? ')' '->' type
                 ('with' IDENTIFIER (',' IDENTIFIER)*)? block
```

**Status:** ✅ Implemented in Stable mode. Use `FLOWC_PERMISSIVE_EFFECTS=1`
for the legacy permissive compiler path.

A `with E1, E2` clause declares effects the function may perform. The body may
use those effects without a local `handle`. Callers must cover the row via an
enclosing `handle` or their own `with` clause. First-class types carry the same clause:
`(string) -> void with Log`. See `examples/effects/effect_rows.flow` and
[effects-showcase.md](effects-showcase.md).

**Example:**
```flow-pseudocode
function greet(name: string) -> void with Log {
    Log.emit(name)
}

let f: (string) -> void with Log = greet
```

### 6.4 Effect Implementation Details

Effects are implemented via vtable-based runtime dispatch:

1. Each effect generates a C struct for the handler vtable
2. A `_Thread_local` pointer tracks the current handler for each effect
   (safe across OS threads / `parallel for`)
3. `handle` blocks save/restore the handler pointer
4. Effect calls dispatch through the current handler's vtable

### 6.5 Tail-resumptive handlers

**Status:** ✅ 1.0 rule. Abort, retry, and multi-shot continuation capture
are reserved / future (`stability/surfaces.json` id `effects-multishot`).

A capability method is an ordinary function. Returning from it resumes the
effect call site exactly once (tail resumption). The method cannot:

- **Abort** the enclosing `handle` block (decline to resume)
- **Retry** the continuation with different state
- **Multi-shot** resume the same continuation more than once

`resume` and `resume_multi` are therefore not continuation operators inside
a capability method. The type checker rejects them with a diagnostic that
points at [effects-continuations.md](language/effects-continuations.md).

Model cancellation with an explicit `Result` or status code, and retry with
a loop in the caller plus a policy effect. Those patterns are the supported
encodings; see the cookbook in [effects-showcase.md](effects-showcase.md).

---

## 7. Module System

### 7.1 Import Declaration

**Grammar:**
```
import_decl := 'import' STRING
             | 'import' module_path ('{' symbols '}')?
             | 'import' module_path 'as' IDENTIFIER
```

**Status:** ✅ Dot-path imports + legacy string imports both work.
Prefer named modules; see [language/modules.md](language/modules.md).

**Example:**
```flow-pseudocode
import "lib/stdlib/math.flow"          # legacy string path
import std.math { sin, cos }           # named module + symbols
import verify.nat as nat               # aliased module
```

### 7.2 Export Declaration

**Grammar:**
```
export_decl := 'export' (function_decl | struct_decl | enum_decl | const_decl
                        | type_decl | distinct_decl | effect_decl
                        | capability_decl | theorem_decl)
             | 'export' IDENTIFIER (',' IDENTIFIER)*
```

**Status:** ✅ Fully implemented

**Example:**
```flow
export function add(a: i32, b: i32) -> i32 {
    return a + b
}

export struct Point {
    x: f32,
    y: f32
}

# File-level list form
function greet() -> i32 { return 1 }
export greet
```

### 7.3 Re-export Declaration

**Grammar:**
```
reexport_decl := 'export' 'import' module_path ('{' symbols '}')?
```

**Status:** ✅ Implemented (`tests/lang/test_reexport.flow`)

`export import M` makes every symbol `M` exports an export of the current file
as well. `export import M { a, b }` forwards only the named symbols, which must
be exported by `M`. A package's `lib.flow` can therefore aggregate its
submodules under one name.

```flow-pseudocode
# registry/packages/flowlm/src/lib.flow
export import .util
export import .model
export import .train { flm_train_step, flm_sample }
```

```flow-pseudocode
# consumer
import flowlm.lib { flm_model_init, flm_forward, flm_train_step }
```

Rules:

- Forwarding binds the declaring module's symbol. The declaration is emitted
  once no matter how many modules forward it.
- Re-exports chain: forwarding a module also forwards what that module
  forwarded.
- `export import M as name` is rejected. Re-export forwards symbols; use a
  plain `import ... as` for an alias.
- A forwarded name that collides with another exported declaration, or with a
  declaration in the forwarding file, is an error naming both source modules.

The self-hosted `flowc` parser does not accept `export import` yet.

### 7.4 Module Resolution

Import paths are resolved relative to:
1. Current file's directory
2. Project root
3. `lib/stdlib/` directory

### 7.5 `module` Blocks

`module X { ... }` is parsed and then flattened. The block name is discarded
and its declarations become globals, so `module` groups source text without
creating a namespace. See
[language/modules-namespacing.md](language/modules-namespacing.md) for the
current behavior, the collisions it allows, and what a real namespace would
cost.

---

## 8. Memory Model

### 8.1 Value Semantics

- Primitives: Pass by value (copied)
- Structs: Pass by value (deep copy)
- Arrays: Pass by reference (pointer semantics)
- Strings: Immutable, pass by pointer

Assignment and by-value calls copy. The C backend may treat a last use of
a uniquely owned function-scoped `let` or by-value parameter as a **move**
and elide the intermediate copy of a record update (`Name { ..p, f: v }`).
There is no `move` keyword; a later mention, a loop that can iterate, an
address-taken binding, a capture, or an update that reads the base keeps
the copy. Copy-on-write and implicit sharing are not inferred. Full rules:
[value-semantics.md](language/value-semantics.md). Destination-passing of
record updates into a `let`, assignment, or returned local is #732.

### 8.2 Stack vs Heap

| Type | Allocation |
|------|------------|
| Primitives | Stack |
| Small structs | Stack |
| Fixed arrays | Stack |
| Dynamic arrays | Heap (via malloc) |
| Strings | Static data section |

### 8.3 Pointer Operations

```flow
let x: i32 = 42
let p: ptr<i32> = &x       # Address-of
let val: i32 = *p          # Dereference
# Postfix chaining (field through index) is supported on the C backend:
#   cells[i].field   /   ptr[0].field
```

**Status:** ✅ Address-of, dereference, and `ptr[i].field` / postfix chaining on the C backend.
Example: `tests/runtime/test_pointers.flow`.

### 8.4 Lifetime Domains

Where a value lives is a second question from where the allocator put it. A
lifetime domain names how long it lives. Full description:
[lifetime-domains.md](language/lifetime-domains.md). Axiom §7 `request` and
`persistent` names: [lifetime-request-persistent.md](language/lifetime-request-persistent.md).

```text
callback  <  frame  <  request  <  session  <  application  <  persistent
```

`@lifetime(D)` goes on a function, where it declares the domain the frame runs
in, on a module static, where it declares the domain of that storage
(default `application`), and on a struct field, where it is a contract that
the field holds a `D`-domain reference. It is the only attribute allowed on a
static or a field. A value takes its domain from its allocation site: a local
belongs to the enclosing function's domain, a static to its own, and memory
from `arena_alloc` / `frame_alloc_*` of a module-static arena to that arena's
declared domain.

```flow-pseudocode
@lifetime(application)
let mut tail: span<f32> = null

@lifetime(session)
function setup() -> FrameArena { return frame_arena_create(1 << 16) }

@lifetime(frame)
function build(f: ptr<FrameArena>, n: i64) -> ptr<f32> {
    frame_begin(f)
    return frame_alloc_f32(f, n)
}

@lifetime(callback)
function process(input: span<f32>) -> f32 { return input[0] }
```

Five rules are checked, each an error in `--strict` and a warning in
`--lenient`:

| Rule | What it rejects |
|---|---|
| LD1 | storing a reference rooted in local storage into a static of a longer-lived domain, including through a field path, array element, or struct/array literal |
| LD2 | returning a reference into the annotated function's own frame, including inside a returned struct or array literal |
| LD3 | allocation: `callback` is `@rt_safe`; `frame` forbids heap create/destroy but allows bumping an arena |
| LD4 | calling a function whose declared domain outlives the caller's |
| LD5 | storing a shorter-lived reference into a field declared `@lifetime(D)` whose domain outlives the writer |

Domains are opt-in. An unannotated function has no domain and no rule fires
inside it. The annotation is erased after checking: every domain lowers to the
same C.

**Not checked** (documented rather than half-enforced): escape through a call,
an unannotated field of a struct reached only by pointer, a closure, or heap
storage; intra-function use after `arena_reset` / `frame_begin`; domains on
parameters or in types. Cross-module calls consult a compact effect/lifetime
summary for each public function (#765); see
[lifetime-domains.md](language/lifetime-domains.md) and
[domain-fields.md](language/domain-fields.md).

**Status:** ✅ C-backend type checker. Tests:
`compiler/fixtures/typecheck_rules/domain_arena_*.flow`,
`tests/lang/test_lifetime_domains.flow`,
`tests/lang/test_arena_domains.flow`,
`tests/lang/test_lifetime_request_persistent.flow`,
`tests/lang/test_domain_fields.flow`. Example:
`examples/audio/lifetime_domains.flow`.

### 8.5 Local Region Inference

Bindings in one function body are assigned an abstract region (`LOCAL`,
`PARAM`, or `UNKNOWN`). Distinct owned locals occupy distinct storage, so
references rooted at different locals are proven disjoint; a fresh local is
also disjoint from every parameter. Two parameters, a reassigned binding, a
call result, and two views of the same identity may alias. The analysis is
fail closed and annotation-free.

Proven-disjoint unit-stride copies lower to `memcpy`. Other copies keep the
ordered element loop.
`FLOWC_REGION_CHECK=1` diagnoses overlapping pointer/span arguments at a
call; `FLOWC_REGION_REPORT=1` writes per-binding remarks into the C.
Restrict emission (#731) is described in
[noalias.md](language/noalias.md).

Full description: [region-inference.md](language/region-inference.md).

**Status:** ✅ flowc, C backend. Tests: `tests/lang/test_region_inference.flow`,
`tests/cgen/region_inference.flow`, `tests/cgen/region_unproven.flow`.

---

## 9. Compilation Targets

### 9.1 C Backend

**Status:** ✅ Primary backend, fully functional

- Generates portable C99 code
- Full effect system support via vtables
- All control flow constructs
- Struct and array support

### 9.2 MLIR Backend

**Status:** ⚠️ Functional; control flow and arrays match the C backend, effects do not

- Functions, structs, arrays, if/else, while, for (`to` / `..` / `step`),
  `match`, `break` / `continue` / `defer` all lower and execute with the same
  exit code as the C backend. `tests/unit/test_backend_parity.py` runs the
  same programs through both and compares.
- Loops and matches with their own control flow lower to the `cf` dialect
  with block arguments carrying the merged locals; simple counted loops stay
  on `scf.for` so the elementwise vectorizer can rewrite them to
  `vector.transfer_read` / `vector.transfer_write` at VF=4.
- Effects, capabilities and `handle` are partial; module statics are
  unsupported and raise.
- Full CLI pass toggles + `--print-pass-pipeline`: see [mlir-opt-flags.md](language/mlir-opt-flags.md)

### 9.3 WebAssembly

**Status:** ✅ Via Emscripten (C or MLIR CPU backends); see [language/wasm.md](language/wasm.md)

- Paths: Flow → C → `emcc`, or Flow → MLIR → LLVM IR → `emcc`
  (`flow wasm --backend=c|mlir`, default `c`)
- Gfx canvas games link `runtime/gfx_wasm.c` + `-sASYNCIFY` on both backends
  (smoke: `examples/games/snake_gfx.flow --backend=mlir`)
- `--preload HOST@/vfs` → `emcc --preload-file` + `FORCE_FILESYSTEM` (both backends)
- `--link PATH` for extra runtime C (e.g. `runtime/flow_rt_support.c`); Cocoa `.m` skipped
- Doom-scale knobs: `--initial-memory`, `--asyncify-stack-size`, `--emcc-flag`
- `--fs` / `--threads` crossings remain C-only today
- Requires Emscripten locally; not required for all CI jobs
- No direct WASM emission; native Flow-in-WASM compiler deferred

### 9.4 JIT Execution

**Status:** ✅ `flow jit` compiles a program and runs it in memory with LLVM's ORC JIT

```
flow jit [--hot-reload] [--backend=auto|mlir|c] [--shape-spec=SPEC] <program.flow> [args...]
```

- Flow becomes LLVM IR, the JIT turns the IR into machine code in memory, links it there and
  calls `main`. No executable is written.
- `--backend=mlir` takes the IR from the MLIR backend (`mlir-opt`, `mlir-translate`).
  `--backend=c` takes it from the C backend through LLVM's clang. `auto`, the default, uses MLIR
  and turns to C for a program the MLIR backend does not support, or one that passes structs of
  a kilobyte or more by value, which LLVM compiles very slowly from MLIR.
- The Flow runtime and the package's `[native]` sources and libraries are linked into one shared
  library, which is cached and loaded into the process.
- The machine code is cached. An unchanged program starts without compiling. An edit to any
  module the program imports compiles it again.
- The program runs in the JIT's process, so sanitizers are left to `flow run --sanitize`.

**Hot reload.** With `--hot-reload` the program keeps running while its files are watched. When one
changes, the functions that differ are compiled and linked beside the old ones, and calls go to the
new ones from then on. A function is compiled again when its own code changes, or a constant it uses.
A function marked `@inline` is part of the functions that call it. An edit to it compiles those again,
and a call that is already under way keeps the copy it has.

- A function that was handed out earlier, such as a callback a window holds, runs its new code. So
  does a lambda, which keeps the values it captured.
- Module variables keep their values. A `let mut` number whose starting value was edited takes the
  new value. Data the program never writes comes from the new version.
- A call already under way finishes in the version it started in. `main` runs once, so an edit to
  `main` shows after a restart. A window shows new drawing code the next time it paints.
- When a type's layout changes, the program starts again, since its live data has the old layout.
- When the edit does not compile, the errors are printed and the program keeps running.
- Edits to `[native]` sources are read at the next start.

**Requirements:** LLVM with its shared library (`libLLVM`), for example `brew install llvm` on macOS.
`FLOW_LIBLLVM` names the library when it is installed elsewhere.

**Related:** `flow mlir-run` lowers MLIR to an object file, links an executable and runs it.

---

## 10. Domain / DSL Surfaces

These are first-class language / pre-parse surfaces shipped alongside the core grammar. Status is for `flowc`, the only C compiler, unless noted (see [self-hosting.md](project/self-hosting.md)).

### 10.1 `flow` / `evolves as` / representation

**Status:** ✅

Plant-style evolution blocks: `state` / `param` / `solver` (`rk4` and friends), `every`, `when` / `reaches` / `becomes`, and `represent phase_portrait {…}` (emits `{Name}_portrait_frame`).

- Design cards: [north-star.md](vision/north-star.md)
- Checklist: [pattern-adoption.md](project/pattern-adoption.md)
- Examples under `examples/evolution/` and `examples/compilers/`

### 10.2 Dynamics / `analyze` / LQR

**Status:** ✅ (pre-parse expander)

Legacy `dsys` / `dynamics { }` and vision-form `analyze plant { lqr { Q… R… → k… } }` (diagonal Q, scalar R, `n ≤ 8`) expand to Flow + helpers such as `dlqr_diag_q_scalar_u`.

- [dynamics-dsl.md](language/dynamics-dsl.md)
- Examples: `examples/control/spring_mass_lqr.flow`, `chain4_lqr.flow`

### 10.3 `field` / `boundary` / Laplacian PDE

**Status:** ✅ (Stage-1 expander in [`compiler/src/field_dsl.flow`](../compiler/src/field_dsl.flow), run by flowc before parse)

`field` / `boundary` / `evolves as laplacian` → `T_field_step` helpers. Heat demo and pattern-adoption #163.

### 10.4 Fill shaders

**Status:** ✅ Metal on macOS (`shader fill` + `flow shader`)

- [shaders.md](language/shaders.md)

### 10.5 Native graphics

**Status:** ✅ macOS Cocoa; Linux/Windows SDL2 (+ stub without headers)

- [graphics.md](language/graphics.md)
- `flow gfx`

### 10.6 GPU memory (stdlib)

**Status:** ✅ Metal path; stub elsewhere: [gpu-memory.md](library/gpu-memory.md)

CUDA/OpenCL backends are **not** shipping.

### 10.6.1 GPU descriptor checking

**Status:** ✅ flowc type checker ([descriptor errors](gpu/descriptor-errors.md))

The GPU resource structs of `lib/stdlib/gpu_resource_types.flow` and
`gpu_stage_codegen.flow` (textures, samplers, varyings, vertex attributes,
render targets, sampled pipelines and texture bindings) carry type rules
that flowc checks. A texture format that does not allow its usage, a
binding access the texture was not created for, and a vertex/fragment
interface mismatch at `gpu_stage_links` are compile-time type errors,
coded `GPU001` to `GPU062`.

A rule is checked when the fields it reads are compile-time constants:
literals, module `const` values, integer arithmetic and bit operations on
them, record updates and immutable `let` bindings. A field built at run
time (a parameter, a `let mut`, a call) is not folded, and the library
validators check it when the program runs. Every descriptor the checker
rejects also fails its validator, so the two never disagree on a constant
descriptor. Only the library's own declarations are checked. A program's
own struct with the same name is left alone. Decision recorded in
[Questions](project/Questions.md) (2026-10-08).

### 10.7 Recording and GIF output

**Status:** ✅ (headless recorder + pure-Flow stdlib encoder)

Two shipped surfaces for turning Flow programs into images and animations.

**Headless recorder.** `flow record <program.flow>` builds a gfx program
against the recording backend and runs it without a window, writing numbered
P6 PPM frames. The recorder logic itself is Flow (`lib/runtime/gfx_record.flow`);
`runtime/gfx_record.c` keeps only the `flow_gfx_*` ABI table and framebuffer.
Environment contract:

| Variable | Meaning | Default |
|----------|---------|---------|
| `FLOW_GFX_RECORD_DIR` | output directory for frames | `./frames` |
| `FLOW_GFX_RECORD_FRAMES` | stop after N presented frames | `240` |
| `FLOW_GFX_RECORD_SKIP` | keep every Nth frame | `1` |
| `FLOW_GFX_RECORD_KEYS` | scripted input windows, `first-last:keycode` CSV | none |

**Stdlib GIF encoder.** `lib/stdlib/gif.flow` is a GIF89a animated encoder in
pure Flow: fixed 256-entry palette (6x7x6 RGB cube plus 4 grays), correct
GIF-variant LZW (9 to 12 bit codes, clear/EOI, 4096-entry dictionary,
255-byte sub-blocks), and a NETSCAPE2.0 infinite-loop extension. Only libc
`fopen`/`fwrite`/`fputc`/`fclose` and `malloc`/`free` cross the FFI line.
Open-file state is held in module statics (section 3.3.1).

```flow-pseudocode
import stdlib.gif { gif_begin, gif_add_frame_rgb, gif_end }

function main() -> i32 {
    gif_begin("out.gif", 128, 128, 5)   # 5 cs/frame, loops forever
    gif_add_frame_rgb(pixels, 128, 128) # RGB24, row-major
    gif_end()
    return 0
}
```

- Example: `examples/graphics/gif_writer.flow` (24-frame animation)
- Tests: `tests/lang/test_gif_encoder.flow`, `tests/scripts/gif_flow_encoder.flow`
  (`scripts/tools/gif_check`, a GIF89a reader in Flow, decodes the output as
  ground truth)

---

## Appendix A: AST Node Reference

The compiler's AST is defined in [ast.flow](../compiler/src/ast.flow).
[parser.flow](../compiler/src/parser.flow) constructs those nodes.
For the compiler reading order, see [Compiler development](DEVELOPMENT.md).

## Appendix B: C Generator Capabilities

The C emitter lives in [cgen.flow](../compiler/src/cgen.flow).
Its regression cases live in [tests/cgen](../tests/cgen/), with executable
language cases in [tests/lang](../tests/lang/).

## Appendix C: Feature Implementation Matrix

Use the [feature coverage index](book/appendix-b-feature-coverage.md) to find
where a feature is taught and which limits the book records. Backend support
is verified by the relevant test suite:

| Surface | Evidence |
|---|---|
| Language programs | [tests/lang](../tests/lang/), run with `flow test-lang` |
| C generation | [tests/cgen](../tests/cgen/), run with `flow tool tests/cgen/run.flow` |
| MLIR output | [MLIR parity gate](../compiler/scripts/parity_mlir.flow) |
| MLIR execution and commands | [tests/mlir_commands](../tests/mlir_commands/) |
| GPU targets | [GPU lowering pipeline](gpu/lowering-pipeline.md) and its measured cases |
| Documentation examples | `flow tool doc_examples` |

Record the backend and toolchain when reporting a result. A passing example
establishes behaviour for that case; wider support needs its own evidence.
