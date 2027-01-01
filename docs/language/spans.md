# Spans: borrowed views over contiguous storage

> **Status:** the concrete-element layer is implemented in the C backend.
> `span<T>`, `span<mut T>`, `span<T, N>` and the `&[T]` sugar all work today.
> Inference (bare `span`, `span<mut>`, `span<number>`, dependent extents) is
> not implemented and the parser says so. See the staging table at the end.

A span is a borrowed view over contiguous elements. It never owns its data,
never allocates, and never outlives the storage it points at. The design goal
is that **callers never write `span(...)`**. Any contiguous value borrows
into a span automatically, while element type, extent, mutability, and
lifetime stay visible to the compiler.

## The problem it replaces

Without spans, a function that works over a run of floats has to pick one of
these, and each one is wrong in a different way:

```flow
struct Vec {
    data: ptr<f32>,
    len: i32
}

function analyse(samples: ptr<f32>, n: i32) -> f32   # length can lie
function analyse(samples: array<f32, 512>) -> f32    # one extent only
function analyse(samples: Vec) -> f32                # forces a container
```

The pointer-and-length pair is the honest shape of the data, so the language
should carry it as one thing and check it.

## Declaring

Name the element type, and add an extent where the function depends on one:

```flow
function sum(values: span<f64>) -> f64 { }         # immutable view
function clear(values: span<mut i32>) { }          # mutable view
function processBlock(samples: span<f32, 512>) { } # static extent
```

`span<const T>` is accepted as an explicit spelling of `span<T>`.

Bare `span`, `span<mut>`, `span<const>`, `span[16]`, `span<number>`, and
dependent extents like `span<mut, source.extent>` are part of the design but
are not implemented. The parser rejects each one by name:

```text
error: bare `span` with inferred element type is not yet implemented in this
       compiler version
  Hint: name the element type, e.g. span<f32> or &[f32]
```

## Reading and writing through a span

A span exposes its length as `.len` and its elements by index. The type
checker gives `.len` the type `i64`. The C backend stores the length in the
span as an `int32_t`, and the MLIR backend stores an `i64`.
`len(values)` is accepted and means the same thing; `.len` is the canonical
spelling.

```flow
function sum(values: span<i32>) -> i32 {
    let mut acc: i32 = 0
    let mut i: i32 = 0
    while i < values.len {
        acc = acc + values[i]
        i = i + 1
    }
    return acc
}
```

Writing through a view requires `span<mut T>`:

```flow
function clear(values: span<mut i32>) {
    let mut i: i32 = 0
    while i < values.len {
        values[i] = 0
        i = i + 1
    }
}
```

```text
error: cannot write through `values`: span<i32> is an immutable view
       (declare it span<mut i32>)
```

## Bounds checks

An element of a span or a fixed array is checked when it is read, written or
addressed. The program stops when the index is outside. A negative index is
outside.

| Form | Allowed |
|---|---|
| `xs[i]`, `xs[i] = v`, `xs[i].field`, `&xs[i].field` | `0 <= i < len` |
| `&xs[i]` | `0 <= i <= len`. The address after the last element is a place to stop, with nothing to read |
| `xs[a..b]` | `0 <= a <= b <= len` |

```text
span index 4 out of bounds (len 4)
flow: span index out of bounds
```

A `ptr<T>` has no length, so an index into one is not checked. `p[a..b]` makes
a span from a pointer and takes your word for the bounds.

## Bounds checks in range loops

In `for i in 0 to samples.len`, the C backend drops the per-element bounds
check on `samples[i]`, because the loop bound proves the index is in range.
The proof holds only while the body leaves `samples` and `i` alone. If the
body assigns `samples`, takes its address, or rebinds or shadows `i`, the
checks stay in:

```flow
function sum_with_rebind(xs: &[i32], ys: &[i32]) -> i32 {
    let mut view: &[i32] = xs
    let mut sum: i32 = 0
    for i in 0 to view.len {
        if i == 1 {
            view = ys
        }
        sum = sum + view[i]  # checked: view was reassigned in the loop
    }
    return sum
}
```

`tests/cgen/span_bounds_elision.flow` covers the loop that drops the
check, and `tests/cgen/span_bounds_rebinding.flow` the loop that keeps it.

## Reference sugar

The bracket forms are sugar for the same semantic type:

| Sugar | Semantic type |
|---|---|
| `&[T]` | `span<const T>` |
| `&mut [T]` | `span<mut T>` |
| `&[T; N]` | `span<const T, N>` |
| `&mut [T; N]` | `span<mut T, N>` |

The sugar is desugared in the parser, so the two spellings produce one
internal type and are interchangeable everywhere:

```flow
function analyse(samples: span<f32>) -> f32
function analyse(samples: &[f32]) -> f32        # identical signature
function fft(frame: &[f32; 1024])
```

## Calling

Contiguous sources borrow implicitly. No wrapper, no cast:

```flow-pseudocode
let signal: array<f32, 512> = ...

analyse(signal)            # {signal, 512}
analyse(signal[4..12])     # {&signal[4], 8}
analyse(window)            # another span, passed through
```

A slice expression produces a span directly:

```flow-pseudocode
let middle: span<f32> = samples[128..256]
```

Bounds are ordinary expressions and may be runtime values. Literal bounds on
a fixed array give the slice a compile-time extent, which is what makes a
`span<T, N>` parameter checkable.

The same sources become a span in a `let`, a `return`, a struct literal field
and an assignment. `null` is the empty span in each of those places. A span is
not a pointer: write `&s[0]` for one.

Three sources borrow; everything else is an error:

| Source | Result |
|---|---|
| `array<T, N>` variable | `{ arr, N }` |
| slice `a[i..j]` | `{ &a[i], j - i }` |
| another span of the same element | passed through |
| `ptr<T>` | rejected: a pointer has no length |

```text
error: cannot borrow ptr<f32> into span<f32> for parameter 'values' of
       'analyse': a pointer has no length. Slice it instead, e.g. `p[0..n]`
```

Slicing supplies the missing length, so `analyse(p[0..n])` is fine.

## Static extent

A `span<T, N>` parameter checks the source length at the call site:

```text
error: static extent mismatch: parameter 'values' of 'matrix4' expects
       span<f32, 16> but the argument has length 4 (expected 16, got 4)
```

A source whose length is only known at runtime cannot form a static-extent
span at all:

```text
error: static extent mismatch: parameter 'values' of 'matrix4' expects
       span<f32, 16>, but the argument length is not known at compile time;
       a static-extent span cannot be formed from a dynamic length
```

## Lifetime

A span may not outlive its storage:

```flow expect-error
function invalid() -> span<i32> {
    let local: array<i32, 3> = [1, 2, 3]
    return local[0..3]
}
```

```text
error: span outlives borrowed storage `local` at line 3, column 5
```

The same check rejects assigning such a view to a module static, which
outlives every frame.

**What this catches, and what it does not.** This is a scope-local check.
[Local region inference](region-inference.md) is the separate pass that
proves two names in one function occupy disjoint storage. The span check
catches a `return` of a local array or of a span local
that borrows one, transitively through slice expressions, and the same value
assigned to a module static. In strict mode it follows a call: when a
function returns a span of its argument, a caller in the same module may not
return that result for a local's span.

```text
error: span outlives borrowed storage `orbit`: 'longer' returns a span of its
       argument, and the result is returned
```

It does **not** track borrows through unannotated struct
fields of a value reached only by pointer, closure environments, a call into
another module, or pointers taken out of a span.

**Pointers and strings.** Strict mode applies the same rule to a pointer and
to a `string`. The address of a local, or of an element or field of a local
array or struct, may not leave the function:

```flow expect-error
function invalid() -> ptr<i32> {
    let mut x: i32 = 1
    return &x
}
```

```text
error: pointer outlives local `x` at line 3, column 5
```

The check follows the address through a cast, through a local that holds
it, through a call that returns its argument, and into a field of a
returned struct literal:

```text
error: string outlives local `buf` at line 4, column 5
error: pointer outlives local `x`: 'same' returns its argument, and the result is returned
error: pointer outlives local `x`: it leaves in field 'at' at line 7, column 5
```

A local pointer that is given a new value points where that value points,
so a pointer that held a local's address and then heap storage may leave.

A local's address may not be stored where it outlives the function either:
in what a pointer parameter points to, in a global, or in a local struct
that is then returned.

```flow expect-error
struct Holder { at: ptr<i32> }

function invalid(out: ptr<Holder>) -> void {
    let mut x: i32 = 1
    out.at = &x
}
```

```text
error: pointer outlives local `x`: it is stored in what 'out' points to, which the caller keeps at line 5, column 5
error: pointer outlives local `x`: it leaves in 'h' at line 5, column 5
```

A function may lend a local to what a parameter points to and put the old
value back: the store is an error only when no later assignment in the
function gives that place another value. A function with a declared
lifetime domain is checked by the [domain rules](domain-fields.md) instead.

A local struct may hold a local's address while the function runs. The
check tracks each field of a struct variable, so another field of the same
struct may leave, and a field that is given a new value holds that value.

The store may be made by a callee. The checker records, for each function,
which pointer parameter it stores in what another parameter points to. A
function that passes its parameters on to one that stores has the same
record. A call that hands a local's address to such a parameter is then
judged like the store itself:

```flow expect-error
struct Holder { at: ptr<i32> }

function keep(out: ptr<Holder>, v: ptr<i32>) -> void {
    out.at = v
}

function invalid(out: ptr<Holder>) -> void {
    let mut x: i32 = 1
    keep(out, &x)
}
```

```text
error: pointer outlives local `x`: 'keep' stores it in what 'out' points to, which the caller keeps at line 9, column 5
error: pointer outlives local `x`: 'keep' stored it in 'h', which is returned at line 6, column 5
```

The second message is for `keep(&h, &x)` followed by `return h` or
`return h.at`. The callee may be declared after its caller. A call that
stores into a local struct is sound while the struct stays in the function,
a callee that only reads through the pointer stores nothing, and a later
call that gives the same target another value takes the first one back.

The address may also pass through memory. A local array or struct that was
given a local's address holds it, and a pointer read back out of it points
into that local. A local pointer to the heap, or to memory a call returned,
carries the local once the address is stored through it: the pointer may
not be returned, stored where the caller keeps it, or handed to a callee
that stores it.

```flow expect-error
struct Node { at: ptr<i32> }

extern {
    function malloc(n: i64) -> ptr<u8>
}

function invalid() -> ptr<Node> {
    let mut x: i32 = 1
    let n: ptr<Node> = malloc(8) as ptr<Node>
    n.at = &x
    return n
}
```

```text
error: pointer outlives local `x`: it is stored in what 'n' points to, which is returned at line 11, column 5
error: pointer outlives local `x` at line 5, column 5
```

The second message is for `t[0] = &x` followed by `return t[0]`, with `t`
a local array. A copy of the pointer (`let m: ptr<Node> = n`) carries what
`n` carries. Giving the same place another value (`n.at = keep`) ends it.
An array is tracked as a whole: once one element holds a local's address,
a pointer read from any element is treated as pointing there.

A pointer read out of memory is followed to where it was read from. A
store through it changes memory that the owner still reaches, in one
expression or through a variable.

```flow expect-error
struct Node { at: ptr<i32>, next: ptr<Node> }
struct List { first: ptr<Node>, count: i32 }

function invalid(l: ptr<List>) -> void {
    let x: i32 = 7
    let q: ptr<Node> = l.first
    q.at = &x
}
```

```text
error: pointer outlives local `x`: it is stored in what 'q' points to, and 'q' was read from what 'l' points to, which the caller keeps at line 7, column 5
```

`l.first.at = &x` is refused the same way. So is a callee that makes the
store (`link(out, &x)` where `link` writes `l.first.at = p`), and a local
list that is returned after the store. Putting the old value back before
the function ends is accepted, as it is for a direct store.

A call through a function value has no known callee. The check assumes the
worst of it: it may return any argument, and it may store any argument in
what another argument points to.

```flow expect-error
struct Node { at: ptr<i32>, next: ptr<Node> }

function invalid(f: (ptr<Node>, ptr<i32>) -> void, out: ptr<Node>) -> void {
    let x: i32 = 7
    f(out, &x)
}
```

```text
error: pointer outlives local `x`: 'f' is a function value, which may store it in what 'out' points to, which the caller keeps at line 5, column 5
```

A function value cannot keep an argument in a global, because every
function it could be has passed the rule against that. So `f(&x)` with a
result that is not a pointer is accepted: there is nowhere for the address
to stay.

A `cfn` value is a call into C and is trusted like one. `f(v, &n)` with
`f: cfn(ptr<void>, ptr<i64>) -> i32` is accepted.

A callee can also move a pointer from one argument to another. `copy` below
never sees `x`. It reads a pointer out of `src` and stores it in `out`, and
the caller's `b` holds `&x`:

```flow expect-error
struct Box { inner: ptr<i32> }
struct Shelf { at: ptr<i32> }

function copy(out: ptr<Shelf>, src: ptr<Box>) -> void {
    out.at = src.inner
}

function invalid(out: ptr<Shelf>) -> void {
    let x: i32 = 7
    let b: Box = Box { inner: &x }
    copy(out, &b)
}

function main() -> i32 {
    return 0
}
```

```text
error: pointer outlives local `x`: 'copy' reads it out of an argument and stores it in what 'out' points to, which the caller keeps at line 11, column 5
```

The same holds when the callee copies a whole struct that holds the pointer
(`out.box = src.box`), when it reads the pointer into a variable first, and
when it passes both arguments to a function that does the move. A function
value is assumed to move a pointer between any two of its arguments.

Not followed: a call into C, which is trusted to keep nothing.
Lifetime domains
do follow a borrow through a static-rooted field path, an annotated field,
and a struct or array literal; see
[domain-fields.md](domain-fields.md). Other escapes compile today and are
unsound; treat them as a known gap until layer 2 lands.

**With lifetime domains.** [Lifetime domains](lifetime-domains.md) generalise
this check. A function annotated `@lifetime(callback)` or `@lifetime(frame)`
gets the same escape analysis over pointers as well as spans, and its
diagnostic names both domains instead of just the storage:

```text
error: lifetime domain escape: `scratch` lives in the `callback` domain but is
       stored in `tail`, which lives in the `application` domain (a
       longer-lived domain may not hold a reference to a shorter-lived one)
```

Where both checks apply to one assignment or return, only the domain
diagnostic is emitted. Without an annotation nothing changes: the span message
above is what you get. The two share their gaps exactly, since the domain
checker is built on `_span_origin` and `_function_local_storage`.

## Mutability

`span<mut T>` may only borrow storage declared `let mut`. Borrowing a `let`
binding mutably is an error at the call site, naming the binding:

```text
error: cannot borrow `samples` mutably; it is declared with `let`
```

`span<const T>` borrows from either. A `span<mut T>` may be passed where a
`span<const T>` is expected; the reverse is rejected.

## Lowering

A span is a two-word value, not a heap object:

```c
#ifndef FLOWC_SPAN_float
#define FLOWC_SPAN_float
typedef struct { float* data; int32_t len; } flowc_span_float;
#endif
```

One typedef is emitted per element type actually used by the program;
`span<T>` and `span<mut T>` share it. Static extents keep the same
representation so one function body serves both; the extent is a
compile-time fact used for checking, and a `span<T, N>` argument is checked
against the source length at the call site.

A whole function, source and generated C (the per-access bounds check on
`values[i]` is elided here for readability; it compares the index against
`values.len`):

```flow
function total(values: span<i32>) -> i32 {
    let mut acc: i32 = 0
    let mut i: i32 = 0
    while i < values.len {
        acc = acc + values[i]
        i = i + 1
    }
    return acc
}
```

```c
#ifndef FLOWC_SPAN_int32_t
#define FLOWC_SPAN_int32_t
typedef struct { int32_t* data; int32_t len; } flowc_span_int32_t;
#endif

int32_t total(flowc_span_int32_t values) {
    int32_t acc = 0;
    int32_t i = 0;
    while (i < values.len) {
        acc = (acc + (values).data[i]);
        i = (i + 1);
    }
    return acc;
}
```

Calling it with a fixed array borrows in place:

```c
total(((flowc_span_int32_t){ .data = (int32_t*)(xs), .len = (int32_t)4 }))
```

and a slice becomes a pointer offset:

```c
total(((flowc_span_int32_t){ .data = (int32_t*)(((xs)) + (2)), .len = (int32_t)((5) - (2)) }))
```

The Rust bindings and C header emitters use the same `flowc_span_<ctype>`
layout; see [export ABI](export-abi.md).

## Staging

| Capability | Status |
|---|---|
| `span<T>` / `span<mut T>` concrete element types | ✅ C backend |
| `span<const T>` explicit spelling | ✅ C backend |
| `&[T]` / `&mut [T]` sugar | ✅ parse-time desugar |
| Auto-borrow from fixed arrays and slices | ✅ C backend |
| Span-to-span pass-through (`mut` to `const` narrowing) | ✅ C backend |
| Slice expressions producing spans | ✅ literal and runtime bounds |
| Static extent `span<T, N>` / `&[T; N]` with length checking | ✅ C backend |
| `.len` and `len(s)` | ✅ C backend |
| Element read / write through a span | ✅ write requires `span<mut T>` |
| Pointer arguments rejected (no length) | ✅ |
| Escape checking (`span outlives borrowed storage`) | ⚠️ direct cases, and calls inside one module in strict mode; see [Lifetime](#lifetime) |
| Spans in the MLIR / JS / Python backends | ❌ C backend only |
| Bare `span` with full inference | ❌ layer 2 |
| `span<mut>` / `span<const>` without an element type | ❌ layer 2 |
| Dependent extents (`span<mut, source.extent>`) | ❌ layer 2 |
| `span<number>` and other trait-shaped element constraints | ❌ layer 2 |
| Span methods (`fill`, `reduce`, iteration) | ❌ layer 2 |
| Spans as struct fields | ⚠️ domain-checked when the field or its static is annotated; see [domain-fields.md](domain-fields.md) |

The four layer-2 spellings (`span`, `span<mut>` / `span<const>`,
`span<number>`, `span<mut, source.extent>`, plus `span[N]`) are rejected at
parse time with a message saying they are not implemented in this compiler
version.

Example: [examples/basics/spans.flow](../../examples/basics/spans.flow) ·
Tests: `tests/lang/test_spans.flow`

A span is already a `{pointer, length}` view. Crossing into C with that
shape uses the [zero-copy FFI buffer ABI](ffi-buffer.md); do not pack the
elements into a second buffer when the layout already matches.

When flowc can prove two span arguments do not overlap, generated C
extracts restrict-qualified `.data` temporaries so the vectorizer sees
the disjointness. The span value itself stays a struct. See
[noalias.md](noalias.md).

Related: [types.md](types.md) ·
[lifetime-domains.md](lifetime-domains.md) ·
[noalias.md](noalias.md) ·
[LANGUAGE_SPEC](../LANGUAGE_SPEC.md)
