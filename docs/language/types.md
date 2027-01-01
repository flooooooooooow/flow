# Types

<!-- Retained fragment URLs for earlier editions. -->
<a id="type-system"></a>
<a id="primitive-types"></a>
<a id="type-annotations-and-inference"></a>
<a id="fixed-size-arrays"></a>
<a id="spans"></a>
<a id="structs"></a>
<a id="pointers"></a>
<a id="type-aliases"></a>
<a id="generic-functions-and-structs"></a>
<a id="units-of-measure"></a>
<a id="rf-aliases"></a>
<a id="function-types-and-proposed-sum-types"></a>
<a id="type-identity-and-layout"></a>
<a id="type-safety"></a>
<a id="see-also"></a>

The [Types section of the specification](../LANGUAGE_SPEC.md#2-types) defines
primitive types, composite types, conversions, and units.
For a first introduction, read [Values and types](../book/02-values-and-types.md).

## Scalar types

| Family | Spelling |
|---|---|
| Signed integers | `i8`, `i16`, `i32`, `i64`, `i128` |
| Unsigned integers | `u8`, `u16`, `u32`, `u64`, `u128` |
| Floating point | `f32`, `f64` |
| Complex | `c64`, `c128` |
| Boolean | `bool` |
| Text | `string` |

Use `void` for an empty function result. See [primitive types](../LANGUAGE_SPEC.md#21-primitive-types) for overflow behaviour and floating-point comparisons.

## Arrays and views

| Type | Meaning |
|---|---|
| `array<f32, 4>` | Fixed array of four samples |
| `array<f32>` | Dynamic array of samples |
| `span<f32>` | Borrowed view for reading |
| `span<mut f32>` | Borrowed view for reading and writing |
| `ptr<f32>` | Pointer to a sample |

See [array parameters](functions.md#array-parameters) for a complete program and [spans](spans.md) for the borrowing rules.

## Find a type rule

| Topic | Read |
|---|---|
| Numeric, Boolean, string, and complex types | [Primitive types](../LANGUAGE_SPEC.md#21-primitive-types) |
| Arrays, structs, and pointers | [Composite types](../LANGUAGE_SPEC.md#22-composite-types) |
| Type annotations | [Type syntax](../LANGUAGE_SPEC.md#23-type-syntax) |
| Transparent and `distinct` aliases | [Type aliases and distinct types](../LANGUAGE_SPEC.md#24-type-aliases-and-distinct-types) |
| Explicit casts | [Explicit casts](../LANGUAGE_SPEC.md#25-explicit-casts) |
| Physical units | [Units of measure](../LANGUAGE_SPEC.md#26-units-of-measure) |
| Borrowed views | [Spans](spans.md) |
| Generic functions and structs | [Types and declarations](../book/08-types-and-declarations.md) |
| First-class function forms | [Lambdas and closures](../LANGUAGE_SPEC.md#44-lambdas--closures) |
| Stable identity and ABI layout | [Type identity](type-identity.md) |
| Storage lifetime | [Lifetime domains](lifetime-domains.md) and [domain fields](domain-fields.md) |

## Units and sample domains

The [units_si library](../../lib/stdlib/units_si.flow) defines SI units.
For an application that uses units, continue with
[Simulations and control](../guides/simulations.md).

RF sample types build on complex values. A transparent alias uses `type`,
while `distinct type` introduces a nominal type. The specification's
[alias rules](../LANGUAGE_SPEC.md#24-type-aliases-and-distinct-types) define
assignment and conversion behaviour.

## Practice

Use the [arrays](../tutorials/arrays.md), [structs](../tutorials/structs.md),
and [spans](../tutorials/spans.md) exercises alongside the book.
