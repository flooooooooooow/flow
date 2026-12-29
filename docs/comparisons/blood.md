# Flow vs Blood

Blood's eleven published examples, each beside the Flow program that does the same job.

<div class="echo-hero">
<p class="echo-word">FLOW</p>
<p class="echo-lead">a language for things that change over time.<br>typed effects, a model checker and a property tester you can read in one sitting.<br>no garbage collector. compiles to C and MLIR.</p>
<p class="echo-warning"><strong>the count, up front.</strong> blood's eleven examples take 555 lines. the flow ports take 574. the first ports took 1,595. the last table says where the remaining lines are.</p>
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
<div><strong>6</strong><span>derives in the compiler: Json, SoA, Cli, Url, Draw and Show. the model checker, the property tester, the task runner, the effect handlers and a 32-byte vector are in the standard library.</span></div>
<div><strong>574 / 555</strong><span>lines of flow against lines of blood for the same eleven examples. the first ports took 1,595. three ports are shorter than blood's, and three more are within two lines.</span></div>
<div><strong>5</strong><span>programs past the originals, two of them on a <code>flow</code> block.</span></div>
<div><strong>7 / 7</strong><span>of blood's benchmarks run against the same rivals. flow is ahead of ripgrep, jq and fast_float, level with simdjson, and within 6 percent of libdeflate and libjpeg-turbo on one thread. the speed section has the numbers.</span></div>
</div>

## metaprogramming

Blood: "`@derive` calls a Blood function to generate code at compile time."
Flow has six derives, and they are built into the compiler: `Json`, `SoA`,
`Cli`, `Url`, `Draw` and `Show`. A Flow program cannot yet write its own.

### json

<p class="echo-count">blood 19 lines · flow 21</p>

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
# `Observation_json_decode`. `rename` sets the key, and `omit_empty` leaves an
# empty crater out of the text and lets the key be absent when reading.

@derive(Json)
struct Observation {
    @json(rename: "target")
    name: string,
    @json(omit_empty)
    crater: string
}

function record(o: Observation) -> string {
    return Observation_json_encode(o)
}

function main() -> i32 {
    # "a missing crater is absent from the encoded observation"
    let o: Observation = Observation { name: "Mimas", crater: "" }
    if strcmp(record(o), "{\"target\":\"Mimas\"}") != 0 { return 1 }
    let tagged: Observation = Observation { name: "Mimas", crater: "Herschel" }
    if strcmp(record(tagged), "{\"target\":\"Mimas\",\"crater\":\"Herschel\"}") != 0 { return 2 }
    let mut again: Observation = Observation { name: "", crater: "" }
    if !Observation_json_decode(record(tagged), &again) { return 3 }
    if strcmp(again.crater, "Herschel") != 0 { return 4 }
```

</div>
</div>

`@derive(Json)` writes `Observation_json_encode` and `Observation_json_decode`. Blood holds the optional crater in an `Option<str>`. Flow has no generic `Option` yet, so an empty string stands for a missing crater.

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

<p class="echo-count">blood 53 lines · flow 61</p>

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

enum Option<T> { None, Some(T) }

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

Both declare `Door` and match on it, and both return an `Option`. Flow declares `Option<T>` in the file, since its standard library has none yet, and reads one with a `match` where Blood writes `let .Some(d) = ... else`. Blood implements a `verify.Model` trait. Flow passes a step function and an invariant to the checker in `lib/stdlib/modelcheck.flow`, which holds a state as a number, so the port has an `encode` and a `decode`. The Flow program also removes the interlock and checks that the rule breaks four steps in.

## native UI

Blood shows a drum machine built on its UI library. Its source is
unpublished, so there is nothing to set beside it.

## property tests

Blood: "a bank vault." Once locked, its balance must never go down.

<p class="echo-count">blood 24 lines · flow 39</p>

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

# "a locked balance never decreases"
function locked_balance_never_decreases(random: ptr<Tape>) -> bool {
    let mut v: Vault = Vault { balance: 0, locked: false }
    let steps: i32 = tape_pick(random, 10) as i32
    for i in 0 to steps {
        let before: Vault = v
        apply(&v, Action_draw(random))
        if before.locked and v.balance < before.balance { return false }
    }
    return true
}
```

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/vault.flow"
    let mut report: PropReport = prop_check(42, 1000, locked_balance_never_decreases)
    if !report.failed { return 1 }
    println("case " + report.failing_case + " failed, shrunk in " + report.shrinks
            + " steps (" + report.replays + " replays)")
    let random: ptr<Tape> = &report.tape
    if tape_pick(random, 10) != 3 { return 2 }
    let a: string = Action_show(Action_draw(random))
    let b: string = Action_show(Action_draw(random))
    let c: string = Action_show(Action_draw(random))
    println("  " + a + ", " + b + ", " + c)
    if strcmp(a, "Deposit(1)") != 0 or strcmp(b, "Lock") != 0 or strcmp(c, "Withdraw(1)") != 0 { return 3 }
```

</div>
</div>

`@derive(Draw)` writes the random generator in both. Blood's test runner supplies the seed and the tape. Flow calls `prop_check` from `lib/stdlib/proptest.flow`. Blood's test fails on purpose. The Flow program expects the failure and reads the shrunk input back with the derived `Action_show`: Deposit(1), Lock, Withdraw(1).

## effects

Blood: "save_note uses a clock and a file system."

<p class="echo-count">blood 26 lines · flow 32</p>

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

enum Result<T, E> { Ok(T), Err(E) }

function save_note(path: string, body: string) -> Result<u64, i32> with Fs, Clock {
    let ts: u64 = Clock.now()
    let err: i32 = Fs.write_atomic(path, body)
    if err != IO_OK { return Result.Err(err) }
    return Result.Ok(ts)
}
```

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/notes.flow"
    # "save a note"
    fs_reset()
    handle Fs, Clock with MemFs, FixedClock {
        match save_note("/a.txt", "hi") {
            Result.Ok(ts) => { if ts != 0 { fail = 1 } }
            Result.Err(err) => { fail = 2 }
        }
    }
    if fail != 0 { return fail }

    # "a failed save keeps the original note"
    fs_reset()
    handle Fs, Clock with SimFs, FixedClock {
        if Fs.write("/note", "first") != IO_OK { fail = 3 }
        disk_faults(2, 0 - 1)      # the write of "first" was number 1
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

Blood's `needs { Fs, Clock }` is Flow's `with Fs, Clock`. `provide` is `handle ... with ...`. Blood's `fails { IoError }` is a `Result<u64, i32>` here, a generic enum the file declares, and each `?` is a `match`. The effects and their handlers are in `lib/stdlib/sys.flow`, as Blood's are in `std.sys`. `SimFs` is the disk that fails the write it is told to fail.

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

The program ports directly. With `FLOWC_CHECK_REUSE=1`, flowc keeps a record of what each function's check wrote and reuses it on the next build while the body is unchanged ([compile profile](../project/compile-profile.md)). It is opt-in, and a single file with no imports, like this one, is still checked in full.

## refinement types

Blood: "`where` limits the values a type accepts."

<p class="echo-count">blood 53 lines · flow 58</p>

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
distinct type Month = u8

# One byte holds either a month or nothing. Zero is outside 1..12, so it can
# stand for the empty case and `Option<Month>` needs no second byte.
distinct type MaybeMonth = u8

function month_check(n: u8) -> MaybeMonth {
    if n >= 1 and n <= 12 {
        return n as MaybeMonth
    }
    return (0 as u8) as MaybeMonth
}

function is_month(m: MaybeMonth) -> bool {
    return (m as u8) != 0
}

function month_of(m: MaybeMonth) -> Month {
    return (m as u8) as Month
}

# Blood needs no fallback arm, because a Month is known to lie in 1..12.
# Flow sees a u8 here and asks for the `default`.
function quarter(m: Month) -> string {
    match m as u8 {
        1 | 2 | 3 => { return "Q1" }
        4 | 5 | 6 => { return "Q2" }
        7 | 8 | 9 => { return "Q3" }
        10 | 11 | 12 => { return "Q4" }
        default { return "" }
    }
}
```

</div>
</div>

Blood rejects `quarter(13)` at compile time and needs no fallback arm. Flow's `distinct type` keeps a plain `u8` from being used as a `Month`, and `month_check` is the one way in. The literal 13 is accepted, and the `match` keeps its `default`. Both fit an optional month in one byte.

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

Blood proves the view cannot outlive what it borrows, and rejects a move of the borrowed value while the view is alive. Flow returns the same view and makes no such proof.

## concurrency

Blood: "run tasks together, or race them and cancel the rest."

<p class="echo-count">blood 241 lines · flow 213</p>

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
# The start of Blood's `fetch`: note the start, ask the network, and hand
# the runner the sleep, the outcome and the cleanup time.
function fetch_start(m: i32) -> TaskSpec with Network, Trace {
    Trace.started(m)
    let r: Reply = Network.reply(m)
    return TaskSpec { work_ms: r.ms, fails: r.down, close_ms: close_ms(m) }
}

# The rest of `fetch`: its `catch`, its `fail` and its `defer`.
function fetch_event(m: i32, event: i32) -> void with Trace {
    if event == EVENT_FAILED { Trace.failed(m) }
    if event == EVENT_CANCELLED { Trace.cancelled(m) }
    if event == EVENT_CLOSED { Trace.closed(m) }
}

function sync_all() -> GroupResult with Network, Trace {
    return tasks_run(GROUP_ALL, 4, 0, fetch_start, fetch_event)
}
```

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/concurrency.flow"
# "all: eu fails at 16 ms, west and asia cancel, all cleanup finishes before return"
function test_all() -> i32 {
    recorder_reset()
    let mut r: GroupResult = GroupResult { decided_by: 0 - 1, outcome: 0, outcomes: null, peak: 0 }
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

Blood has `all { }`, `race { }`, `race_ok { }` and `scope { fork { } }` as blocks over real tasks. Flow has no such blocks. The port gives the four rules to a runner on a virtual clock (`lib/stdlib/tasks.flow`), and a fetch is a plan the runner executes. The two services are Flow effects. All four of Blood's timelines are asserted to the millisecond: 26, 20, 34 and 56 ms.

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

Blood's `std.simd.u8x32` is a vector type in the language. Flow's `U8x32` is a library type in `lib/stdlib/simd.flow`: each operation is a fixed loop over 32 bytes, and clang compiles `has_byte` to two `cmeq.16b` for each block on arm64.

## speed

Blood's page lists seven benchmarks, each against a well-known program or
library. The Flow programs for the same seven are in
[`benchmarks/blood/`](https://github.com/flooooooooooow/flow/tree/main/benchmarks/blood).
Each prints what its rival prints, and the outputs were compared before any
time was taken.

The middle column is the factor Blood's page gives for Blood against the
rival. The Flow columns were measured on an Apple M4 Max, macOS arm64, with
the rival on the same machine and the same file. Blood itself was not run
here, and the log and JSON files are generated ones of the sizes Blood
names, so the Blood column and the Flow columns are separate measurements.

| Rival and workload | Blood's page | Flow, one thread | Flow, more threads |
| --- | --- | --- | --- |
| ripgrep 15.1, a regex over a 50 MB log | 2.37x faster | 2.4x faster (21.0 ms against 51.4 ms) | |
| jq 1.7.1, `select` over 60 MB of NDJSON | 15x faster | 16x faster (69 ms against 1,140 ms) | |
| fast_float, 2,000,000 decimal numbers | 1.40x faster | 1.07x faster (97.2 M cycles against 104.0 M) | 5.9x on eight |
| simdjson On Demand, a 3.3 MB document | 1.42x faster | level (13.43 M cycles against 13.37 M) | |
| Rust, the size of a six-function wasm module | 1.36x smaller | 1.11x smaller (546 bytes against 608) | |
| libdeflate, level 6, a 143.5 MB tar | 1.38x faster | 1.03x slower (3,296 M cycles against 3,188 M) | 5.0x faster on eight |
| libjpeg-turbo 3.2.1, a 3840x2160 JPEG | 1.23x faster | 1.06x slower (65.5 M cycles against 61.9 M) | 1.4x faster with two workers |

Read against the rivals, Flow is ahead on three, level on one, smaller on
one, and behind by 3 and 6 percent on the two that are hand-tuned C with
assembly paths. Read against Blood's own factors, Flow matches the ripgrep
and jq rows and is short of the other five on one thread.

Other numbers from the same runs:

- ripgrep `-c ERROR` on the log: 7.2 ms against 10.1 ms.
- jq over one 15 MB array: 17.7 ms against 232 ms.
- Inflating the tar: 480 M cycles against libdeflate's 464 M.
- Deflate at level 9: 5,392 M cycles against libdeflate's 6,579 M, for an
  output 0.6 percent larger.
- The wasm module after `wasm-opt -Oz`: 546 bytes against Rust's 554.

Cycle counts are from `/usr/bin/time -l`, the difference between a long run
and a short one, best of four or five. Times are the best wall time of
three to seven runs.

## what flow adds

Five more programs in `examples/blood/` take the same subjects further.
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

The other three: `vault_proved.flow` gives the vault to the model checker and
proves the fixed version over every reachable state. `mirror_outages.flow`
runs the four concurrency rules against all sixteen outages. `note_crashes.flow`
fails every disk operation of a save in turn and shows which way of saving
tears the note.

## where the lines went

| Blood | Flow today |
| --- | --- |
| `@derive(...)` calls a Blood function at compile time | Six derives built into the compiler: `Json`, `SoA`, `Cli`, `Url`, `Draw`, `Show` |
| Enums with payloads, generic `Option<T>` | Enums with payloads and type parameters. A file declares its own `Option<T>`: the standard library has none yet |
| `let .Some(d) = ... else`, `?` | A `match` with two arms. This is most of what the airlock and the note still add |
| `test "..." (seed, random)` in the test runner | A call to `prop_check`, and a `main` that reads the report |
| `type Month = u8 where ...`, checked at compile time | `distinct type` and a checked constructor |
| `all`, `race`, `race_ok`, `scope` blocks with cancellation | A library on a virtual clock |
| `layer` handlers with fields and parameters | `capability` with state in module statics |
| `std.simd` vector types in the language | `U8x32` in the library, compiled to vector instructions by clang |
| A lifetime check on returned views | The view is returned unchecked |
| Incremental checking | Opt-in. `FLOWC_CHECK_REUSE=1` keeps a record of each function's check and reuses it while the body is unchanged |

Each row is tracked in [#2199](https://github.com/flooooooooooow/flow/issues/2199).

## when blood is the better choice

Choose Blood today for code that writes its own derives, leans on `?` and
refinement types, or needs structured concurrency blocks and a lifetime check
on views. Those are in its language. Blood is in early pre-alpha, and its site says there is no backward
compatibility before 1.0.

Choose Flow for systems that evolve in time (dynamics, control, DSP, fields),
for effect handlers over a C-compatible core, and for the MLIR and GPU
targets.
