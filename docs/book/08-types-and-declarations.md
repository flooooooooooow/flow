# 8. Types and declarations beyond the core

Flow has wide integers, complex values, nominal types, units, generics, enums, traits, constants, module state, and code-generation attributes. Every `flow` block in this chapter is compiler-checked in CI.

## 8.1 Complete scalar set

| Family | Types |
|---|---|
| Signed integers | `i8`, `i16`, `i32`, `i64`, `i128` |
| Unsigned integers | `u8`, `u16`, `u32`, `u64`, `u128` |
| Floating point | `f32`, `f64` |
| Complex | `c64`, `c128` |
| Logical | `bool` |
| Text | `string` |
| Empty result | `void` |

```flow
function scalar_demo() -> f64 {
    let mask: u64 = 0xFFFF
    let large: i128 = 9000000000000000000 as i128
    let z: c128 = c128(3.0, 4.0)
    let magnitude: f64 = cabs(z)
    if mask > 0 and large > 0 {
        return magnitude
    }
    return 0.0
}
```

## 8.2 Floating-point order

Ordinary comparisons use IEEE rules. Declarative sorting uses a deterministic IEEE total order so NaNs and signed zero have stable positions. See [`tests/lang/test_sort_nan.flow`](../../tests/lang/test_sort_nan.flow).

## 8.3 Composite type forms

The current spellings are `array<T>` for dynamic arrays, `array<T, N>` for fixed arrays, `ptr<T>` for pointers, `span<T>` / `span<mut T>` / `span<T, N>` for borrowed views, `vec<T, N>` for the partially supported SIMD vector surface, and `(A, B) -> R` for function/closure types. `&[T]`, `&mut [T]`, and `&[T; N]` are span sugar.

## 8.4 Aliases and distinct types

```flow
type Bytes = array<u8>
distinct type UserId = i64

function stored_id(raw: i64) -> i64 {
    let user: UserId = raw as UserId
    return user as i64
}
```

Aliases are transparent. Distinct types form a nominal boundary crossed explicitly with `as`.

### Refinement types

A refinement type is a base type and a predicate on `self`. A value of the
type satisfies the predicate.

```flow
type Month = u8 where self >= 1 and self <= 12

function quarter(m: Month) -> i32 {
    match m {
        1 | 2 | 3 => { return 1 }
        4 | 5 | 6 => { return 2 }
        7 | 8 | 9 => { return 3 }
        10 | 11 | 12 => { return 4 }
    }
}

function quarter_of(n: u8) -> i32 {
    let m: Month = n else { return 0 }
    return quarter(m)
}

function main() -> i32 {
    let june: Month = 6
    return quarter(june) + quarter(12) + quarter_of(13)
}
```

The compiler checks an integer literal against the predicate wherever a
`Month` is expected: the value of a `let`, an argument for a `Month`
parameter of a function in the same file, and a returned literal.
`quarter(13)` does not compile.

A plain value becomes a `Month` through `let m: Month = n else { ... }`. The
else block runs when `n` fails the predicate and has to leave with `return`,
`break` or `continue`. `Month.is(n)` is the predicate as a function.
`Month.of(n)` converts without a way out, and stops the program when `n`
fails.

A `match` over a `Month` with integer arms needs no fallback arm once the
arms cover every value of the type. An arm that is missing is a compile
error that names the value. This check needs a base type of 8 or 16 bits. A
match with a `default` arm stays as written.

The compile-time checks apply to a predicate built from `self`, integer
literals, comparisons, `+ - * / %`, `and`, `or`, `not` and parentheses. Any
other predicate is checked when the program runs. A refinement type is a
distinct type, so it converts to another type through its base:
`(m as u8) as i32`. It is known in the file that declares it.

An enum with two variants, one empty and one that holds a refinement type,
takes the room of that type alone. `enum Option<T> { None, Some(T) }` at
`Month` is one byte: `None` is stored as 0, a `u8` value no `Month` has.
The compiler picks the smallest value from 0 up that the predicate refuses.
This needs a base type of 8 or 16 bits and a predicate the compiler can
evaluate. A type with no such value, and any other enum, keeps a tag beside
its value. A cast such as `(0 as u8) as Month` skips the predicate, and an
`Option` of the result reads as `None`.

## 8.5 Units of measure

```flow
unit Meter
unit Second
unit Velocity = Meter / Second
unit Acceleration = Meter / Second^2

function measured_speed() -> Velocity {
    let distance: Meter = 100.0 as Meter
    let duration: Second = 8.0 as Second
    return distance / duration
}
```

Units compose through multiplication/division, require compatible dimensions for addition/comparison, and erase to numeric storage at runtime.

## 8.6 Constants and module statics

```flow
struct Node {
    value: i32
}

const BLOCK_SIZE: i32 = 256
let mut calls: i32 = 0
let mut table: array<i32, 4> = [0, 0, 0, 0]
let mut head: ptr<Node> = null

function bump_calls() -> i32 {
    calls = calls + 1
    return calls
}
```

`const` is compile-time immutable state. Top-level `let mut` is private file-scope mutable state in the C backend and requires an explicit type plus constant initializer.

## 8.7 Enums

```flow
enum Direction {
    North,
    South,
    East,
    West
}

function north_tag() -> i32 {
    return Direction.North as i32
}
```

`Direction.North` is the path to the variant. It works as a value and as a
`match` pattern, where a path is always a variant and never a binding. Write
the path without spaces. The older spelling `Direction_North` is an error.

A variant can carry values. `Enum.Variant(args)` builds one, and a `match`
arm binds the values of its variant by position. `_` skips a value.

```flow
enum Action { Deposit(u8), Withdraw(u8), Lock }

struct Vault { balance: u64, locked: bool }

function apply(v: ptr<Vault>, action: Action) -> void {
    match action {
        Action.Deposit(n) => {
            if !v.locked { v.balance = v.balance + (n as u64) }
        }
        Action.Withdraw(n) => {
            let m: u64 = n as u64
            if v.balance >= m { v.balance = v.balance - m }
        }
        Action.Lock => { v.locked = true }
    }
}

function vault_after_three() -> u64 {
    let mut v: Vault = Vault { balance: 0, locked: false }
    apply(&v, Action.Deposit(5))
    apply(&v, Action.Lock)
    apply(&v, Action.Withdraw(3))
    return v.balance
}
```

The compiler warns when a `match` leaves a variant without an arm, as it does
for a plain enum.

Before parsing, flowc rewrites the declaration into a tag enum
(`Action__Tag`), a struct with one field for each value (`Deposit_0`,
`Withdraw_0`) and one constructor function for each variant
(`Action_Deposit`). The bytes of the fields a variant leaves unused are zero.

An enum is lowered this way once its file writes `Enum.Variant` somewhere or
exports the enum.
A file that declares payloads and only ever uses the tags (`Option_i32 { tag:
Option_i32_Some }`) keeps a plain enum, as before.

An enum can take type parameters. `Option.Some(x)` takes its type from `x`.
`Option.None` has no value to read a type from. It takes one from a
`: Option<T> =` annotation on the same line or, after `return`, from the
function's return type. Anywhere else, write the type out: `Option<Door>.None`.

```flow
enum Door { Shut, Cleared, Open }

enum Option<T> { None, Some(T) }

function advance(door: Door, other: Door) -> Option<Door> {
    match door {
        Door.Shut => {
            if other == Door.Open { return Option.None }
            return Option.Some(Door.Cleared)
        }
        Door.Cleared => { return Option.Some(Door.Open) }
        Door.Open => { return Option.Some(Door.Shut) }
    }
}

function door_after_one_step() -> i32 {
    match advance(Door.Shut, Door.Shut) {
        Option.Some(d) => {
            if d == Door.Cleared { return 0 }
            return 1
        }
        Option.None => { return 2 }
    }
}
```

The same spelling works for an enum with no payloads, as `Door` shows:
`Door.Open` passed where a `Door` is expected is the value
`Door { tag: Door_Open }`, a `match` arm is `Door.Open => { ... }`, and
`x == Door.Open` and `x != Door.Open` compare tags. Comparing with a variant that carries no value works for an enum with
payloads too: `result == Option.None`.

A plain enum is also a set of integer constants, and `Door.Open` is the
constant `Door_Open`. Where the program asks for a `Door`, the compiler
writes the value for you: in a `let`, an assignment, a struct field, a
`return` or an argument whose type is `Door`, and in an argument typed by a
type parameter that stands for `Door`, as in `Option.Some(Door.Open)` where
an `Option<Door>` is expected. Everywhere else it stays the integer, so
`Door { tag: Door.Open }`, `d.tag == Door.Open` and `let n: i32 = Door.Open`
mean what they did. `d == Door.Open` with `d` of type `Door` compares tags.

A `match` whose scrutinee is a call, as in `door_after_one_step`, runs the
call once.

`let` with an `else` block reads one variant and leaves on any other. The
names are bound for the rest of the scope. The else block has to leave with
`return`, `break` or `continue`, and it sits on the same line as the `let`.

```flow
enum Result<T, E> { Ok(T), Err(E) }

function half(n: i32) -> Result<i32, string> {
    if n % 2 != 0 { return Result.Err("odd") }
    return Result.Ok(n / 2)
}

function quarter(n: i32) -> Result<i32, string> {
    let h: i32 = half(n)?
    return half(h)
}

function quarter_or_zero(n: i32) -> i32 {
    let Result.Ok(q) = quarter(n) else { return 0 }
    return q
}
```

`half(n)?` is the value of an `Ok`, or returns the `Err` from `quarter`. The
`?` operator reads a variant named `Ok` or `Some` that carries one value, in
a function that returns the same enum type. On an `Option` it returns `None`.

An enum that another module exports is used the same way. A module that
imports the file builds a variant with `Shape.Rect(2.0, 3.0)`, matches on it,
and reads it with `?` or `let ... else`. The import takes the whole module or
lists the enum by name.

The standard library module `std.sum` declares `Option<T>` and
`Result<T, E>`, with the functions `is_some`, `is_none`, `unwrap_or`,
`is_ok`, `is_err`, `ok_or`, `to_option` and `to_result`:

```flow
import std.sum

function half(n: i32) -> Option<i32> {
    if n % 2 != 0 { return Option.None }
    return Option.Some(n / 2)
}

function quarter(n: i32) -> Option<i32> {
    let h: i32 = half(n)?
    return half(h)
}

function main() -> i32 {
    return unwrap_or(quarter(12), 0) - 3
}
```

The older `stdlib/option.flow` and `stdlib/result.flow` declare one struct
for each element type, such as `Option_i32`. A program uses those or
`std.sum`.

Limits today. An arm needs a block. The compared variant goes on the right of
`==`. The value of a `let ... else` is a name, a field or a call.

### Derive

`@derive(...)` on the line before a struct makes the compiler write functions
for it. Six derives exist: `Json`, `SoA`, `Cli`, `Url`, `Draw` and `Show`.

```flow
@derive(Json, SoA)
struct Reading {
    @json(rename: "sensor")
    name: string,
    @json(omit_empty)
    note: string,
    value: f64
}

function derive_round_trip() -> i32 {
    let r: Reading = Reading { name: "t1", note: "", value: 21.5 }
    let text: string = Reading_json_encode(r)
    # text is {"sensor":"t1","value":21.5}

    let mut back: Reading = Reading { name: "", note: "", value: 0.0 }
    if !Reading_json_decode(text, &back) {
        return 1
    }

    let mut column: Reading_SoA = Reading_SoA_new()
    Reading_SoA_push(&column, back)
    if column.len != 1 or column.value[0] != 21.5 {
        return 2
    }
    return 0
}
```

`Json` writes `Reading_json_encode(v) -> string` and
`Reading_json_decode(text, out) -> bool`. A field is a string, a bool, an
integer, a float, an `Option` of one of those, or another struct that
derives `Json`. `@json(rename: "key")` sets the key. `@json(omit_empty)`
leaves an empty string, a zero or a false out of the text, and makes the key
optional when reading. An `Option` field needs no attribute: `None` is left
out of the text, and an absent key or a `null` reads as `None`. Decoding returns false on a key the struct has no field for, on a
missing key and on malformed text.

`SoA` writes `struct Reading_SoA` with one growable column for each field, and
`Reading_SoA_new()`, `Reading_SoA_push(s, row)` and `Reading_SoA_get(s, i)`.

`Cli` reads a command line into the struct, and `Url` writes a path from it.

```flow
@derive(Cli)
struct Orbit {
    @cli(short: "n", default: 1)
    moons: u64,
    @cli(short: "r")
    rings: bool
}

@derive(Url)
@url(path: "/charts/{name}")
struct Chart { name: string }

function derive_cli_url() -> i32 {
    let args: [string; 3] = ["-n", "3", "--rings"]
    let parsed: Orbit_Cli = Orbit_cli_parse(&args[0], 3)
    if parsed.status != CLI_OK or parsed.value.moons != 3 or !parsed.value.rings {
        return 1
    }
    # "/charts/Ursa%20Major"
    let link: string = Chart_url(Chart { name: "Ursa Major" })
    if strlen(link) != 20 {
        return 2
    }
    return 0
}
```

With `Cli`, a bool field is a flag and any other field takes a value: an
integer, a float or a string. Each field is `--name`, and
`@cli(short: "n", default: 1)` adds `-n` and a starting value.
`Orbit_cli_parse` returns the struct with a status: `CLI_OK`, `CLI_HELP` for
`--help`, `CLI_VERSION` for `--version`, or `CLI_USAGE` with a message.
`Orbit_cli_help(program)` returns the usage line.
`Orbit_cli_env(program, version, args, count, &orbit)` is the front of a
program: it prints the answer to `--help` and `--version` and returns 0,
prints a usage error and returns 2, or fills the struct and returns -1.

With `Url`, `@url(path: ...)` on the line after the derive gives the path.
Each `{field}` is replaced by that field as one percent-encoded segment, so a
slash in a name cannot leave its segment.

`Draw` and `Show` go on a struct or an enum. `Draw` writes a random value
for a property test, and `Show` writes the value as text.

```flow
@derive(Draw, Show)
enum Action { Deposit(u8), Withdraw(u8), Lock }

function no_withdrawal(random: ptr<Tape>) -> bool {
    match Action_draw(random) {
        Action.Withdraw(n) => { return false }
        Action.Deposit(n) => { return true }
        Action.Lock => { return true }
    }
}

function derive_draw_show() -> i32 {
    let mut report: PropReport = prop_check(42, 100, no_withdrawal)
    if !report.failed {
        return 1
    }
    # The shrunk input is the smallest withdrawal: "Withdraw(0)".
    report.tape.pos = 0
    if strlen(Action_show(Action_draw(&report.tape))) != 11 {
        return 2
    }
    return 0
}
```

`Action_draw` reads a `Tape` from `lib/stdlib/proptest.flow`, which the
compiler imports for a file that derives `Draw`. A field or a payload is a
bool, an integer or a type that derives `Draw`. `prop_check` runs a property
on random tapes and shrinks a failing one, so the drawn values come back as
small as they can be. `Action_show` returns `Deposit(1)` or `Lock`, and
`Show` on a struct returns `Vault { balance: 0, locked: false }`.

The generated functions call `lib/stdlib/derive.flow`, which the compiler
imports for a file that derives. Arrays and generic structs are not
supported.

#### A derive of your own

`derive Name { }` declares a derive as a template. `@derive(Name)` on a
struct writes the template's text after the struct, with its placeholders
filled in.

```flow
extern {
    function strcmp(a: string, b: string) -> i32
}

derive Equal {
    function $Name_equal(a: $Name, b: $Name) -> bool {
        return $each { same(a.$field, b.$field) $sep(and) }
    }
}

function same(a: string, b: string) -> bool { return strcmp(a, b) == 0 }
function same(a: i32, b: i32) -> bool { return a == b }

@derive(Equal)
struct Moon {
    name: string,
    radius_km: i32
}

function derive_your_own() -> i32 {
    let a: Moon = Moon { name: "Io", radius_km: 1822 }
    let b: Moon = Moon { name: "Europa", radius_km: 1561 }
    if !Moon_equal(a, a) or Moon_equal(a, b) {
        return 1
    }
    return 0
}
```

| Placeholder | Stands for |
| --- | --- |
| `$Name` | The struct's name |
| `$count` | How many fields it has |
| `$each { ... }` | The text between the braces, once for each field |
| `$field`, `$type`, `$index` | Inside `$each`: the field's name, its type and its number from 0 |
| `$sep(text)` | Inside `$each`: `text`, left out for the last field |
| `$attr(name)` | Inside `$each`: the value the field gives `name` in its `@attr`, or nothing |
| `$if(test) { ... }` | Inside `$each`: the text, when the test holds for the field. `$else $if(test) { ... }` and `$else { ... }` may follow |
| `$$` | A dollar sign |

A placeholder ends where its word ends, so `$Name_equal` is `Moon_equal`.
Placeholders are filled in inside string literals too.

A template picks by field type in two ways. It calls a function that has one
definition for each type, `same` above, and the call picks the definition.
Or it tests the type with `$if`:

```flow
derive Sum {
    function $Name_sum(v: $Name) -> i64 {
        return 0 $each { $if(integer) { + (v.$field as i64) } }
    }
}

@derive(Sum)
struct Mission {
    name: string,
    year: i32,
    crew: i32
}

function main() -> i32 {
    let m: Mission = Mission { name: "Apollo 11", year: 1969, crew: 3 }
    if Mission_sum(m) != 1972 { return 1 }
    return 0
}
```

| Test | Holds when |
| --- | --- |
| `string`, `bool`, `integer`, `float` | The field's type is of that class |
| `number` | It is an integer or a float |
| `struct` | It is a named type |
| `type == T` | It is exactly `T` |
| `field == name` | The field has that name |
| `first`, `last` | The field is the first or the last |
| `attr name` | The field has `name` in its `@attr` |
| `payload`, `unit` | On an enum: the variant has a payload, or has none |
| `!test` | The test does not hold |

`export derive` makes the template usable in a module that imports the file.
A template can sit beside built-in derives: `@derive(Json, Equal)`. The text
is written on the declaration's last line, so a type error inside it is
reported there.

A template goes on an enum too. Each variant is a field: `$field` is its
name, `$index` its position and `$type` its payload. `$args` writes the
binders of its pattern, `(a0, a1)` for two payload values and nothing for a
variant without a payload, so one line matches every variant:

```flow
derive Named {
    function $Name_name(v: $Name) -> string {
        match v {
            $each { $Name.$field$args => { return "$field" } }
        }
    }
}

@derive(Named)
enum Action { Deposit(u8), Withdraw(u8), Lock }

function main() -> i32 {
    if strcmp(Action_name(Action.Withdraw(4)), "Withdraw") != 0 { return 1 }
    if strcmp(Action_name(Action.Lock), "Lock") != 0 { return 2 }
    return 0
}
```

A field says more to a template with `@attr(name)` or `@attr(name: value)`.
A value is a string, a number or a word, and a field takes up to four names.
The template tests for a name with `$if(attr name)` and writes its value
with `$attr(name)`. The attribute is removed before the struct is compiled.

```flow
extern {
    function strcmp(a: string, b: string) -> i32
}

derive Header {
    function $Name_header() -> string {
        let mut out: string = ""
        $each {
            $if(!attr skip) {
                if strlen(out) > 0 { out = out + "," }
                $if(attr label) { out = out + "$attr(label)" }
                $else { out = out + "$field" }
            }
        }
        return out
    }
}

derive Limits {
    function $Name_in_range(v: $Name) -> bool {
        $each { $if(attr max) { if v.$field > $attr(max) { return false } } }
        return true
    }
}

@derive(Header, Limits)
struct Moon {
    @attr(skip) id: i32,
    @attr(label: "Body") name: string,
    @attr(max: 360) phase: i32
}

function main() -> i32 {
    if strcmp(Moon_header(), "Body,phase") != 0 { return 1 }
    if Moon_in_range(Moon { id: 1, name: "Rhea", phase: 400 }) { return 2 }
    return 0
}
```

#### A derive function

A template repeats text. When the text has to be worked out, write the
derive as a function. `derive function Name(t: Type) -> string { }` is
ordinary Flow that takes the type and returns the text to write after it.
The compiler runs it while it reads the file.

```flow
derive function Wire(t: Type) -> string {
    let mut consts: string = ""
    let mut at: i32 = 0
    for i in 0 to t.count {
        let f: Field = t.fields[i]
        let mut size: i32 = 4
        if f.type_name == "u8" or f.type_name == "bool" {
            size = 1
        } elif f.type_name == "f64" or f.type_name == "i64" {
            size = 8
        } elif f.kind != "integer" and f.kind != "float" {
            fail("Wire: field '" + f.name + "' has no fixed size")
        }
        consts = consts + "const " + upper(t.name) + "_" + upper(f.name) + "_AT: i32 = " + str(at) + "\n"
        at = at + size
    }
    return consts + "const " + upper(t.name) + "_WIRE_BYTES: i32 = " + str(at) + "\n"
}

@derive(Wire)
struct Ack {
    sequence: u32,
    ok: bool
}

function main() -> i32 {
    if ACK_OK_AT != 4 or ACK_WIRE_BYTES != 5 { return 1 }
    return 0
}
```

What a derive function reads:

| Value | Members |
|---|---|
| The type `t` | `t.name`, `t.count`, `t.fields[i]`, `t.is_enum`, and `t.vis`, which is `"export "` for an exported type and `""` otherwise |
| A field `f` | `f.name`, `f.type_name`, `f.index`, and `f.kind`: `string`, `bool`, `integer`, `float`, `pointer`, `array` or `struct` |
| A variant of an enum | The same, with `f.type_name` the text between its parentheses and `f.kind` either `payload` or `unit` |

What it may use: `let`, assignment to a variable, `if`, `while`, `for i in a
to b`, `return`, `break` and `continue`; integers, booleans and strings with
their operators; and these functions.

| Function | Result |
|---|---|
| `str(n)` | The number as text. `+` joins two strings, so a number goes through `str` |
| `len(s)`, `upper(s)`, `lower(s)`, `substr(s, a, b)` | Length, case and a part of a string |
| `starts_with(s, p)`, `ends_with(s, p)`, `contains(s, p)` | Tests on a string |
| `quote(s)` | `s` as a Flow string literal, with its quotes and escapes |
| `has_attr(f, "name")`, `attr(f, "name")` | Whether the field carries `@attr(name)`, and the value of `@attr(name: value)` |
| `fail("message")` | Stops the build with the message and the line of the call |
| another derive function | Any `derive function` in the file, or exported by a file it imports |

A derive function computes text from the type it was given and nothing
else. The compiler walks the function's tree itself: no machine code is
built or run, and no other function can be called, so a derive function
cannot open a file, start a process or reach the network. A run is cut off
after 5,000,000 steps, so a loop that never ends is an error and the build
still finishes.

The text is joined onto the line of the type's closing brace, like a
template's, so the lines below keep their numbers. It cannot hold a `#`
comment. `export derive function` lets a file that imports the module use
it. Export the derive functions it calls as well.

A function named `Type_fn` is reached through the same path, for a struct or
an enum:

```flow
struct Vec2 {
    x: i32,
    y: i32
}

function Vec2_new(x: i32, y: i32) -> Vec2 {
    return Vec2 { x: x, y: y }
}

function main() -> i32 {
    let v: Vec2 = Vec2.new(3, 4)
    return v.x + v.y - 7
}
```

`Vec2.new(3, 4)` is the call `Vec2_new(3, 4)`. A method call on a value keeps
its meaning: `v.len()` is `len(v)`. A file that binds a variable named `Vec2`
cannot use the path.

An `impl` block declares the functions of a type in one place:

```flow
struct Rect {
    w: i32,
    h: i32
}

impl Rect {
    function new(w: i32, h: i32) -> Rect {
        return Rect { w: w, h: h }
    }

    function area(self) -> i32 {
        return self.w * self.h
    }
}

function main() -> i32 {
    let r: Rect = Rect.new(3, 4)
    return Rect.area(r) - 12
}
```

`function new` inside `impl Rect` declares `Rect_new`, and a bare `self` has
the type `Rect`. The block works for a struct or an enum without type
parameters.

## 8.8 Generics

```flow
struct Box<T> {
    value: T
}

function identity<T>(x: T) -> T {
    return x
}

function generic_answer() -> i32 {
    let box: Box<i32> = Box<i32> { value: 42 }
    return identity<i32>(box.value)
}
```

The compiler monomorphises used concrete type combinations.

The type arguments can be left out where the values fix them. A literal takes them from its fields and a call takes them from its arguments:

```flow
struct Crate<T> {
    value: T
}

function open_crate<T>(c: Crate<T>) -> T {
    return c.value
}

function inferred_answer() -> i32 {
    let c: Crate<i32> = Crate { value: 42 }
    return open_crate(c)
}
```

This holds for a generic struct or function that another module declares, when the import takes the whole module or lists the name. Write the type arguments when no argument fixes a type parameter.

A function type can be a type argument:

```flow
struct Held<T> {
    value: T
}

function twice(x: i32) -> i32 { return x * 2 }

function main() -> i32 {
    let held: Held<(i32) -> i32> = Held<(i32) -> i32> { value: twice }
    let f: (i32) -> i32 = held.value
    println(f(21))
    return 0
}
```

This prints 42. Read the function out of the field before you call it. The MLIR backend refuses a function type as a type argument.

An argument can be a generic call of its own. With a `pack<T>(x: T) -> Crate<T>`, the call `open_crate(pack(42))` reads the return type of `pack` and takes `T` from the inner call.

## 8.9 Function overloading

```flow
function pick(value: i32) -> i32 { return 1 }
function pick(value: u32) -> i32 { return 2 }
```

Resolution uses argument types and the C backend mangles the chosen signature.

## 8.10 Traits and implementations

```flow
struct ComparablePoint {
    x: i32,
    y: i32
}

trait Comparable {
    function compare(self: ComparablePoint, other: ComparablePoint) -> i32
}

impl Comparable for ComparablePoint {
    function compare(self: ComparablePoint, other: ComparablePoint) -> i32 {
        if self.x < other.x { return -1 }
        if self.x > other.x { return 1 }
        return 0
    }
}
```

The impl declares the function `ComparablePoint_Comparable_compare`. Call it through the trait:
`Comparable.compare(a, b)`. The type of the first argument picks the impl, so the same path
reaches the `compare` of every type that implements `Comparable`. A method needs `self` as its
first parameter to be called this way. A module that imports the type names the function
`Comparable_compare` in its import list.

Trait-driven dispatch remains partial across hosts; ordinary named functions remain the portable baseline.

## 8.11 Function attributes

A function attribute precedes the declaration. Use only implemented attributes; speculative attributes belong in `flow-future` examples.

```flow
@always_inline
function add_fast(a: i32, b: i32) -> i32 {
    return a + b
}
```

Implemented attribute families include build guards (`@only`, `@guard`, `@compile`), inlining (`@inline`, `@always_inline`, `@noinline`), target selection (`@target`), ABI control (`@flow_api`), device code (`@gpu`), RT safety (`@rt_safe`), lifetime domains (`@lifetime`), and safety boundaries (`@safe`, `@unsafe`).

## 8.12 Debug and expectation forms

```flow
function compute() -> i32 {
    return 42
}

function checked_compute() -> i32 {
    let measured: i32 = dbg compute()
    expect measured >= 0
    return measured
}
```

On the C backend `dbg` writes a diagnostic and yields its operand; `expect` aborts if its Boolean condition is false. Backend diagnostic behavior differs, so executable repository tests still use explicit `main` return codes for portable pass/fail behavior.

## Exercises

Define distinct input/output index types; derive dimensions for mass and force; instantiate generic containers with several types; and compare generic/enum behavior across compiler hosts.

Next: [Expressions, matching, and declarative operations](09-expressions-and-matching.md).

## Practice

Exercises: [intermediate](../tutorials/intermediate.md). See the [exercise map](../tutorials/README.md) for the full sequence.
