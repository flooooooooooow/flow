# Flow vs Blood

Blood's eleven published examples, each beside the Flow program that does the same job.

<div class="echo-hero">
<p class="echo-word">FLOW</p>
<p class="echo-lead">a language for things that change over time.<br>typed effects, a model checker and a property tester you can read in one sitting.<br>no garbage collector. compiles to C and MLIR.</p>
<p class="echo-warning"><strong>the count, up front.</strong> blood's eleven examples take 555 lines. the flow ports take 542. the first ports took 1,595. the last table says what blood still has that flow lacks.</p>
</div>

[Blood](https://blood-lang.org/) publishes eleven checked examples on a
page laid out much like this one. The sections below follow the order of
Blood's page.

The Flow column is cut from the files in
[`examples/blood/`](../../examples/blood/README.md). Those files are tests:
each asserts the values the Blood test asserts, and CI runs them. The Blood
column is quoted from blood-lang.org. Blood is MIT licensed, copyright 2026
Anomaly.

[← All language comparisons](../comparison.md)

## really counted

<div class="echo-stats">
<div><strong>11 / 11</strong><span>of blood's published examples ported, with the same assertions.</span></div>
<div><strong>26, 20, 34, 56 ms</strong><span>blood's four concurrency timelines, reproduced to the millisecond.</span></div>
<div><strong>6</strong><span>derives in the compiler: Json, SoA, Cli, Url, Draw and Show. a program writes more as templates, or as functions the compiler runs. the model checker, the property tester, the task runner, the effect handlers and a 32-byte vector are in the standard library.</span></div>
<div><strong>542 / 555</strong><span>lines of flow against lines of blood for the same eleven examples. the first ports took 1,595. four ports are shorter than blood's, and six more are within three lines.</span></div>
<div><strong>6</strong><span>programs past the originals, two of them on a <code>flow</code> block.</span></div>
<div><strong>4 of 7</strong><span>of blood's benchmarks run in flow. two match blood's margin over the same rival, one is level with the rival, one is behind it.</span></div>
</div>

## metaprogramming

Blood: "`@derive` calls a Blood function to generate code at compile time."
Flow has six derives built into the compiler: `Json`, `SoA`, `Cli`, `Url`,
`Draw` and `Show`. A program adds its own with `derive Name { }`, a template
that is written out once for each struct that names it, or with
`derive function Name(t: Type) -> string { }`, Flow that the compiler runs
on the type.

### json

<p class="echo-count">blood 19 lines · flow 22</p>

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

<p class="echo-count">blood 34 lines · flow 30</p>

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
    return "" + o.moons + " " + noun + ", rings " + state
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

<p class="echo-count">blood 16 lines · flow 17</p>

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

<p class="echo-count">blood 15 lines · flow 14</p>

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

<p class="echo-count">blood 53 lines · flow 55</p>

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
function explore(lock: Airlock) -> McReport {
    let step: (i64, i32) -> i64 = |code: i64, a: i32| -> i64 {
        let Option.Some(s) = next(lock, decode(code), Action { tag: a }) else { return 0 - 1 }
        return encode(s)
    }
    return mc_explore(encode(State { inner: Door.Shut, outer: Door.Shut }), 2, 9, step, both_open)
}

function main() -> i32 {
    # "both doors must never be open together"
    let safe: McReport = explore(Airlock { interlock: true })
    if safe.verdict != MC_PROVED { return 1 }
```

</div>
</div>

Both declare `Door` and match on it, both return an `Option`, and both read it with a `let ... else`. Flow takes `Option<T>` from `std.sum`. Blood implements a `verify.Model` trait. Flow passes a step function and an invariant to the checker in `lib/stdlib/modelcheck.flow`, which holds a state as a number, so the port has an `encode` and a `decode`. The Flow program also removes the interlock and checks that the rule breaks four steps in.

## native UI

Blood shows a drum machine built on its UI library. Its source is
unpublished, so there is nothing to set beside it.

## property tests

Blood: "a bank vault." Once locked, its balance must never go down.

<p class="echo-count">blood 24 lines · flow 26</p>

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

<p class="echo-count">blood 26 lines · flow 29</p>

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

function save_note(path: string, body: string) -> Result<u64, i32> with Fs, Clock {
    let ts: u64 = Clock.now()
    let err: i32 = Fs.write_atomic(path, body)
    if err != IO_OK { return Result.Err(err) }
    return Result.Ok(ts)
}
```

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/notes.flow"
    # "save a note"
    handle Fs, Clock with MemFs(), FixedClock {
        match save_note("/a.txt", "hi") {
            Result.Ok(ts) => { if ts != 0 { fail = 1 } }
            Result.Err(err) => { fail = 2 }
        }
    }
    if fail != 0 { return fail }

    # "a failed save keeps the original note"
    handle Fs, Clock with SimFs(2, 0 - 1), FixedClock {     # write 2 fails
        if Fs.write("/note", "first") != IO_OK { fail = 3 }
        match save_note("/note", "second") {
            Result.Ok(ts) => { fail = 4 }
            Result.Err(err) => { if err != IO_ERROR { fail = 5 } }
        }
        if strcmp(Fs.read_text("/note"), "first") != 0 { fail = 6 }
    }
    if fail != 0 { return fail }
    println("save_note: saved in memory, and a failed save kept the first note")
    return 0
}
```

</div>
</div>

Blood's `needs { Fs, Clock }` is Flow's `with Fs, Clock`. `provide` is `handle ... with ...`. Blood's `fails { IoError }` is a `Result<u64, i32>` here, the generic enum from `std.sum`, and each `?` is a `match`. The effects and their handlers are in `lib/stdlib/sys.flow`, as Blood's are in `std.sys`. `MemFs()` and `SimFs(eio_at, space)` hold state: each install starts with no files, and `SimFs(2, 0 - 1)` fails its second write.

## incremental compilation

Blood: "an online order."

<p class="echo-count">blood 31 lines · flow 34</p>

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

The program ports directly. flowc keeps a parse cache for each module, keyed on the file's bytes: a rebuild of this program reads 18 records and parses nothing, and an edit parses the one module that changed. Type checking and C generation run on the whole program every build. With `FLOWC_PROFILE=text` flowc reports 20 ms for this file on an arm64 Mac. Blood's cache works for each definition.

## refinement types

Blood: "`where` limits the values a type accepts."

<p class="echo-count">blood 53 lines · flow 45</p>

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

Blood shows a fluid simulation running in the browser. Its source is
unpublished too. Flow has a wasm target and a field DSL, and no port of
this one.

## no lifetime annotations

Blood: "the compiler checks that a borrowed view can't outlive the value it borrows."

<p class="echo-count">blood 7 lines · flow 12</p>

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

Returning `longer_bytes(orbit[0..5], sun[0..3])` for two local arrays is refused with "span outlives borrowed storage `orbit`". The check follows calls inside one module. A string built in a local buffer is refused the same way, with "string outlives local `buf`". Flow copies where Blood moves, so a view stays good until its storage goes out of scope, and there is no move to reject.

## concurrency

Blood: "run tasks together, or race them and cancel the rest."

<p class="echo-count">blood 241 lines · flow 226</p>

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

## zero unsafe

Blood: "safe code can load 32 bytes at once."

<p class="echo-count">blood 16 lines · flow 22</p>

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
function has_byte(data: ptr<u8>, len: i32, b: u8) -> bool {
    let needle: U8x32 = u8x32_splat(b)
    let mut pos: i32 = 0
    while pos + 32 <= len {
        if u8x32_any(u8x32_eq(u8x32_load(&data[pos]), needle)) { return true }
        pos = pos + 32
    }
    while pos < len {
        if data[pos] == b { return true }
        pos = pos + 1
    }
    return false
}
```

</div>
</div>

Blood's `std.simd.u8x32` is a vector type in the language. Flow's `U8x32` is a library type in `lib/stdlib/simd.flow`: each operation is a fixed loop over 32 bytes, and clang compiles `has_byte` to two `cmeq.16b` for each block on arm64. `u8x32_mask` turns a comparison into a 32-bit set of positions.

## speed

Blood's page lists seven results against C and Rust libraries. Flow has run
all seven. Blood's figures are the ones on its page, from its machine.
Flow's are from an Apple M4 Max with other work running, against the rival
as Homebrew builds it. Each Flow program's output was compared with the
rival's, byte for byte.

| Blood's page | Flow, measured | With |
| --- | --- | --- |
| 2.37x ripgrep, a regex through a 50 MB log. Its repository lists the `grep` suite as pending | 2.3x ripgrep 15.1.0 on one thread: 19.4 ms against 45 ms | `std.byte_dfa` |
| 15x jq, a filter over 15 MB of JSON | 16x jq 1.7.1 on an array (15.5 ms against 250 ms), 14x on NDJSON | `benchmarks/blood/jq_filter.flow` |
| 1.40x fast_float, map coordinates. Its repository lists the `float-url` suite as pending | Level with fast_float 9.0.2 in the same loop on one thread, 1.2x ahead of its line-split loop, 2x `strtod`. With the file cut at line ends, four threads parse it 4.3 times faster than fast_float on one, for more processor time in total | `std.float_parse`, `benchmarks/blood/float_parse_par.flow` |
| 1.38x libdeflate at level 6, on the 211.9 MB Silesia set. Its repository rates the result as faster in direction only | Behind on one thread: compressing takes 1.1 to 1.3 times libdeflate's time, and decompressing 1.1 to 1.2 times. `std.deflate_par` compresses 2.7 times faster than libdeflate 1.26 on four threads and 5 times on eight, on a 143.5 MB tar, for more processor time in total. Compressing on one thread is 1.5 to 2.6 times faster than zlib | `std.deflate`, `std.deflate_par` |
| 1.42x simdjson. The repository row is a pull parse of `gsoc-2018.json` against simdjson On Demand, at 1.43x | Level with simdjson 4.2.4 On Demand on the same file. With both programs hashing every key and string: 3.62 ms against 3.67 ms. With the hashes left out: 0.82 ms against 0.86 ms. The hash is about four fifths of the work | `std.json_pull`, `benchmarks/blood/json_walk.flow` |
| 1.23x libjpeg-turbo, a 4K JPEG. The repository row decodes a synthetic 3840x2160 4:2:0 photo ten times against the Ubuntu build of libjpeg-turbo 2.1.5 | Behind on one thread: 18.4 ms against 17.4 ms for libjpeg-turbo 3.2.1. 1.4x ahead with two worker threads, at 12.0 ms, for more processor time in total. The pixels are those of stb_image | The `image` package, `benchmarks/blood/jpeg_decode.flow` |
| 1.36x smaller wasm than Rust. Its repository lists the `wasm` suite as pending, with no receipt | 1.11x smaller than Rust 1.98.0 for six small functions: 546 bytes against 608 as built. After `wasm-opt -Oz` on both: 546 against 554 | `flow wasm32 -O Os`, `benchmarks/blood/wasm_kit.flow` |

Blood's [benchmark repository](https://github.com/anomalyco/blood-benchmarks)
tags its current receipts `exploratory`: they come from a shared cloud VM.
Of its 42 suites it counts 6 as measured. It marks its own float result as
needing a rerun, and withdraws an earlier decompression figure. Read on
2026-12-28.

The programs and modules are in pull requests of their own and are
tracked in [#2199](https://github.com/flooooooooooow/flow/issues/2199).

## what flow adds

Six more programs in `examples/blood/` take the same subjects further.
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
| `std.simd` vector types in the language | `U8x32` in the library, compiled to vector instructions by clang |
| A lifetime check on returned views | Strict mode refuses a span, a pointer or a string into a local that leaves its function, through calls in the same module. It refuses a local's address stored in what a parameter points to, in a global, or in a struct that is returned, whether the function stores it or a callee does, and it follows the address through a local array, through a local pointer to the heap, and through a pointer read out of memory. A callee that reads a pointer out of one argument and stores it in another is followed too. A call through a function value is assumed to keep, return or move any argument |
| Incremental checking for each definition | A parse cache for each module, keyed on its bytes. Type checking and code generation run on the whole program every build |

Each row is tracked in [#2199](https://github.com/flooooooooooow/flow/issues/2199).

## when blood is the better choice

Choose Blood today for a compiler that checks one definition again when
only that definition changed. Blood is in early pre-alpha, and its site says there is no
backward compatibility before 1.0.

Choose Flow for systems that evolve in time (dynamics, control, DSP, fields),
for effect handlers over a C-compatible core, and for the MLIR and GPU
targets.
