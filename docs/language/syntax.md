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
        Mode_Double => double,
        Mode_Triple => triple,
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

## Generic calls

A generic function takes its type arguments from the call, or from the
arguments when the call leaves them out.

```flow
struct Box<T> { value: T }

function wrap<T>(v: T) -> Box<T> {
    return Box<T> { value: v }
}

function main() -> i32 {
    println(wrap(7).value, wrap<f64>(1.5).value)
    return 0
}
```

A bare integer literal is an `i32` and a bare float literal an `f64`, unless
another argument gives the type: in `maxof(n, 6)` with an `i64` `n`, `T` is
`i64`. When no argument names a type parameter, write it out. The checker
reports the call otherwise.
