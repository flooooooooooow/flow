# Flow syntax

<!-- Retained fragment URLs for earlier editions. -->
<a id="keywords"></a>
<a id="literals"></a>
<a id="comments"></a>
<a id="operators"></a>
<a id="arithmetic"></a>
<a id="comparison"></a>
<a id="logical"></a>
<a id="bitwise"></a>
<a id="statements"></a>
<a id="variable-declaration"></a>
<a id="assignment"></a>
<a id="function-definition"></a>
<a id="control-flow"></a>
<a id="match"></a>
<a id="struct-definition"></a>
<a id="extern-block"></a>
<a id="expressions"></a>
<a id="function-call"></a>
<a id="struct-literal"></a>
<a id="array-literal"></a>
<a id="field-access"></a>
<a id="index-access"></a>
<a id="pipeline"></a>
<a id="grammar-simplified-ebnf"></a>

The [language specification](../LANGUAGE_SPEC.md) owns syntax rules.
Use this index to find a construct. Pipeline examples follow below.

| Construct | Specification |
|---|---|
| Keywords, literals, and comments | [Lexical structure](../LANGUAGE_SPEC.md#1-lexical-structure) |
| Operators and precedence | [Expressions](../LANGUAGE_SPEC.md#4-expressions) |
| Variables, constants, and functions | [Declarations](../LANGUAGE_SPEC.md#3-declarations) |
| Conditions, loops, and returns | [Statements](../LANGUAGE_SPEC.md#5-statements) |
| Effects and handlers | [Effect system](../LANGUAGE_SPEC.md#6-effect-system) |
| Imports and exports | [Module system](../LANGUAGE_SPEC.md#7-module-system) |
| Evolution and domain syntax | [Domain surfaces](../LANGUAGE_SPEC.md#10-domain--dsl-surfaces) |

For practice, use the [exercise map](../tutorials/README.md).
The [grammar guide](grammar.md) explains the scope of the EBNF grammar.

## Struct field defaults

A field can have a default. A literal may leave that field out.

```flow
struct P { x: i32 = 3, y: i32 }

function main() -> i32 {
    let p: P = P { y: 1 }
    return p.x - 3
}
```

A default is a literal, a `const` or an enum variant, and it has the field's
type. A field without a default is still required. A record update
(`P { ..base }`) takes a missing field from its base.

## Variant tests

`x is .Variant(_)` is a `bool` that is true when `x` holds that variant.

```flow
enum Shape { Circle(f64), Empty }

function main() -> i32 {
    let s: Shape = Shape.Circle(1.0)
    if s is .Circle(_) { return 0 }
    return 1
}
```

The test binds no names. Write one `_` for each payload, or leave the
parentheses out. When two enums have a variant of the same name, write
`x is Enum.Variant(_)`.

## Pipelines

`|>` is forward composition: the value on the left becomes an argument to the
call on the right. It is left-associative, so a chain reads top-to-bottom in
the order the data flows.

```flow-pseudocode
x |> f            # f(x)
x |> f(y)         # f(x, y)      . piped value is prepended
x |> obj.m(y)     # obj.m(x, y)  . works for method calls too
a |> f() |> g()   # g(f(a))      . left-associative chain
```

By default the piped value is inserted as the first argument. A single `_`
placeholder overrides that, routing the piped value to whichever slot you mark
instead:

```flow-pseudocode
signal |> lowpass(cutoff)      # lowpass(signal, cutoff)
value  |> clamp(0.0, _, 1.0)   # clamp(0.0, value, 1.0)
x      |> mix(_, sidechain, k) # mix(x, sidechain, k)  . explicit leading slot
```

At most one `_` may appear per stage. The piped value fills exactly one slot,
so two placeholders would duplicate it and are rejected at parse time.

### Fork blocks

A fork block applies several pipelines to the *same* value and collects the
results into a record:

```flow-pseudocode
let s: Stats = n |> Stats {
    doubled  = twice,
    squared  = square,
    plus_ten = add(_, 10),
}
# == Stats { doubled: twice(n), squared: square(n), plus_ten: add(n, 10) }
```

Each `field = stage…` branch is the pipeline `source |> stage…`, so branch
stages compose (and take placeholders) exactly like any other pipeline. Branches
use `=` (instead of the struct-literal `:`) so the fork and the record it builds read
distinctly. The block lowers to a struct literal of the named record, which is
type-checked against that struct's declared fields like any other literal. The
result is itself a value, so a fork can sit mid-pipeline: `x |> R { … } |> f`.

Dropping the record name makes it anonymous: the record type is inferred
rather than declared:

```flow-pseudocode
let s = n |> {
    doubled  = twice,
    squared  = square,
    plus_ten = add(_, 10),
}
# s : { doubled: i32, squared: i32, plus_ten: i32 }, inferred from the
# return types of twice / square / add . no struct declared anywhere.
```

Each field takes the return type of the function its branch pipeline ends in, so
branches must bottom out in a call whose return type is known; a branch that
can't be typed structurally (e.g. a method call on an inferred receiver) has to
name the record instead. Anonymous records with the same field signature share
one synthesized type.

Whether named or anonymous, the piped value is evaluated once and shared
across every branch: a non-trivial `source` (a call rather than a variable) is
hoisted to a temporary binding just above the statement, so `frames(1024)` in
`x |> frames(1024) |> { … }` runs a single time no matter how many branches read
it.

### `choose`: a state-driven stage

A `choose` stage selects which pipeline runs based on a value, so the shape of
the computation can depend on state:

```flow-pseudocode
return x
    |> choose mode.tag {
        Mode.Double => double,
        Mode.Triple => triple,
    }
    |> normalize
```

Each `pattern => stage` arm is a pipeline over the piped value; `choose` applies
the arm the selector matches. It lowers to a hoisted `let mut __choose : T` plus
a `match` that assigns the chosen arm (`T` is the arms' common return type), so
the result is an ordinary value that flows on to later stages. The source is
evaluated once, like a fork. `choose` is contextual: `x |> choose(a, b)` and a
bare `x |> choose` stay ordinary calls. Only `choose selector { … }` is the
stage form.

## Short forms

```flow
function main() -> i32 {
    let mask: u32 = 0xFFFF_FFFF
    let bits: i32 = 0b1010
    let letter: i32 = 'a'
    let mut flags: u32 = 12
    flags &= 10          # also |=  ^=  <<=  >>=

    let xs: array<i32, 4> = [1, 2, 3, 4]
    for x in xs { println(x) }
    let head: &[i32] = xs[..2]
    for i, x in head { println(i, x) }
    return 0
}
```

A character is its code, an `i32`. `xs[..b]` starts at zero. `for x in xs`
walks an array, a span or a string.

## `match` as a value

```flow
function doubled(k: i32) -> i32 {
    let v: i32 = match k { 1 => 10, _ => 20 }
    return match v { 10 => 20, _ => 40 }
}
```

A `match` gives the value of a `return`, of a `let` with a type and of an
assignment to a name. The last value of each arm is the value. Every case needs
an arm.

## Methods of `impl Type`

```flow
struct Counter { n: i32 }

impl Counter {
    function bump(&self) { self.n = self.n + 1 }
    function get(self) -> i32 { return self.n }
}
```

`c.bump()` calls `Counter_bump` with the address of `c`. `&self` is a pointer,
`self` is the value and `Self` is the type. A function named `bump` wins over
the method.

### Methods of a generic type

```flow
struct Cell<T> { v: T }

impl<T> Cell<T> {
    function get(self) -> T { return self.v }
    function put(&self, v: T) { self.v = v }
}

function main() -> i32 {
    let mut c: Cell<i32> = Cell<i32> { v: 1 }
    c.put(5)
    return c.get() - 5
}
```

`c.put(5)` on a `Cell<i32>` is written as `Cell_put<i32>(&c, 5)` before the
program is parsed. The receiver must be a name, a field or an element whose
type is written, such as `let mut c: Cell<i32> = ...`. A chain like
`a.b().c()` and a method with type parameters of its own are not resolved.

### Trait calls on a bounded parameter

```flow
struct Sq { s: i32 }

trait Area {
    function area(self) -> i32
}

impl Area for Sq {
    function area(self) -> i32 { return self.s * self.s }
}

function doubled<T: Area>(x: T) -> i32 { return x.area() * 2 }

function main() -> i32 {
    return doubled(Sq { s: 3 }) - 18
}
```

Each instance of `doubled` calls the `area` of its own type. A struct with no
such method is refused where the call writes the type argument.

## `dyn Trait`

```flow
trait Shape {
    function area(self) -> i32
}

struct Sq { s: i32 }

impl Shape for Sq {
    function area(self) -> i32 { return self.s * self.s }
}

function main() -> i32 {
    let s: Sq = Sq { s: 3 }
    let d: dyn Shape = &s as dyn Shape
    return d.area() - 9
}
```

`d` holds a pointer to `s` and which type it is. `s` is borrowed: it has to
outlive `d`, and a change to `s` shows through `d`.

Write `export trait` to use the trait from other files:

```flow
export trait Shape {
    function area(self) -> i32
}

export function total(a: dyn Shape, b: dyn Shape) -> i32 {
    return a.area() + b.area()
}

struct Rect { w: i32, h: i32 }

impl Shape for Rect {
    function area(self) -> i32 { return self.w * self.h }
}

function main() -> i32 {
    let r: Rect = Rect { w: 2, h: 5 }
    let d: dyn Shape = &r as dyn Shape
    return total(d, d) - 20
}
```

With the trait and `total` in `shape.flow`, a file that has the rest starts
with `import shape { Shape, total }`.

A type that implements the trait can be in any file. Every method of an
exported trait takes `self`. Without `export`, the trait, its impls and the
`dyn` are in one file.
