# Vector types

> **Status:** `vecN<T>` is checked in strict mode and compiled by the C
> backend and the MLIR backend.

`vecN<T>` is N lanes of one scalar type, held in one value. `vec32<u8>` is
32 bytes and `vec4<f32>` is four floats. The C backend writes it as a
vector type of the C compiler, so one operation on the value is one or two
machine instructions on x86-64 and arm64.

The lane type is an integer or a float of 8, 16, 32 or 64 bits. The lane
count is 2, 4, 8, 16, 32 or 64.

```flow
function has_byte(data: span<u8>, b: u8) -> bool {
    let needle = b as vec32<u8>
    let mut pos = 0
    while pos + 32 <= data.len {
        if vec_any(vec_load<vec32<u8>>(data, pos) == needle) { return true }
        pos += 32
    }
    while pos < data.len {
        if data[pos] == b { return true }
        pos += 1
    }
    return false
}

function main() -> i32 {
    let mut text: [u8; 40]
    for i in 0 to 40 {
        text[i] = (i + 1) as u8
    }
    if has_byte(text[0..40], 37) { return 0 }
    return 1
}
```

## Shuffling bytes

`vec_shuffle(table, index)` takes two `vec16<u8>` and picks bytes of the
table. Lane `k` of the result is `table[index[k]]` when `index[k]` is below
16, and 0 when it is 16 or more, 128 and up included. Every target follows
that rule. It is `i8x16.swizzle` on wasm32. With the C backend it is `tbl` on
AArch64. On x86-64 with SSSE3
it is `pshufb` with the large indexes set to 255 first, and without SSSE3 it
is a loop. With the MLIR backend, wasm32 needs `--simd128` for `swizzle`, and other
targets read the table one lane at a time.

`vec_shuffle_fast()` is true where the shuffle is one instruction or two.
`std.byte_dfa` uses it to keep its one byte search elsewhere.

```flow
function digits(low: vec16<u8>) -> vec16<u8> {
    let mut hex: [u8; 16]
    for i in 0 to 16 {
        hex[i] = (if i < 10 { 48 + i } else { 87 + i }) as u8
    }
    return vec_shuffle(vec_load<vec16<u8>>(hex[0..16], 0), low)
}

function main() -> i32 {
    let d = digits(11 as vec16<u8>)
    return (d[0] as i32) - 98
}
```

## Making a vector

| Form | Value |
|---|---|
| `x as vec32<u8>` | 32 copies of the scalar `x` |
| `<1.0, 2.0, 3.0, 4.0>` | a literal. It has `i32` or `f32` lanes, and takes the lane type of the `let` it initializes or the vector it is combined with |
| `vec_load<vec32<u8>>(data, i)` | the 32 lanes from `data[i]`, a `span<u8>`. The program stops when one of them is outside the span |
| `vec_load<vec32<u8>>(p)` | the 32 lanes at `p`, a `ptr<u8>`, with no check |
| `v as vec4<u64>` | the bytes of `v` read as another vector type of the same size |

`vec_store(data, i, v)` writes the lanes of `v` into a span from `data[i]`,
and is checked the same way. `vec_store(p, v)` writes them to a pointer. No
load or store needs an aligned address.

The check is two compares for the whole block, however many lanes it has.

## Lanes

`v[i]` reads lane `i` and `v[i] = x` writes it, on a `let mut`.

```flow
function ramp() -> vec4<i32> {
    let mut v: vec4<i32> = 0 as vec4<i32>
    for i in 0 to 4 {
        v[i] = i * 10
    }
    return v
}

function main() -> i32 {
    let v: vec4<i32> = ramp()
    return v[3] - 30
}
```

## Operators

An operator takes two vectors of one type and works lane by lane.

| Operators | Lanes |
|---|---|
| `+` `-` `*` `/` and unary `-` | integer and float |
| `%` `&` `|` `^` `<<` `>>` | integer |
| `==` `!=` `<` `<=` `>` `>=` | integer and float |

A scalar operand is refused. Write it as a vector: `v + (1 as vec4<i32>)`.

The run-time checks on scalar division and shifts do not cover vectors. A
lane divided by zero, or shifted by its width or more, has no defined
result.

## Masks

A comparison gives a mask. A mask is a vector of integer lanes of the same
width as the operands: each lane is all ones where the comparison holds and
zero elsewhere. Two `vec32<u8>` compare to a `vec32<u8>` of 255 and 0. Two
`vec4<f32>` compare to a `vec4<i32>` of -1 and 0. Unsigned lanes compare as
unsigned.

Masks combine with `&`, `|` and `^`. Three builtins read one:

| Builtin | Result |
|---|---|
| `vec_any(m)` | `true` when some lane is nonzero |
| `vec_all(m)` | `true` when every lane is nonzero |
| `vec_mask(m)` | a `u64`. Bit `i` is the top bit of lane `i` |

```flow
function first_at_least(v: vec8<u16>, floor: u16) -> i32 {
    let mut bits: u64 = vec_mask(v >= (floor as vec8<u16>))
    if bits == 0 { return 8 }
    let mut at: i32 = 0
    while (bits & 1) == 0 {
        bits = bits >> 1
        at = at + 1
    }
    return at
}

function main() -> i32 {
    let mut v: vec8<u16> = 0 as vec8<u16>
    for i in 0 to 8 {
        v[i] = (i * 100) as u16
    }
    return first_at_least(v, 450) - 5
}
```

A program that declares a function named `vec_any`, `vec_all`, `vec_mask`,
`vec_shuffle`, `vec_shuffle_fast`, `vec_load` or `vec_store` keeps its own.

## What stays unchecked

A `vecN<T>` outside the shapes above keeps the behaviour it had before the
type was checked: three lanes, or a lane that is itself a vector (the
register tiles of the MLIR optimizer). The checker treats it as an unknown
type.

## In C

`vec32<u8>` is `uint8_t __attribute__((vector_size(32)))`. A load and a
store go through `memcpy`, which GCC and Clang compile to one unaligned
move.

On x86-64, `vec_any`, `vec_all` and `vec_mask` read 16 bytes at a time, or 32
with AVX2, and test them with `ptest` or `pmovmskb`. On other processors they
read the vector as 64-bit words, and `vec_mask` gathers the top bits of each
word with one multiply.

GCC compares a vector wider than the registers one lane at a time. The
generated C splits such a comparison into pieces that fit.

## In MLIR

`vec32<u8>` is `vector<32xi8>`. Loads, stores, comparisons and casts are
operations of the `llvm`, `arith` and `vector` dialects on that type.

Related: [c-simd-loops.md](c-simd-loops.md) ·
[types.md](types.md) ·
[LANGUAGE_SPEC](../LANGUAGE_SPEC.md)
