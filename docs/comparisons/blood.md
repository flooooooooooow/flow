# Flow vs Blood

[Open the interactive comparison](https://flow.quilio.dev/docs/vs-blood/). Use the Blood tab to switch between implementations.

We ported Blood's published examples to Flow. The work exposed gaps in
Flow's compiler and libraries. The examples below show which tests pass
and where the languages offer different guarantees.

[Blood](https://blood-lang.org/) publishes eleven checked examples on a
page laid out much like this one. The sections below follow the order of
Blood's page.

The Flow column is cut from the files in
[`examples/blood/`](../../examples/blood/README.md). Those files are tests:
each asserts the values the Blood test asserts, and CI runs them. The Blood
column is quoted from blood-lang.org. Blood is MIT licensed, copyright 2026
Anomaly.

[← All language comparisons](../comparison.md)

## How to read the examples

Open "Inspect Flow controls" below a demo on the interactive page. Use
a control to see its WebAssembly call and read the Flow entry point.
The browser adapter also handles DOM updates, audio and input. The graph
illustrates compiler invalidation rules. Editing it does not invoke a compiler.

Run `flow tool blood_compare` from the repository root to list file lengths
including tests and comments, check the generated page and run the Flow tests.
Blood's combined examples file maps to three Flow files. The excerpts omit
setup code. Matching the examples establishes behaviour on those inputs.
It leaves questions such as lifetime guarantees and bounds checking open.

The Flow tests also try truncated JSON, a null field and a URL containing
an already escaped slash. The SIMD test moves a matching byte from just
outside the search range to just inside it at different alignments.
These additional cases only exercise Flow.

## how blood works

Blood is a compiled language from Anomaly, MIT licensed. Its compiler is
written in Blood and uses LLVM to produce native code and WebAssembly. A
release is a prebuilt download: version 0.0.28 for macOS arm64 is 144 MB,
with the standard library stored beside the compiler. It runs on macOS on
Apple Silicon and on Linux. Windows is marked experimental.

**Memory.** There is no garbage collector. The compiler checks ownership,
and a function that returns a view into a value is checked so the view
cannot outlive it. Nobody writes lifetime parameters. Blood's README says
the ownership checker has known gaps.

**Effects.** A function lists the services it uses after `needs` and the
errors it can raise after `fails`. A caller picks the implementation of
each service with `provide`, for one call or one test. A `layer` is a named
implementation with its own fields.

**Code at compile time.** `@derive(...)` calls a Blood function while the
program compiles, and that function writes the code: JSON codecs, column
stores, command lines, HTTP routes.

**Checking by definition.** The compiler stores what it learned about each
definition. After an edit to one function body it checks that body again
and reuses the rest. After an edit to a signature it also checks the
direct callers. `blood test` skips a test whose result cannot have changed.

**Tasks.** `all`, `race`, `race_ok` and `scope` run tasks together and
cancel the ones that lost. A scope waits for cleanup before it returns.

**Testing.** The `verify` library explores every reachable state of a
finite model and reports the shortest path to a failure. A property test
takes generated input, and a failing input is shrunk and can be replayed.

**Speed.** The standard library is written for it: vector types are in the
language (`std.simd`), and the parsers and codecs use them without
`unsafe`. A release build is LLVM `-O3`, with ThinLTO and profile-guided
builds as options. Blood ships its own grep, jq and about a hundred
packages written in the same style.

**Status.** Blood calls itself early pre-alpha, promises no backward
compatibility before 1.0, marks its cryptography as unaudited, and takes no
outside pull requests.

Read from blood-lang.org, the `anomalyco/blood` README and the 0.0.28
release on 30 December 2026.

## metaprogramming

Blood: "`@derive` calls a Blood function to generate code at compile time."
Flow has six derives built into the compiler: `Json`, `SoA`, `Cli`, `Url`,
`Draw` and `Show`. A program adds its own with `derive Name { }`, a template
that is written out once for each struct that names it, or with
`derive function Name(t: Type) -> string { }`, Flow that the compiler runs
on the type.

### json

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/derive-json.blood.txt">derive-json.blood.txt</a></p>

```blood
@derive(std.Json)
struct Observation {
    @std.Json(rename: "target")
    name: str,
    @std.Json(omit_empty: true)
    crater: Option<str>,
}

fn record(o: Observation) -> str {
    std.json.encode(o)
}

test "a missing crater is absent from the encoded observation" {
    let o = Observation { name: "Mimas", crater: .None }
    assert record(o) == r#"{"target":"Mimas"}"#
    let tagged = Observation { name: "Mimas", crater: .Some("Herschel") }
    assert record(tagged) == r#"{"target":"Mimas","crater":"Herschel"}"#
    let again = std.json.decode<Observation>(record(tagged))?
    assert again.crater == .Some("Herschel")
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/derive_json.flow">examples/blood/derive_json.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/derive_json.flow"
# `@derive(Json)` writes `Observation_json_encode` and
# `Observation_json_decode`. `rename` sets the key. An `Option` field is left
# out of the text when it is `None`, and its key may be absent when reading.

import std.sum

@derive(Json)
struct Observation {
    @json(rename: "target")
    name: string,
    crater: Option<string>
}

function record(o: Observation) -> string {
    return Observation_json_encode(o)
}

function main() -> i32 {
    # "a missing crater is absent from the encoded observation"
    let o: Observation = Observation { name: "Mimas", crater: Option.None }
    if strcmp(record(o), "{\"target\":\"Mimas\"}") != 0 { return 1 }
    let tagged: Observation = Observation { name: "Mimas", crater: Option.Some("Herschel") }
    if strcmp(record(tagged), "{\"target\":\"Mimas\",\"crater\":\"Herschel\"}") != 0 { return 2 }
    let mut again: Observation = o
    if !Observation_json_decode(record(tagged), &again) { return 3 }
    let Option.Some(crater) = again.crater else { return 4 }
    if strcmp(crater, "Herschel") != 0 { return 5 }
```

</div>
</div>

`@derive(Json)` writes `Observation_json_encode` and `Observation_json_decode`. Both hold the optional crater in an `Option`. Flow needs no `omit_empty` on it: a `None` is left out of the text, and an absent key or a `null` reads back as `None`. `Option.None` in the struct literal takes its type from the field.

### a command line

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/orbit.blood.txt">orbit.blood.txt</a></p>

```blood
@derive(Copy, cli.Command)
struct Orbit {
    @cli.Command(short: "n")
    moons: u64 = 1,
    @cli.Command(short: "r")
    rings: bool = false,
}

fn describe(o: Orbit) -> str {
    let noun = if o.moons == 1 { "moon" } else { "moons" }
    let state = if o.rings { "on" } else { "off" }
    "${o.moons} $noun, rings $state"
}

fn run() needs { std.sys.Stdio, std.sys.Env } fails { std.sys.IoError, cli.Usage } {
    let o = cli.try_parse_env_as<Orbit>("orbit", "0.1.0")?
    std.sys.Stdio.write_out("${describe(o)}\n")?
}

pub fn main() -> u8 {
    provide { std.sys.SystemStdio, std.sys.SystemEnv } {
        try {
            run()?
            0
        } catch {
            std.sys.IoError { .. } => 1,
            usage => cli.report(usage),
        }
    }
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/orbit.flow">examples/blood/orbit.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/orbit.flow"
@derive(Cli)
struct Orbit {
    @cli(short: "n", default: 1)
    moons: u64,
    @cli(short: "r")
    rings: bool
}

function describe(o: Orbit) -> string {
    let noun: string = if o.moons == 1 { "moon" } else { "moons" }
    let state: string = if o.rings { "on" } else { "off" }
    return "${o.moons} ${noun}, rings ${state}"
}

# Exit status: 0 on success, 2 for a usage error.
function run(args: ptr<string>, count: i32) -> i32 with Stdio {
    let mut o: Orbit = Orbit { moons: 1, rings: false }
    let done: i32 = Orbit_cli_env("orbit", "0.1.0", args, count, &o)
    if done >= 0 { return done }
    return Stdio.write_out(describe(o) + "\n")
}

function main(argc: i32, argv: ptr<string>) -> i32 {
    # "one moon by default"
    let none: array<string, 1> = [""]
    if strcmp(describe(Orbit_cli_parse(&none[0], 0).value), "1 moon, rings off") != 0 { return 101 }
    # "moons and rings"
    let args: array<string, 3> = ["-n", "3", "--rings"]
    if strcmp(describe(Orbit_cli_parse(&args[0], 3).value), "3 moons, rings on") != 0 { return 102 }
    let mut status: i32 = 0
    handle Stdio with SystemStdio {
        status = run(&argv[1], argc - 1)
    }
    return status
}
```

</div>
</div>

`@derive(Cli)` writes the parser, the usage line and `Orbit_cli_env`, which answers `--help`, `--version` and a bad option. Stdio is an effect in both, and `main` installs the system handler.

### columns

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/derive-soa.blood.txt">derive-soa.blood.txt</a></p>

```blood
@derive(Copy, std.SoA)
struct Star { x: u8, y: u8 }

fn pack(rows: [Star]) -> Star.SoA {
    let stars = Star.SoA.new()
    for row in rows {
        stars.push(row)
    }
    stars
}

test "generated star columns keep row order" {
    let rows = [Star { x: 3, y: 8 }, Star { x: 6, y: 1 }]
    let stars = pack(rows)
    assert stars.x[0] == 3 && stars.x[1] == 6
    assert stars.y[0] == 8 && stars.y[1] == 1
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/derive_soa.flow">examples/blood/derive_soa.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/derive_soa.flow"
# `@derive(SoA)` on `Star` writes `Star_SoA`, with one column for each field,
# and `Star_SoA_new`, `Star_SoA_push` and `Star_SoA_get`.

@derive(SoA)
struct Star { x: u8, y: u8 }

function pack(rows: span<Star>) -> Star_SoA {
    let mut stars: Star_SoA = Star_SoA_new()
    for i in 0 to rows.len {
        Star_SoA_push(&stars, rows[i])
    }
    return stars
}

function main() -> i32 {
    # "generated star columns keep row order"
    let rows: array<Star, 2> = [Star { x: 3, y: 8 }, Star { x: 6, y: 1 }]
    let stars: Star_SoA = pack(rows[0..2])
    if stars.x[0] != 3 or stars.x[1] != 6 { return 1 }
    if stars.y[0] != 8 or stars.y[1] != 1 { return 2 }
```

</div>
</div>

`@derive(SoA)` writes `Star_SoA` with a column for each field, and `new`, `push` and `get`.

### an http route

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/derive-http.blood.txt">derive-http.blood.txt</a></p>

```blood
@derive(http.Api)
pub service Sky {
    @http.get(path: "/charts/{name}")
    fn chart(name: str) -> str
}

fn link(name: str) -> str {
    let url = Sky.Http.Url {}
    url.chart(name)
}

test "a chart name stays in one path segment" {
    assert link("Lyra") == "/charts/Lyra"
    assert link("Ursa Major") == "/charts/Ursa%20Major"
    assert link("Orion") == "/charts/Orion"
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/derive_http.flow">examples/blood/derive_http.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/derive_http.flow"
# `@derive(Url)` writes `Chart_url` from the path on the struct. A name
# becomes one percent-encoded path segment.

@derive(Url)
@url(path: "/charts/{name}")
struct Chart { name: string }

function link(name: string) -> string {
    return Chart_url(Chart { name: name })
}

function main() -> i32 {
    # "a chart name stays in one path segment"
    if strcmp(link("Lyra"), "/charts/Lyra") != 0 { return 1 }
    if strcmp(link("Ursa Major"), "/charts/Ursa%20Major") != 0 { return 2 }
    if strcmp(link("Orion"), "/charts/Orion") != 0 { return 3 }
    # Past Blood's test: a name cannot climb out of its segment.
    if strcmp(link("../admin?x=1#top"), "/charts/..%2Fadmin%3Fx%3D1%23top") != 0 { return 4 }
```

</div>
</div>

Blood derives the builder from a `service` method. Flow derives it from a struct that holds the path fields. The Flow test adds one case: a name that tries to leave its segment is encoded and stays inside it.

## model checking

Blood: "an airlock. its doors must never both be open."

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/airlock.blood.txt">airlock.blood.txt</a></p>

```blood
fn advance(door: Door, other: Door, interlock: bool) -> Option<Door> {
    match door {
        Door.Shut => if other == Door.Open { .None } else { .Some(Door.Cleared) },
        Door.Cleared => {
            if interlock && other == Door.Open { return .None }
            .Some(Door.Open)
        },
        Door.Open => .Some(Door.Shut),
    }
}

fn next(m: Airlock, s: State, a: Action) -> Option<State> {
    if a == Action.Inner {
        let .Some(d) = advance(s.inner, s.outer, m.interlock) else { return .None }
        return .Some(State { inner: d, outer: s.outer })
    }
    let .Some(d) = advance(s.outer, s.inner, m.interlock) else { return .None }
    .Some(State { inner: s.inner, outer: d })
}

test "both doors must never be open together" {
    let lock = Airlock { interlock: true }
    let model = verify.spec<Airlock, State, Action>(lock)
    let report = model.try_explore(.{ name: "airlock" })
    assert report.verdict is verify.Proof.Proved { .. }
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/airlock.flow">examples/blood/airlock.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/airlock.flow"
enum Door { Shut, Cleared, Open }

import std.sum

struct State { inner: Door, outer: Door }

enum Action { Inner, Outer }

struct Airlock { interlock: bool }

function advance(door: Door, other: Door, interlock: bool) -> Option<Door> {
    match door {
        Door.Shut => {
            if other == Door.Open { return Option.None }
            return Option.Some(Door.Cleared)
        }
        Door.Cleared => {
            if interlock and other == Door.Open { return Option.None }
            return Option.Some(Door.Open)
        }
        Door.Open => { return Option.Some(Door.Shut) }
    }
}

function next(m: Airlock, s: State, a: Action) -> Option<State> {
    if a == Action.Inner {
        let Option.Some(d) = advance(s.inner, s.outer, m.interlock) else { return Option.None }
        return Option.Some(State { inner: d, outer: s.outer })
    }
    let Option.Some(d) = advance(s.outer, s.inner, m.interlock) else { return Option.None }
    return Option.Some(State { inner: s.inner, outer: d })
}
```

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/airlock.flow"
test "both doors must never be open together"
    (reach s: State from shut(), by a: Action -> next(Airlock { interlock: true }, s, a)) {
    expect !(s.inner == Door.Open and s.outer == Door.Open)
}
```

</div>
</div>

Both declare `Door` and match on it, both return an `Option`, and both read it with a `let ... else`. Flow takes `Option<T>` from `std.sum`. Blood implements a `verify.Model` trait. Flow writes the model in the test: `reach` starts from `shut()`, applies `next` for every `Action`, and runs the body on every state it gets to. The compiler numbers the states. A second test removes the interlock and prints the four actions that open both doors.

`reach` is one of four kinds of `test`. With no parameters a test runs once. `some m: Month` draws values at random and shrinks a failure. `every m: Month` runs each value of a finite type.

## native UI

Blood shows a drum machine built on its UI library. Flow has no native UI
library to set beside it. The drum's state and its update are
[17 lines of Flow](https://github.com/flooooooooooow/flow/blob/main/examples/blood/page/src/drum.flow),
and its drawing is ported in the page above.

## property tests

Blood: "a bank vault." Once locked, its balance must never go down.

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/shrinking.blood.txt">shrinking.blood.txt</a></p>

```blood
@derive(Copy, std.Draw)
enum Action { Deposit(u8), Withdraw(u8), Lock }

@derive(Copy)
struct Vault { balance: u64, locked: bool }

fn apply(mut v: Vault, action: Action) {
    match action {
        .Deposit(n) => { if !v.locked { v.balance += n.to_u64() } }
        .Withdraw(n) => {
            let n = n.to_u64()
            if v.balance >= n { v.balance -= n }
        }
        .Lock => { v.locked = true }
    }
}

test "a locked balance never decreases" (seed: u64, mut random: std.Tape) {
    let v = Vault { balance: 0, locked: false }
    for _ in 0..random.pick(10) {
        let before = v
        apply(mut v, random.draw<Action>())
        if !before.locked { continue }
        assert v.balance >= before.balance
    }
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/vault.flow">examples/blood/vault.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/vault.flow"
@derive(Draw, Show)
enum Action { Deposit(u8), Withdraw(u8), Lock }

struct Vault { balance: u64, locked: bool }

# The bug: Withdraw does not look at `locked`.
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

test "a locked balance never decreases" (random: ptr<Tape>) {
    let mut v: Vault = Vault { balance: 0, locked: false }
    let steps: i32 = tape_pick(random, 10) as i32
    for i in 0 to steps {
        let before: Vault = v
        let action: Action = Action_draw(random)
        prop_note(random, Action_show(action))
        apply(&v, action)
        expect !before.locked or v.balance >= before.balance
    }
}
```

</div>
</div>

`@derive(Draw)` writes the random generator in both, and in both the test runner supplies the tape. `flow test` runs the block on 1,000 random tapes from a fixed seed (`--seed`, `--cases`). The test fails on purpose in both. Flow shrinks the failing tape, replays it once with `prop_note` printing, and reports: Deposit(1), Lock, Withdraw(1), then the line of the failed `expect`.

## effects

Blood: "save_note uses a clock and a file system."

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/examples.blood.txt">examples.blood.txt</a></p>

```blood
fn save_note(path: str, body: [u8]) -> u64
    needs { std.sys.Fs, std.sys.Clock } fails { std.sys.IoError } {
    let ts = std.sys.Clock.now()
    std.sys.Fs.write_atomic(path, body)?
    ts
}

test "save a note" {
    provide { std.sys.MemFs, std.sys.Clock.Fixed } {
        assert save_note("/a.txt", b"hi")? == 0
    }
}

test "a failed save keeps the original note" {
    provide {
        std.sim.SimDisk, std.sys.SimFs,
        std.sys.Clock.Fixed
    } {
        std.sys.Fs.write("/note", b"first")?
        std.sim.Disk.faults(.{ eio_at: 2, space: 0 })

        let saved = try save_note("/note", b"second")
        assert saved is .Err
        assert std.sys.Fs.read_text("/note")? == "first"
    }
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/notes.flow">examples/blood/notes.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/notes.flow"
import "stdlib/sys.flow"

import std.sum

struct IoError { code: i32 }

function save_note(path: string, body: string) -> u64 with Fs, Clock fails { IoError } {
    let ts: u64 = Clock.now()
    let err: i32 = Fs.write_atomic(path, body)
    if err != IO_OK { fail IoError { code: err } }
    return ts
}
```

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/notes.flow"
    # "save a note"
    handle Fs, Clock with MemFs(), FixedClock {
        try {
            let ts = save_note("/a.txt", "hi")?
            if ts != 0 { bad = 1 }
        } catch { IoError => { bad = 2 } }
    }
    if bad != 0 { return bad }

    # "a failed save keeps the original note"
    handle Fs, Clock with SimFs(2, 0 - 1), FixedClock {     # write 2 fails
        if Fs.write("/note", "first") != IO_OK { bad = 3 }
        try {
            save_note("/note", "second")?
            bad = 4
        } catch { IoError(e) => { if e.code != IO_ERROR { bad = 5 } } }
        if strcmp(Fs.read_text("/note"), "first") != 0 { bad = 6 }
    }
    if bad != 0 { return bad }
    println("save_note: saved in memory, and a failed save kept the first note")
    return 0
```

</div>
</div>

Blood's `needs { Fs, Clock }` is Flow's `with Fs, Clock`. `provide` is `handle ... with ...`. `fails { IoError }`, `?`, `try` and `catch` are written the same way. Flow lowers them to `Result` from `std.sum`, and `fail` raises one. The effects and their handlers are in `lib/stdlib/sys.flow`, as Blood's are in `std.sys`. `MemFs()` and `SimFs(eio_at, space)` hold state: each install starts with no files, and `SimFs(2, 0 - 1)` fails its second write.

## incremental compilation

Blood: "an online order."

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/incremental.blood.txt">incremental.blood.txt</a></p>

```blood
fn price(qty: u64) -> u64 {
    if qty >= 10 { 20 } else { 25 }
}

fn subtotal(qty: u64) -> u64 {
    price(qty) * qty
}

fn price_tag(qty: u64) -> str {
    "${price(qty)} USD each"
}

fn with_tax(qty: u64) -> u64 {
    subtotal(qty) * 108 / 100
}

fn shipping(qty: u64) -> u64 {
    if subtotal(qty) >= 50 { 0 } else { 8 }
}

fn receipt(qty: u64) -> str {
    "total: ${with_tax(qty) + shipping(qty)} USD"
}

test "test_receipt" {
    assert receipt(1) == "total: 35 USD"
    assert receipt(4) == "total: 108 USD"
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/order.flow">examples/blood/order.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/order.flow"
function price(qty: u64) -> u64 {
    return if qty >= 10 { 20 } else { 25 }
}

function subtotal(qty: u64) -> u64 {
    return price(qty) * qty
}

function price_tag(qty: u64) -> string {
    return concat(fmt_u64(price(qty)), " USD each")
}

function with_tax(qty: u64) -> u64 {
    return subtotal(qty) * 108 / 100
}

function shipping(qty: u64) -> u64 {
    return if subtotal(qty) >= 50 { 0 } else { 8 }
}

function receipt(qty: u64) -> string {
    return concat(concat("total: ", fmt_u64(with_tax(qty) + shipping(qty))), " USD")
}

function main() -> i32 {
    # test_receipt
    if !str_eq(receipt(1), "total: 35 USD") { return 1 }
    if !str_eq(receipt(4), "total: 108 USD") { return 2 }
```

</div>
</div>

The program ports directly. flowc keeps a parse cache for each module, keyed on the file's bytes: a rebuild of this program makes 18 lookups in 4 stored records and parses nothing, and an edit parses the one module that changed. flowc also keeps a record of what each function's check wrote and reuses it on the next build while the body is unchanged ([compile profile](../project/compile-profile.md)). The `flow` command turns that on, for this file as for a program of many modules. With `FLOWC_PROFILE=text` flowc prints the lookups, and reports 8 ms for a rebuild of this file on an arm64 Mac (compiler 0394f1bd7).

## refinement types

Blood: "`where` limits the values a type accepts."

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/refinements.blood.txt">refinements.blood.txt</a></p>

```blood
type Month = u8 where self >= 1 && self <= 12

fn quarter(m: Month) -> str {
    match m {
        1 | 2 | 3 => "Q1"
        4 | 5 | 6 => "Q2"
        7 | 8 | 9 => "Q3"
        10 | 11 | 12 => "Q4"
    }
}

pub fn quarter_of(n: u8) -> Option<str> {
    if n >= 1 && n <= 12 {
        .Some(quarter(n))
    } else {
        .None
    }
}

fn check_month(n: u8) -> Option<Month> {
    Month.check(n)
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/refinements.flow">examples/blood/refinements.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/refinements.flow"
type Month = u8 where self >= 1 and self <= 12

function quarter(m: Month) -> string {
    match m {
        1 | 2 | 3 => { return "Q1" }
        4 | 5 | 6 => { return "Q2" }
        7 | 8 | 9 => { return "Q3" }
        10 | 11 | 12 => { return "Q4" }
    }
}

# An empty string is the `None` of this port.
function quarter_of(n: u8) -> string {
    let m: Month = n else { return "" }
    return quarter(m)
}
```

</div>
</div>

The declaration is the same, and so is the result: `quarter(13)` does not compile in either, and the `match` needs no fallback arm. Remove the `12` from the last arm and Flow reports `match over Month does not cover 12`. Blood narrows a `u8` inside the `if`. Flow writes the checked conversion, `let m: Month = n else { ... }`. `Option<Month>` is one byte in both. Flow stores `None` as 0, a `u8` value no `Month` has.

## WebAssembly

Blood shows a fluid simulation running in the browser. The
[port](https://github.com/flooooooooooow/flow/blob/main/examples/blood/page/art/water.flow)
runs in the page above, from the same WebAssembly module as its other
pictures.

## no lifetime annotations

Blood: "the compiler checks that a borrowed view can't outlive the value it borrows."

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/examples.blood.txt">examples.blood.txt</a></p>

```blood
fn longer(x: str, y: str) -> view str {
    if x.len() >= y.len() { x } else { y }
}

test "the result borrows either input" {
    assert longer("orbit", "sun") == "orbit"
    assert longer("sun", "orbit") == "orbit"
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/views.flow">examples/blood/views.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/views.flow"
function longer(x: string, y: string) -> string {
    return if strlen(x) >= strlen(y) { x } else { y }
}

function main() -> i32 {
    # "the result borrows either input"
    let name: string = "orbit"
    let best: string = longer(name, "sun")
    if strcmp(best, "orbit") != 0 { return 1 }
    if strcmp(longer("sun", name), "orbit") != 0 { return 2 }
    # The result is the argument itself.
    if (best as ptr<u8>) != (name as ptr<u8>) { return 3 }
```

</div>
</div>

Blood proves the view cannot outlive what it borrows, and rejects a move of the borrowed value while the view is alive. Flow checks the first half. In strict mode a span, a pointer or a string into a local cannot leave its function, directly or through a call that returns its argument:

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/views.flow"
# The same function over spans, which the strict checker follows.
function longer_bytes(x: span<u8>, y: span<u8>) -> span<u8> {
    return if x.len >= y.len { x } else { y }
}
```

Returning `longer_bytes(orbit[0..5], sun[0..3])` for two local arrays is refused with "span outlives borrowed storage `orbit`". The check follows calls inside one module. A string built in a local buffer is refused the same way, with "string outlives local `buf`". Flow copies where Blood moves, so a view stays good until its storage goes out of scope, and there is no move to reject. Heap memory can be released early with `free`. A read through a copy or a slice of freed memory further down the same block is an error.

## concurrency

Blood: "run tasks together, or race them and cancel the rest."

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/concurrency.blood.txt">concurrency.blood.txt</a></p>

```blood
fn fetch(m: Mirror) -> Mirror
    needs { std.tasks.Tasks, Network, Trace } fails { FetchError } {
    Trace.started(m)
    defer {
        std.tasks.fiber_sleep(close_ms(m) * 1_000_000u64)
        Trace.closed(m)
    }
    let r = Network.reply(m)
    try { std.tasks.sleep(std.time.millis(r.ms))? }
    catch {
        std.tasks.Cancelled {} => {
            Trace.cancelled(m)
            fail FetchError.Cancelled
        }
    }
    if r.down {
        Trace.failed(m)
        fail FetchError.Down(m)
    }
    m
}

fn sync_all() -> (Mirror, Mirror, Mirror, Mirror)
    needs { std.tasks.Tasks, Network, Trace } fails { FetchError, std.tasks.Cancelled } {
    let (a, b, c, d) = all {
        fetch(.East)?,
        fetch(.Eu)?,
        fetch(.West)?,
        fetch(.Asia)?,
    }
    (a, b, c, d)
}

test "all: eu fails at 16 ms, west and asia cancel, all cleanup finishes before return" {
    provide { std.tasks.Tasks.Deterministic, Network.EuDown } {
        let t0 = std.tasks.fiber_now()
        let (err, dt, log) = provide { Trace.Recorder(t0) } {
            let err = try { let _ = sync_all()?; Mirror.East }
            catch {
                FetchError.Down(mirror) => mirror
                FetchError.Cancelled => Mirror.West
                std.tasks.Cancelled {} => Mirror.Asia
            }
            (err, elapsed_ms(t0), Trace.snapshot())
        }
        assert err == .Eu
        assert dt == 26u64
        assert log == TraceLog {
            starts: pack(at(0), at(0), at(0), at(0)),
            fails: pack(0, at(16), 0, 0),
            cancels: pack(0, 0, at(20), at(20)),
            closes: pack(at(14), at(20), at(24), at(26)),
        }
    }
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/concurrency.flow">examples/blood/concurrency.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/concurrency.flow"
# Blood's `defer` block: cleanup takes time, and then the mirror is closed.
# Cancellation does not cut it short.
function close(m: i32) -> void with Trace {
    task_pause(close_ms(m))
    Trace.closed(m)
}

function fetch(m: i32) -> i32 with Network, Trace {
    Trace.started(m)
    defer close(m)
    let r: Reply = Network.reply(m)
    if !task_sleep(r.ms) {
        Trace.cancelled(m)
        return TASK_CANCELLED
    }
    if r.down {
        Trace.failed(m)
        return TASK_FAILED
    }
    return TASK_OK
}

function sync_all() -> GroupResult with Network, Trace {
    return all { fetch(EAST), fetch(EU), fetch(WEST), fetch(ASIA) }
}
```

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/concurrency.flow"
# "all: eu fails at 16 ms, west and asia cancel, all cleanup finishes before return"
function test_all() -> i32 {
    recorder_reset()
    let mut r: GroupResult = GroupResult { decided_by: 0 - 1, outcome: 0, outcomes: null, values: null, peak: 0 }
    handle Network, Trace with EuDown, Recorder {
        r = sync_all()
    }
    if r.outcome != TASK_FAILED or r.decided_by != EU { return 1 }
    if tasks_now_ms() != 26 { return 2 }
    let want: TraceLog = TraceLog {
        starts: pack(at(0), at(0), at(0), at(0)),
        fails: pack(0, at(16), 0, 0),
        cancels: pack(0, 0, at(20), at(20)),
        closes: pack(at(14), at(20), at(24), at(26))
    }
    if !same_log(snapshot(), want) { return 3 }
    return 0
}
```

</div>
</div>

Flow has the same four blocks: `all { }`, `race { }`, `race_ok { }` and `scope(n) { }`. Each task runs on its own fiber, sleeps with `task_sleep`, and cleans up with `defer` when it is cancelled. The blocks are short for calls of `lib/stdlib/tasks.flow`, which schedules the fibers on a virtual clock. The two services are Flow effects. All four of Blood's timelines are asserted to the millisecond: 26, 20, 34 and 56 ms. A task is a call with any arguments, and `tasks_real_time(true)` swaps the virtual clock for the real one. A block gives its tasks' values to typed names: `let (a: i64, b: Reply) = all { size(EAST), ask(EU) }`.

## Searching 32 bytes at a time

Blood passes a slice and Flow passes a span. Both check that the 32 bytes of a load are inside it.

Blood: "safe code can load 32 bytes at once."

<div class="code-pair">
<div class="code-pair-side">
<p class="code-pair-label">Blood · <a href="https://blood-lang.org/examples.blood.txt">examples.blood.txt</a></p>

```blood
fn has_byte(data: [u8], b: u8) -> bool {
    let needle = std.simd.u8x32.splat(b)
    let pos: u64 = 0
    while pos + 32 <= data.len() {
        let block = std.simd.u8x32.load(data, pos)
        if (block == needle).any() { return true }
        pos += 32
    }
    data[pos..].any { byte => byte == b }
}
```

</div>
<div class="code-pair-side">
<p class="code-pair-label">Flow · <a href="../../examples/blood/simd.flow">examples/blood/simd.flow</a></p>

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/simd.flow"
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
```

</div>
</div>

Both are vector types in the language. In Flow a comparison of two vectors gives a mask, `vec_any` tests it, and `vec_mask` turns it into a bit for each position. Clang compiles the test in `has_byte` to two `cmeq.16b` for each block on arm64. [Vectors](../language/vectors.md) lists the operations.

## Paired runs on 31 December

[Raw pairs, input hashes, revisions and commands](https://github.com/flooooooooooow/flow/tree/main/benchmarks/blood/receipts/2026-12-31)
cover search, queries, decimal parsing and a JSON walk. They ran on an M4 Max from
12:04 UTC, with Flow b5ba57b6d (Stage A bootstrap 1a3891718), pair harness 8bea5fc33,
Blood's apps from c3b7430d1 and its float driver from `blood-benchmarks` 17d6787d6.
The JSON walk followed with Flow 120d10b31 and harness 2fe4f94e7. The Flow
programs read through raw pointers then. Blood had lower median times
for regex and decimal parsing. Flow had lower medians for both queries.
The count interval reached parity. The JSON follow-up used one traversal per process.
Every JSON walk figure on this page predates a change to
the Flow program and needs a new run. The program now uses the same checksum loop as
Blood and the same handling of escapes. The machine was busy, and the NDJSON
file was smaller than in the earlier run. The results are exploratory.

## Paired runs on x86-64

These runs are checked on both sides. The Flow programs read their input through
`span<u8>`, so an access outside the input stops the program
([#2709](https://github.com/flooooooooooow/flow/pull/2709), merged as c111d53ee).

Receipt
[`2027-01-01-x86-checked`](https://github.com/flooooooooooow/flow/tree/main/benchmarks/blood/receipts/2027-01-01-x86-checked):
compiler, programs and harness at Flow
`5c018860099bd6feac6c40d8e5651593961acb10`, a commit of the #2709 branch. Blood
0.0.28 from source c3b7430d1, benchmarks 063b003. 2027-01-01 00:07:07 UTC, AMD
EPYC 9V74, GCC 15.2.0 and LLVM 22.1.8. Each program ran in 20 alternating pairs.
Each cell is the median of Flow's time over Blood's, then the two medians in ms,
Flow first. Under 1, Flow is ahead. Every 95% interval in the receipt leaves out 1.

| Workload | Through C | Through MLIR |
| --- | --- | --- |
| Regex, 50 MB log | 0.963 (12.442, 12.854) | 0.664 (8.476, 12.765) |
| `-c ERROR`, 50 MB log | 1.550 (4.391, 2.833) | 1.184 (3.333, 2.816) |
| `select`, 14 MB of NDJSON | 1.167 (27.514, 23.596) | 0.933 (22.398, 23.980) |
| `select`, 15 MB array | 1.165 (23.946, 20.481) | 0.942 (19.776, 21.005) |
| Walk of the 3.3 MB document | 1.073 (6.249, 5.813) | 1.052 (6.126, 5.810) |
| 2,000,000 decimals | 0.813 (32.791, 40.328) | 0.772 (31.264, 40.529) |
| The decimals, 20 passes | 1.254 (604.370, 482.038) | 1.185 (571.918, 482.871) |

Blood is ahead on counting, on the document walk and on decimals over 20 passes,
through both backends. Through C it is also ahead on both queries. The single
pass includes loading: Flow maps the file and Blood reads it into a buffer. This
is one run.

Earlier runs of Flow 7a71a0d15 read through raw pointers, which nothing checks
([run a](https://github.com/flooooooooooow/flow/tree/main/benchmarks/blood/receipts/2026-12-31-x86-a),
[run b](https://github.com/flooooooooooow/flow/tree/main/benchmarks/blood/receipts/2026-12-31-x86-b)).
On the Mac, [Flow 41243f883](https://github.com/flooooooooooow/flow/tree/main/benchmarks/blood/receipts/2026-12-31-decimals),
also before the spans, parsed the decimals against Blood 0.0.28 at 20:05 UTC on
31 December. One pass gave ratios of 0.936 through C and 0.928 through MLIR. Over
20 passes C was level at 1.002 and Blood was ahead of MLIR at 1.005.

A later run added compression, images and WebAssembly. Flow
`30160ef1c` through C against Blood 0.0.28, Flow's time over Blood's:
deflate at level 6 1.046, inflate 0.965, JPEG 2.230, the document walk 1.089.
In WebAssembly at Flow `fd8a756cc`, Blood was 2.14 times faster on CSV parse,
3.97 on CSV count, 4.36 on BLAKE3 and 1.66 on SHA-256, and Flow was ahead on
JSON lines (0.86). The
[receipt](https://github.com/flooooooooooow/flow/tree/main/benchmarks/blood/receipts/2027-01-01-x86-rows)
has the machines, the inputs and the raw lines.

A later run at Flow `f7c8b5eaa` measured the codecs again. Flow time over
Blood time was 1.10 for deflate level 6, 0.96 for inflate, 1.72 for JPEG
decode and 1.09 for the JSON walk. Built for x86-64-v3, as Blood is, Flow
was at 1.07, 0.95, 1.30 and 1.07. Blood wrote 0.3 percent fewer bytes. The
[receipt](https://github.com/flooooooooooow/flow/tree/main/benchmarks/blood/receipts/2027-01-01-x86-codecs)
has the raw lines.

## Historical measurements

These runs used selected best times. The raw samples and complete build
revisions are missing, so the tables cannot establish a repeatable lead.
The grep driver searches a single file and the query driver implements a
subset of jq. Results apply only to the listed operations. Flow adapted
techniques from Blood for decimal parsing, compression and JPEG decoding.

For a fresh comparison, record the compiler, project, harness and rival
commits, timestamp, hardware, flags and input hashes. Verify outputs first.
Alternate the programs on an idle machine and publish all paired samples,
medians and a 95% confidence interval for the paired time ratio. Treat
intervals spanning one as inconclusive. Separate different workloads.

Blood's page lists seven benchmarks, each against a well-known program or
library. The Flow programs for the same seven are in
[`benchmarks/blood/`](https://github.com/flooooooooooow/flow/tree/main/benchmarks/blood).
Each prints what its rival prints, and the outputs were compared before any
time was taken.

The middle column is the factor Blood's page gives for Blood against the
rival. The Flow columns were measured on an Apple M4 Max, macOS arm64, with
the rival on the same machine and the same file. The log and JSON files
are generated ones of the sizes Blood names. The table after this one runs
Blood itself on the same machine.

| Rival and workload | Blood's page | Flow, one thread | Flow, more threads |
| --- | --- | --- | --- |
| ripgrep 15.1, a regex over a 50 MB log | 2.37x faster | 2.4x faster (21.0 ms against 51.4 ms) | |
| jq 1.7.1, `select` over 60 MB of NDJSON | 15x faster | 16x faster (69 ms against 1,140 ms) | |
| fast_float, 2,000,000 decimal numbers | 1.40x faster | 1.58x faster (66.2 M cycles against 104.7 M) | 5.9x on eight |
| simdjson On Demand, a 3.3 MB document | 1.42x faster | 1.03x faster (12.91 M cycles against 13.27 M) | |
| Rust, the size of a six-function wasm module | 1.36x smaller | 1.11x smaller (546 bytes against 608) | |
| libdeflate, level 6, a 143.5 MB tar | 1.38x faster | 1.62x faster (1,962 M cycles against 3,175 M) | 6.7x faster on eight |
| libjpeg-turbo 3.2.1, a 3840x2160 JPEG | 1.23x faster | 1.13x faster (54.7 M cycles against 61.7 M) | 1.4x faster with two workers |

### blood and flow on one machine

Blood 0.0.28 was then run on the same Mac, on the same files across several
sessions. The Blood programs are Blood's own: its `bgrep` and `bjq` tools
and the drivers in `anomalyco/blood-benchmarks`, built with
`blood build --release`. Compression produces different byte streams and sizes. The JSON drivers
differ in copying work. All three columns use one thread.

| Workload | Blood 0.0.28 | Flow | Rival |
| --- | --- | --- | --- |
| Regex over the 50 MB log | 27.7 ms | 26.3 ms | ripgrep 64.1 ms |
| `-c ERROR` on the log | 10.6 ms | 9.9 ms | ripgrep 14.5 ms |
| `select` over 60 MB of NDJSON | 144 ms | 112 ms | |
| `select` over a 15 MB array | 29.1 ms | 24.2 ms | |
| 2,000,000 decimal numbers | 67.4 M cycles | 66.2 M | fast_float 104.7 M |
| Walk of the 3.3 MB gsoc document | 12.54 M cycles | 12.19 M | simdjson 13.27 M |
| Deflate at level 6, 143.5 MB tar | 2,023 M cycles, 59,808,354 bytes out | 1,953 M, 59,792,959 bytes out | libdeflate 3,175 M, 59,962,615 bytes |
| Inflate of the same tar | 412 M cycles | 399 M | libdeflate 463 M |
| Decode of the 3840x2160 JPEG | 53.8 M cycles | 53.9 M | libjpeg-turbo 61.7 M |

These are best runs, and runs of one program differ by a few percent. The
paired runs above are the ones to go by. Flow's deflate output is also 15,395
bytes smaller. Both JPEG drivers write four bytes a pixel.

Two more things in this table are not equal yet:

- **Checks.** When these runs were made, Flow's programs and the library code
  under them read through `ptr<T>`, which has no bounds check. Blood's drivers
  use no `std.Unsafe`, and Blood's own
  [method](https://github.com/anomalyco/blood-benchmarks/blob/main/METHODOLOGY.md)
  keeps checked and unchecked programs in separate tables. The search, query,
  decimal and JSON walk programs now read through `span<T>`, and the x86-64 table
  above times them that way. The deflate, inflate and JPEG rows have no checked
  run.
- **The JSON checksum.** When these runs were made, Flow's driver hashed eight
  bytes a turn of the loop and Blood's hashed one. Both now hash one, and the
  row needs a new run.

Blood's page gives a factor for Blood against each library. On this machine
one held, two came out higher and two lower:

| Against | Blood's page | Blood 0.0.28 here |
| --- | --- | --- |
| ripgrep, regex | 2.37x | 2.31x |
| libdeflate, level 6 | 1.38x | 1.57x |
| fast_float | 1.40x | 1.55x |
| simdjson | 1.42x | 1.06x |
| libjpeg-turbo | 1.23x | 1.15x |

Blood's page links to its
[benchmark repository](https://github.com/anomalyco/blood-benchmarks), whose
README names an AMD EPYC 9554P on a shared cloud machine and Blood 0.0.17.
The processor and the version both move these factors, so the table shows how
far they carry to this Mac. It does not show that Blood's own figures are wrong.

The JSON row is mostly a checksum. Each driver hashes every key and string
one byte at a time, and that loop takes about 10 M of the 12 to 13 M cycles.
Since [#2547](https://github.com/flooooooooooow/flow/pull/2547) (52805ba2a)
Flow's driver hashes a string with escapes piece by piece. Blood's decodes it
into a buffer first. Before that change Flow took 12.89 M. With the checksum replaced by the string length in both drivers,
Blood's parser takes 2.58 to 2.84 M cycles and Flow's 2.35 to 2.48 M. Flow's
parser is about 9 percent ahead, and Blood's checksum loop is about 6
percent ahead. Hashing two strings at once takes Flow's walk to 10.7 M. That
is left out of the row, because it speeds the driver's checksum and says
nothing about the parser.

The deflate and inflate rows were measured in a second session, with Blood
and Flow run in alternation. Each figure is the best of three or four. The
machine was loaded, and single inflate runs of the two overlap: Blood gave
412 to 457 M cycles and Flow 399 to 445 M.

The machine was doing other work during these runs, so the millisecond
rows are higher than in the first table. The cycle counts moved by 1 to 3
percent.

Build settings do not explain the gap. The same Flow programs built with
`-O3 -mcpu=native`, and with a profile-guided build, changed the JPEG
decode by under 1 percent and deflate by 3 percent. Blood's lead was in how
its library code is written.

The float row was 1.38 times in Blood's favour until Flow took the idea in
Blood's parser: learn the length of the number first, then read the digits
with no loop. `std.float_parse` first did that with two overlapping words.
It now finds the length with one 32-byte vector compare. Before both, Flow
took 96.6 M cycles.

The deflate row was 1.60 times in Blood's favour and the inflate row 1.18.
Both closed the same way, by taking Blood's design. The encoder in
`std.deflate` dropped its hash chains. It now looks up the latest position
for a hash and, from level 6, chooses the parse of each part by price, as
Blood's does. Level 6 went from 3,259 M cycles and 60,252,251 bytes to
1,953 M and 59,792,959. The decoder gained Blood's step tables: one byte
per entry for the bit count, so the next lookup waits on less, and short
matches fused into one entry. Inflate went from 481 M cycles to 399 M. The
routines credit Blood in their comments and `licenses/THIRD-PARTY-NOTICES.md`
carries its notice.

The JPEG row was 1.21 times in Blood's favour. Flow's decoder took two
designs from Blood's `pkg/image`: a Huffman table entry that carries the
amplitude of a short code, up to two coefficients a lookup, and a smaller
transform for blocks that end after one or two coefficients. Pixels did not
change. The decode went from 65 M cycles to 54 M.

The wasm rows are not the same test as Blood's. Blood's 1.36 times is for six
workloads such as CSV, regular expressions and SHA-256, after gzip. Flow's six
are small functions.

Other numbers from the same runs:

- ripgrep `-c ERROR` on the log: 7.2 ms against 10.1 ms.
- jq over one 15 MB array: 17.7 ms against 232 ms.
- Inflating the tar: 405 M cycles against libdeflate's 463 M.
- Deflate at level 9: 4,148 M cycles against libdeflate's 6,832 M, for an
  output 36,543 bytes smaller.
- Deflate on eight threads at level 6: 120 ms against 799 ms for libdeflate
  on one.
- The wasm module after `wasm-opt -Oz`: 546 bytes against Rust's 554.

Cycle counts are from `/usr/bin/time -l`, the difference between a long run
and a short one, best of four or five. Times are the best wall time of
three to seven runs.

## what flow adds

Seven more programs in `examples/blood/` take the same subjects further.
Two of them use a form Blood's examples have no counterpart for: a system
that changes over time is a `flow` block, and the compiler writes the
integrator.

Blood's `orbit` prints its options back. `kepler.flow` takes the same
command line and puts the moons in motion. The block below is the whole
model. The program checks the measured periods against Kepler's third law.

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/kepler.flow"
flow Moon {
    state x  : f64 = 1.0
    state y  : f64 = 0.0
    state vx : f64 = 0.0
    state vy : f64 = 1.0
    param mu : f64 = 1.0        # gravitational parameter of the planet

    solver { dt 1 ms  method rk4 }

    x evolves as vx
    y evolves as vy
    vx evolves as -mu * x / ((x * x + y * y) * sqrt(x * x + y * y))
    vy evolves as -mu * y / ((x * x + y * y) * sqrt(x * x + y * y))
}
```

Blood's airlock has two doors and nine states. `airlock_pressure.flow` adds
the air between the doors. The pressure closes on its target over time, and
the `always` block holds at every step. A controller that waits on a timer
opens the outer door onto 9.19 kPa, and the check catches it.

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/airlock_pressure.flow"
flow Chamber {
    state pressure : f64 = 101.3
    param target   : f64 = 101.3
    param rate     : f64 = 0.8      # 1/s

    solver { dt 10 ms  method rk4 }

    pressure evolves as rate * (target - pressure)

    always {
        pressure > -0.001
        pressure < 101.301
    }
}
```

`derive_function.flow` is a derive that runs at compile time. `Wire` adds up
the size of each field, so every offset is a constant the compiler worked
out, and it stops the build on a field with no fixed size.

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/derive_function.flow"
derive function Wire(t: Type) -> string {
    let mut consts: string = ""
    let mut lines: string = ""
    let mut at: i32 = 0
    for i in 0 to t.count {
        let f: Field = t.fields[i]
        let size: i32 = wire_bytes(f)
        if size == 0 {
            fail("Wire: field '" + f.name + "' of " + t.name + " is a " + f.type_name + ", which has no fixed size")
        }
        # A field marked @attr(align: 4) starts on a multiple of four.
        if attr(f, "align") == "4" and at % 4 != 0 {
            at = at + (4 - at % 4)
        }
        consts = consts + t.vis + "const " + upper(t.name) + "_" + upper(f.name) + "_AT: i32 = " + str(at) + "\n"
        lines = lines + "    puts(" + quote(str(at) + "  " + str(size) + "  " + f.name) + ")\n"
        at = at + size
    }
    consts = consts + t.vis + "const " + upper(t.name) + "_WIRE_BYTES: i32 = " + str(at) + "\n"
    return consts + t.vis + "function " + t.name + "_layout() -> void {\n    puts(" + quote(t.name + ": " + str(at) + " bytes") + ")\n" + lines + "}\n"
}
```

`derive_your_own.flow` writes four derives as templates: a CSV header and
row, field by field equality, the names of the fields in which two values
differ, and the sum of the integer fields. Two structs use them.

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/derive_your_own.flow"
# The names of the fields in which two values differ.
derive Diff {
    function $Name_diff(a: $Name, b: $Name) -> string {
        let mut names: string = ""
        $each { if !same(a.$field, b.$field) { names = names + " $field" } }
        return names
    }
}
```

The other three: `vault_proved.flow` gives the vault to the model checker and
proves the fixed version over every reachable state. `mirror_outages.flow`
runs the four concurrency rules against all sixteen outages. `note_crashes.flow`
fails every disk operation of a save in turn and shows which way of saving
tears the note.

## where the lines went

| Blood | Flow today |
| --- | --- |
| `@derive(...)` calls a Blood function at compile time | Six derives built into the compiler, and `derive Name { }` templates a program writes. A template repeats text for each field of a struct or each variant of an enum, and tests a field's type or its `@attr` with `$if`. A `derive function` is Flow that the compiler runs on the type: it loops, computes and calls other derive functions, and returns the text to write. It cannot reach a file, a process or the network, and a run is cut off after 5,000,000 steps |
| Enums with payloads, generic `Option<T>` | Enums with payloads and type parameters. `std.sum` has `Option<T>` and `Result<T, E>` |
| `let .Some(d) = ... else`, `?` | `let Option.Some(d) = ... else { }`, and `?` on an `Ok` or a `Some` |
| `test "..." (seed, random)` in the test runner | `test "..." (random: ptr<Tape>)` in `flow test`, with shrinking. The seed is fixed, and `flow test --seed` sets it |
| `type Month = u8 where ...`, checked at compile time | The same declaration and the same checks. `Option<Month>` is one byte: the empty variant is a base value the predicate refuses |
| `all`, `race`, `race_ok`, `scope` blocks with cancellation | The same four blocks, over fibers on a virtual or a real clock. A task is a call with any arguments, and `let (a: T, b: U) = all { f(), g() }` gives each task's value to a typed name |
| `layer` handlers with fields and parameters | `capability Name(parameters) { state field: T = value }`, installed with `handle E with Name(arguments)`. A field is a number, a bool, a string or a pointer |
| `std.simd` vector types in the language | `vecN<T>` in the language, checked in strict mode, on the C backend ([#2537](https://github.com/flooooooooooow/flow/pull/2537)) and the MLIR backend ([#2687](https://github.com/flooooooooooow/flow/pull/2687)) |
| A lifetime check on returned views | Strict mode refuses a span, a pointer or a string into a local that leaves its function, through calls in the same module. It refuses a local's address stored in what a parameter points to, in a global, or in a struct that is returned, whether the function stores it or a callee does, and it follows the address through a local array, through a local pointer to the heap, and through a pointer read out of memory. A callee that reads a pointer out of one argument and stores it in another is followed too. A call through a function value is assumed to keep, return or move any argument |
| Incremental checking for each definition | A parse cache for each module, keyed on its bytes, and check reuse for each function. The `flow` command turns both on |

Each row is tracked in [#2199](https://github.com/flooooooooooow/flow/issues/2199).

## How Flow models a program

Flow is a general-purpose programming language. Its compiler is written in Flow.
Consider what happens when you edit a file. At a fixed revision, a parser maps
source text to a syntax tree. In an editor, each keystroke produces a new
revision. The same parser works in both settings. The editor decides when to
run it and which state to carry forward.

When elapsed time matters to the calculation itself, a `flow` block lets you
write the equations directly. A value that stays fixed can remain a constant.

Both languages have typed effects, a model checker, property tests, task
blocks and derive. The differences below matter when choosing a language.

- **Change over time is in the language.** A `flow` block states how each
  quantity evolves and the compiler writes the integrator. An `always`
  block is checked at every step. Blood has no counterpart, and its orbit
  example prints its options back where Flow's puts the moons in motion.
- **Flow compiles to C.** A machine with a C compiler can build Flow and
  run its output. A fresh clone runs its first program in about 33 seconds
  with 384 MB of memory. Blood is a 144 MB binary for three platforms.
- **MLIR and GPU targets** sit beside the C backend.
- **The compiler can be read and rebuilt.** It is about 139,000 lines of
  Flow, it compiles itself to a fixed point on every change, and the
  repository takes pull requests, which Blood's does not.


## Packages and measured performance

Blood has a larger package catalog. It is also faster in the
checked x86-64 runs above at counting matches, walking the JSON document and
parsing decimals over 20 passes. Blood is in early pre-alpha, and its site says
there is no backward compatibility before 1.0.
