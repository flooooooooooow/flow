# Flow vs Blood

Blood's eleven published examples, each beside the Flow program that does the same job.

<div class="echo-hero">
<p class="echo-word">FLOW</p>
<p class="echo-lead">a language for things that change over time.<br>typed effects, a model checker and a property tester you can read in one sitting.<br>no garbage collector. compiles to C and MLIR.</p>
<p class="echo-warning"><strong>the count, up front.</strong> blood's eleven examples take 555 lines. the flow ports take 1,595. the last table says where the lines went.</p>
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
<div><strong>417 lines</strong><span>for a model checker, a property tester with shrinking and a task runner. blood ships these in its standard library. here they are three files.</span></div>
<div><strong>2.9×</strong><span>the code blood needs for the same eleven examples. blood has derive, sum types and concurrency blocks. flow writes those parts out.</span></div>
<div><strong>5</strong><span>programs past the originals, two of them on a <code>flow</code> block.</span></div>
<div><strong>0</strong><span>speed numbers. blood's page lists seven benchmarks. flow has run none of them yet.</span></div>
</div>

## metaprogramming

Blood: "`@derive` calls a Blood function to generate code at compile time."
Flow has no derive. Each of the four is written out as the derive would
produce it.

### json

<p class="echo-count">blood 19 lines · flow 133</p>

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
struct Observation {
    name: string,          # @std.Json(rename: "target")
    has_crater: bool,      # crater: Option<str>, @std.Json(omit_empty: true)
    crater: string
}

struct Decoded { ok: bool, value: Observation }

# ---- Encoding ----------------------------------------------------------------

function json_string(text: string) -> string {
    let src: ptr<u8> = text as ptr<u8>
    let n: i32 = strlen(text) as i32
    let out: ptr<u8> = calloc((n * 2 + 3) as i64, 1) as ptr<u8>
    let mut w: i32 = 1
    out[0] = 34                                  # "
    let mut i: i32 = 0
    while i < n {
        let c: u8 = src[i]
        if c == 34 or c == 92 {                  # " and \
            out[w] = 92
            w = w + 1
        }
        out[w] = c
        w = w + 1
        i = i + 1
    }
    out[w] = 34
    return out as string
}

function encode(o: Observation) -> string {
    let mut text: string = "{" + json_string("target") + ":" + json_string(o.name)
    if o.has_crater {
        text = text + "," + json_string("crater") + ":" + json_string(o.crater)
    }
    return text + "}"
}
```

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/derive_json.flow"
    # "a missing crater is absent from the encoded observation"
    let o: Observation = Observation { name: "Mimas", has_crater: false, crater: "" }
    if strcmp(encode(o), "{\"target\":\"Mimas\"}") != 0 { return 1 }

    let tagged: Observation = Observation { name: "Mimas", has_crater: true, crater: "Herschel" }
    if strcmp(encode(tagged), "{\"target\":\"Mimas\",\"crater\":\"Herschel\"}") != 0 { return 2 }

    let again: Decoded = decode(encode(tagged))
    if !again.ok { return 3 }
    if !again.value.has_crater or strcmp(again.value.crater, "Herschel") != 0 { return 4 }
```

</div>
</div>

Flow has no derive. The encoder and the decoder are written out, as a derive would produce them. The same holds for the other three derives below.

### a command line

<p class="echo-count">blood 34 lines · flow 67, and a 48-line parser</p>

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
function describe(o: Orbit) -> string {
    let noun: string = if o.moons == 1 { "moon" } else { "moons" }
    let state: string = if o.rings { "on" } else { "off" }
    return "" + o.moons + " " + noun + ", rings " + state
}

# Exit status: 0 on success, 1 for an I/O error, 2 for a usage error.
function run(args: ptr<string>, count: i32) -> i32 with Stdio {
    let p: OrbitParse = orbit_parse(args, count)
    if p.status == CLI_HELP {
        return if Stdio.write_out(orbit_help("orbit") + "\n") == 0 { 0 } else { 1 }
    }
    if p.status == CLI_VERSION {
        return if Stdio.write_out("orbit 0.1.0\n") == 0 { 0 } else { 1 }
    }
    if p.status == CLI_USAGE {
        Stdio.write_out("orbit: " + p.message + "\n" + orbit_help("orbit") + "\n")
        return 2
    }
    return if Stdio.write_out(describe(p.value) + "\n") == 0 { 0 } else { 1 }
}
```

</div>
</div>

The parser Blood derives is [`support/orbit_command.flow`](../../examples/blood/support/orbit_command.flow) in Flow. Stdio is an effect in both. The Flow test installs a handler that captures the output and compares it.

### columns

<p class="echo-count">blood 16 lines · flow 64</p>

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
struct Star { x: u8, y: u8 }

struct StarSoA {
    x: ptr<u8>,
    y: ptr<u8>,
    len: i32,
    cap: i32
}

function star_soa_new() -> StarSoA {
    return StarSoA {
        x: calloc(4, 1) as ptr<u8>,
        y: calloc(4, 1) as ptr<u8>,
        len: 0, cap: 4
    }
}

function star_soa_push(stars: ptr<StarSoA>, row: Star) -> void {
    if stars.len == stars.cap {
        stars.cap = stars.cap * 2
        stars.x = realloc(stars.x as ptr<void>, stars.cap as i64) as ptr<u8>
        stars.y = realloc(stars.y as ptr<void>, stars.cap as i64) as ptr<u8>
    }
    stars.x[stars.len] = row.x
    stars.y[stars.len] = row.y
    stars.len = stars.len + 1
}
```

</div>
</div>

The columns, `new` and `push` are written by hand.

### an http route

<p class="echo-count">blood 15 lines · flow 47</p>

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
function path_segment(text: string) -> string {
    let src: ptr<u8> = text as ptr<u8>
    let n: i32 = strlen(text) as i32
    let out: ptr<u8> = calloc((n * 3 + 1) as i64, 1) as ptr<u8>
    let mut w: i32 = 0
    let mut i: i32 = 0
    while i < n {
        let c: u8 = src[i]
        if is_unreserved(c) {
            out[w] = c
            w = w + 1
        } else {
            out[w] = 37                          # %
            out[w + 1] = hex_digit(c / 16)
            out[w + 2] = hex_digit(c % 16)
            w = w + 3
        }
        i = i + 1
    }
    return out as string
}

# service Sky { @http.get(path: "/charts/{name}") fn chart(name: str) -> str }
function sky_url_chart(name: string) -> string {
    return "/charts/" + path_segment(name)
}

function link(name: string) -> string {
    return sky_url_chart(name)
}

function main() -> i32 {
    # "a chart name stays in one path segment"
    if strcmp(link("Lyra"), "/charts/Lyra") != 0 { return 1 }
    if strcmp(link("Ursa Major"), "/charts/Ursa%20Major") != 0 { return 2 }
    if strcmp(link("Orion"), "/charts/Orion") != 0 { return 3 }

    # A name that tries to leave its segment stays inside it.
    if strcmp(link("../admin?x=1#top"), "/charts/..%2Fadmin%3Fx%3D1%23top") != 0 { return 4 }
    println(link("Ursa Major"))
    return 0
}
```

</div>
</div>

The Flow test adds one case: a name that tries to leave its segment is encoded and stays inside it.

## model checking

Blood: "an airlock. its doors must never both be open."

<p class="echo-count">blood 53 lines · flow 94, and a 93-line checker</p>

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
function advance(door: Door, other: Door, interlock: bool) -> MaybeDoor {
    match door.tag {
        Door_Shut => {
            if other.tag == Door_Open { return no_door() }
            return some_door(Door_Cleared)
        }
        Door_Cleared => {
            if interlock and other.tag == Door_Open { return no_door() }
            return some_door(Door_Open)
        }
        default {
            return some_door(Door_Shut)
        }
    }
}

function next(m: Airlock, s: State, a: Action) -> MaybeState {
    if a.tag == Action_Inner {
        let d: MaybeDoor = advance(s.inner, s.outer, m.interlock)
        return MaybeState { some: d.some, state: State { inner: d.door, outer: s.outer } }
    }
    let d: MaybeDoor = advance(s.outer, s.inner, m.interlock)
    return MaybeState { some: d.some, state: State { inner: s.inner, outer: d.door } }
}
```

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/airlock.flow"
function explore(lock: Airlock) -> McReport {
    let step: (i64, i32) -> i64 = |code: i64, a: i32| -> i64 {
        let n: MaybeState = next(lock, decode(code), Action { tag: a })
        if n.some {
            return encode(n.state)
        }
        return 0 - 1
    }
    let init: State = State { inner: Door { tag: Door_Shut }, outer: Door { tag: Door_Shut } }
    return mc_explore(encode(init), 2, 9, step, both_open)
}

function main() -> i32 {
    # "both doors must never be open together"
    let safe: McReport = explore(Airlock { interlock: true })
    if safe.verdict != MC_PROVED { return 1 }
    if safe.states != 8 { return 2 }
    println("interlock on:  proved, " + safe.states + " states, " + safe.transitions + " transitions")

    # Without the interlock both doors can be cleared while shut, and then
    # both swing open.
    let unsafe: McReport = explore(Airlock { interlock: false })
    if unsafe.verdict != MC_REFUTED { return 3 }
    if unsafe.trace_len != 4 { return 4 }
```

</div>
</div>

Blood implements a `verify.Model` trait and the library does the search. The Flow port passes a step function and an invariant to a breadth-first checker in `support/modelcheck.flow`. It also removes the interlock and checks that the search returns the 4-step path to two open doors.

## native UI

Blood shows a drum machine built on its UI library. Its source is
unpublished, so there is nothing to set beside it.

## property tests

Blood: "a bank vault." Once locked, its balance must never go down.

<p class="echo-count">blood 24 lines · flow 72, and a 169-line tester</p>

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
function apply(v: ptr<Vault>, action: Action) -> void {
    match action.kind.tag {
        ActionKind_Deposit => {
            if !v.locked {
                v.balance = v.balance + (action.amount as u64)
            }
        }
        ActionKind_Withdraw => {
            # The missing lock check.
            let n: u64 = action.amount as u64
            if v.balance >= n {
                v.balance = v.balance - n
            }
        }
        default {
            v.locked = true
        }
    }
}

# What `@derive(std.Draw)` writes in Blood: one choice for the variant, one
# for its payload.
function draw_action(random: ptr<Tape>) -> Action {
    let kind: i32 = tape_pick(random, 3) as i32
    let mut amount: u8 = 0
    if kind != ActionKind_Lock {
        amount = tape_pick(random, 256) as u8
    }
    return Action { kind: ActionKind { tag: kind }, amount: amount }
}

# "a locked balance never decreases"
function locked_balance_never_decreases(random: ptr<Tape>) -> bool {
    let mut v: Vault = Vault { balance: 0, locked: false }
    let steps: i32 = tape_pick(random, 10) as i32
    let mut i: i32 = 0
    while i < steps {
        let before: Vault = v
        apply(&v, draw_action(random))
        if before.locked and v.balance < before.balance {
            return false
        }
        i = i + 1
    }
    return true
}
```

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/vault.flow"
    let mut report: PropReport = prop_check(42, 1000, locked_balance_never_decreases)
    if !report.failed { return 1 }
    println("case " + report.failing_case + " failed, shrunk in " + report.shrinks
            + " steps (" + report.replays + " replays)")

    # Read the shrunk tape back as the actions it stands for.
    let random: ptr<Tape> = &report.tape
    let steps: i32 = tape_pick(random, 10) as i32
    if steps != 3 { return 2 }
    let a: Action = draw_action(random)
    let b: Action = draw_action(random)
    let c: Action = draw_action(random)
    println("  " + show(a))
    println("  " + show(b))
    println("  " + show(c))
    if a.kind.tag != ActionKind_Deposit or a.amount != 1 { return 3 }
    if b.kind.tag != ActionKind_Lock { return 4 }
    if c.kind.tag != ActionKind_Withdraw or c.amount != 1 { return 5 }
```

</div>
</div>

Blood's test runner supplies the seed and the tape, and `@derive(std.Draw)` writes the generator. In Flow the generator is `draw_action` and the runner is `prop_check` from `support/proptest.flow`. Blood's test fails on purpose. The Flow program expects the failure and checks the shrunk input: deposit 1, lock, withdraw 1.

## effects

Blood: "save_note uses a clock and a file system."

<p class="echo-count">blood 26 lines · flow 216, with three sets of handlers</p>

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
effect Fs {
    write(path: string, body: string) -> i32,
    write_atomic(path: string, body: string) -> i32,
    read_text(path: string) -> string,
}

effect Clock {
    now() -> u64,
}

struct Saved { ok: bool, ts: u64, err: i32 }

function save_note(path: string, body: string) -> Saved with Fs, Clock {
    let ts: u64 = Clock.now()
    let err: i32 = Fs.write_atomic(path, body)
    if err != IO_OK {
        return Saved { ok: false, ts: 0, err: err }
    }
    return Saved { ok: true, ts: ts, err: IO_OK }
}
```

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/notes.flow"
    # "save a note"
    fs_reset()
    handle Fs, Clock with MemFs, FixedClock {
        let s: Saved = save_note("/a.txt", "hi")
        if !s.ok or s.ts != 0 { fail = 1 }
        if strcmp(Fs.read_text("/a.txt"), "hi") != 0 { fail = 2 }
    }
    if fail != 0 { return fail }

    # "a failed save keeps the original note"
    fs_reset()
    handle Fs, Clock with SimFs, FixedClock {
        if Fs.write("/note", "first") != IO_OK { fail = 3 }
        disk_faults(2, 0 - 1)      # the write of "first" was number 1
        let saved: Saved = save_note("/note", "second")
        if saved.ok or saved.err != IO_ERROR { fail = 4 }
        if strcmp(Fs.read_text("/note"), "first") != 0 { fail = 5 }
        if fs_find("/note.tmp") >= 0 { fail = 6 }
```

</div>
</div>

Blood's `needs { Fs, Clock }` is Flow's `with Fs, Clock`. `provide` is `handle ... with ...`. Blood's `fails { IoError }` has no Flow form yet, so `save_note` returns a status. The simulated disk is a handler that fails the write it is told to fail.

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

The program ports directly. Flow has no cache of that kind, so every build checks the whole file.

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

<p class="echo-count">blood 7 lines · flow 24</p>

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

# The same function over byte views.
function longer_bytes(x: span<u8>, y: span<u8>) -> span<u8> {
    if x.len >= y.len {
        return x
    }
    return y
}

function main() -> i32 {
    # "the result borrows either input"
    if strcmp(longer("orbit", "sun"), "orbit") != 0 { return 1 }
    if strcmp(longer("sun", "orbit"), "orbit") != 0 { return 2 }

    # The result is the input itself, with the same address.
    let name: string = "orbit"
    let best: string = longer(name, "sun")
    if (best as ptr<u8>) != (name as ptr<u8>) { return 3 }
    if strlen(best) != 5 { return 4 }
```

</div>
</div>

Blood proves the view cannot outlive what it borrows, and rejects a move of the borrowed value while the view is alive. Flow returns the same view and makes no such proof.

## concurrency

Blood: "run tasks together, or race them and cancel the rest."

<p class="echo-count">blood 241 lines · flow 213, and a 155-line runner</p>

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

This is the widest gap. Blood has `all { }`, `race { }`, `race_ok { }` and `scope { fork { } }` as blocks over real tasks. Flow has no such blocks. The port gives the four rules to a runner on a virtual clock (`support/tasks.flow`), and a fetch is a plan the runner executes. The two services are Flow effects. All four of Blood's timelines are asserted to the millisecond: 26, 20, 34 and 56 ms.

## zero unsafe

Blood: "safe code can load 32 bytes at once."

<p class="echo-count">blood 16 lines · flow 37</p>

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
function block_has(data: span<u8>, pos: i32, b: u8) -> bool {
    let mut hit: i32 = 0
    for i in 0 to 32 {
        hit = hit | (if data[pos + i] == b { 1 } else { 0 })
    }
    return hit != 0
}

function has_byte(data: span<u8>, b: u8) -> bool {
    let mut pos: i32 = 0
    while pos + 32 <= data.len {
        if block_has(data, pos, b) {
            return true
        }
        pos = pos + 32
    }
    while pos < data.len {
        if data[pos] == b {
            return true
        }
        pos = pos + 1
    }
    return false
}
```

</div>
</div>

Blood has a vector type, `std.simd.u8x32`. Flow has none in safe code today. The Flow loop folds 32 comparisons into one value, the C backend marks the loop for vectorization, and clang emits vector compares (`cmeq.16b` on arm64).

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
| `@derive(...)` writes code from a struct at compile time | Written by hand |
| `type Month = u8 where ...`, checked at compile time | `distinct type` and a checked constructor |
| Enums with payloads, generic `Option<T>` | A tag enum beside a payload field |
| `all`, `race`, `race_ok`, `scope` blocks with cancellation | A library on a virtual clock |
| `layer` handlers with fields and parameters | `capability` with state in module statics |
| `fails { E }` with `?` and `try`/`catch` | A returned status |
| Property tests and shrinking in the test runner | A library |
| `std.simd` vector types | Loops the C backend marks for vectorization |
| A lifetime check on returned views | The view is returned unchecked |
| Incremental checking | Every build checks the whole file |

Each row is tracked in [#2199](https://github.com/flooooooooooow/flow/issues/2199).

## when blood is the better choice

Choose Blood today for code that leans on derive, sum types or structured
concurrency blocks. Those are in its language and its examples are shorter
for it. Blood is in early pre-alpha, and its site says there is no backward
compatibility before 1.0.

Choose Flow for systems that evolve in time (dynamics, control, DSP, fields),
for effect handlers over a C-compatible core, and for the MLIR and GPU
targets.
