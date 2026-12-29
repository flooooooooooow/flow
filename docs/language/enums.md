# Enums

An enum is a value that is one of several variants. A variant can carry values.

```flow
enum Shape {
    Circle(f64),
    Rect(f64, f64),
    Empty
}

function area(s: Shape) -> f64 {
    match s {
        Shape.Circle(r) => { return 3.14 * r * r }
        Shape.Rect(w, h) if w == h => { return w * w }
        Shape.Rect(w, h) => { return w * h }
        Shape.Empty => { return 0.0 }
    }
}

function main() -> i32 {
    println(area(Shape.Rect(2.0, 3.0)))
    return 0
}
```

`Shape.Rect(2.0, 3.0)` builds a value. A pattern `Shape.Rect(w, h)` matches that variant and
names its values. `_` skips one. A literal or another variant tests it.

A match that names variants has to cover all of them, or have a `_` arm. An arm with a guard
does not count as covering its variant. The compiler lists what is missing.

`s == Shape.Empty` tests for a variant without values.

## Variants as numbers

When no variant of an enum carries a value, `Kind.B` is a value of type `Kind`. Where an
integer goes, it is the number of the variant, counted from 0:

```flow
enum Kind { A, B, C }

struct Node { kind: i32 }

function main() -> i32 {
    let n = Node { kind: Kind.B }
    match n.kind {
        Kind.A => { println("a") }
        Kind.B => { println("b") }
        _ => { println("other") }
    }
    return 0
}
```

`let k = Kind.B` without a type gives a `Kind`. `Kind_B` is always the number.

An enum whose variants carry nothing also counts. `Kind.B` is a `Kind`, and it is the number of
the variant where an integer goes:

```flow
enum Kind { A, B, C }

function main() -> i32 {
    let k: Kind = Kind.B
    let n: i32 = Kind.C
    if k == Kind.B and n == Kind.C {
        println(n)
    }
    return 0
}
```

This prints `2`. `Kind_C` names the same number.

## Match as a value

A match gives a value to a `let`, an assignment or a `return`:

```flow
enum Shape { Circle(f64), Rect(f64, f64), Empty }

function area(s: Shape) -> f64 {
    return match s {
        Shape.Circle(r) => 3.14 * r * r,
        Shape.Rect(w, h) => w * h,
        Shape.Empty => 0.0
    }
}

function size(n: i32) -> string {
    let word = match n {
        0 => "none",
        1 => "one",
        _ => {
            let big = n > 100
            if big { "many" } else { "some" }
        }
    }
    return word
}
```

The value of an arm is its expression, or the last one of its block. An arm may also `return`,
`break` or `continue`. The match needs an arm for every case, and the arms have one type.

A match can be part of a larger expression:

```flow
function main() -> i32 {
    let n = 1
    println("found", match n { 0 => "none", 1 => "one", _ => "some" })
    return 0
}
```

It runs before the rest of its statement. After a call, a `?`, an `and` or an `or` in the same
statement, and in the condition of an `if` or a `while`, give the match to a `let` first.

## Type parameters

```flow
enum Found<T> { Some(T), None }

function first(xs: &[i32]) -> Found<i32> {
    if xs.len == 0 { return Found.None }
    return Found.Some(xs[0])
}
```

The type arguments of a constructor come from its values, or from where it goes: a declared
variable, a struct field, an argument, an assignment or the return type of the function. Anywhere
else, write them: `Found<i32>.None`.

An enum with type parameters and a variant `Ok(T)` or `Some(T)` works with `?`. The operator
gives the value of that variant, and returns the enum from the function for any other. The function
may return another value type, with the same error type:

```flow
import std.result { Result }

extern { function atoi(s: string) -> i32 }

function read_int(text: string) -> Result<i32, string> {
    if text == "" { return Result.Err("empty") }
    return Result.Ok(atoi(text))
}

function half(text: string) -> Result<f64, string> {
    let n: i32 = read_int(text)?
    return Result.Ok(n as f64 / 2.0)
}
```

## Layout

An enum that carries values is a struct with the field `tag: i32` and one field for each value.
The value of `Circle` is in `Circle_value`, and a second value in `Rect_value1`. The number of a
variant is also the constant `Shape_Circle`. The fields of the other variants are zero.

A pointer to the enum's own type can be a value, which gives trees:

```flow
enum Expr { Num(i64), Add(ptr<Expr>, ptr<Expr>) }
```

A variant holds at most four values. Use a struct for more.
