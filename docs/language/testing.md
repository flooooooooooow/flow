# Testing Flow projects

Flow has a first-class project test command:

```bash
flow test
```

The default convention is simple: place `.flow` tests under `tests/` and write named `test` blocks using the language's existing `expect` assertion form.

```flow
test "addition is exact" {
    expect 20 + 22 == 42
}

test "state update is deterministic" {
    let mut x: i32 = 3
    x = x * 4
    expect x == 12
}
```

A passing `expect` is silent. A failing `expect` aborts the isolated test case and `flow test` reports that named case as failed.

## Why tests are language constructs

Testing should use the same types, module system, compiler, runtime and effects as the code under test. `test "name" { ... }` is therefore ordinary Flow syntax rather than a macro package or a Python testing DSL.

The CLI is responsible only for discovery, isolation, compilation, execution and reporting. Test bodies remain Flow.

This separation also means a domain package such as `flow-audio` can build rich test helpers without inventing another runner.

## Discovery

From a Flow project, `flow test` finds the nearest `flow.toml` and searches:

```text
tests/
```

recursively by default. Files beginning with `_` are treated as helper modules rather than runnable test files. Build/package/WIP directories are ignored.

Override the roots in the manifest:

```toml
[test]
paths = ["tests", "conformance"]
backend = "c"
timeout = 30
```

Or pass paths directly:

```bash
flow test tests/dsp.flow
flow test tests/lang tests/cgen
```

A test file may contain any number of named test blocks. Each block is compiled and executed as an isolated case, so one abort or crash does not hide the identity of another case.

## Compatibility with executable tests

Existing Flow test programs remain valid:

```flow
function main() -> i32 {
    if 6 * 7 != 42 {
        return 1
    }
    return 0
}
```

A `.flow` file with no named test blocks but with `main()` is treated as one compatibility test. Exit code zero passes unless a sibling `.exitcode` says otherwise.

This keeps the existing `tests/lang` / runtime-test corpus usable while projects migrate toward named tests.

## Listing and filtering

```bash
flow test --list
flow test --filter delay
flow test -f 'tests/filter*'
```

Case IDs have the form:

```text
tests/delay.flow::integer delay is exact
```

A filter without glob metacharacters is a case-insensitive substring match. A filter containing `*`, `?` or `[` uses glob matching.

## Skipping a test

`@skip` with a reason marks a test that a normal run leaves out:

```flow
function arm_angle() -> i32 {
    return 90
}

@skip("needs the robot on the bench")
test "the arm reaches 90 degrees" {
    expect arm_angle() == 90
}
```

The run prints `skipped: needs the robot on the bench` and counts it. A
skipped test runs when it is asked for by its full name, and `--skipped` runs
all of them:

```bash
flow test --filter 'the arm reaches 90 degrees'
flow test --skipped
```

The mark is for a named test. A program with `main()` has none.

## Several files at once, several machines

```bash
flow test --jobs 4
flow test -j 0
flow test --shard 1/3
```

`--jobs` sets how many files are compiled and tested at the same time. The
default is 1, and 0 means one for each core. The report has the same order as
a run with one job. `jobs = 4` under `[test]` in `flow.toml` sets the
default for a project. Tests that share a file on disk or a port need one job.

`--shard K/N` runs part `K` of `N`. The files that hold a selected test are
dealt out in turn, so the parts depend only on the options and the files, and
together they are the whole set. A file is never split. A part with no file
passes.

## Backends

The normal project default is the portable C backend:

```bash
flow test
flow test --backend=c
```

Run the same semantic tests through MLIR:

```bash
flow test --backend=mlir
```

Or qualify both:

```bash
flow test --backend=all
```

`--backend=all` deliberately duplicates each case across backends. A backend mismatch is therefore visible as an ordinary test failure rather than being hidden by a special parity harness.

## Sanitizers and safety profiles

Test compilation accepts the same native safety options as normal Flow compilation:

```bash
flow test --sanitize=ub
flow test --sanitize=asan
flow test --sanitize=ub,asan
flow test --profile=safety
```

## Strict type checking

A type error fails the test, as it stops `flow run` and `flow compile`. With
`FLOWC_LENIENT=1` it is a warning and the test runs. `--strict` wins over that
variable.

```bash
flow test --strict
```

You can also select the compiler host while the self-hosted compiler is converging:

```bash
flow test --host=flowc
flow test --host=python
flow test --host=auto
```

The runner does not reimplement compilation. It invokes the same internal driver used by `flow compile` and executes that binary directly.

## Golden output and expected failures

Program-style tests support sibling files:

```text
tests/parser.flow
tests/parser.expected
tests/parser.expected-stderr
tests/parser.exitcode
```

`.expected` is exact stdout.

`.expected-stderr` is exact stderr.

`.exitcode` contains the expected integer process exit code; the default is `0`.

For a named test, use its stable slug. `flow test --list` shows the test names; slugs are lower-case words joined by `_`:

```flow
function delay_ok(samples: i32) -> bool {
    return samples > 0
}

test "rejects a zero-delay cycle" {
    expect delay_ok(0) == false
}
```

may use:

```text
tests/graph.rejects_a_zero_delay_cycle.expected
tests/graph.rejects_a_zero_delay_cycle.expected-stderr
tests/graph.rejects_a_zero_delay_cycle.exitcode
```

Most named tests should use `expect` rather than goldens. Goldens are intended for observable protocol/diagnostic/output contracts.

## The four kinds

There is one `test` keyword. The kind of a test is how its parameters get
their values.

| Header | Kind | Runs the body |
|---|---|---|
| `test "n"` | example | once |
| `test "n" (some x: T)` | some | on values drawn at random, shrunk on failure |
| `test "n" (every x: T)` | every | on each value of a finite type |
| `test "n" (reach s: State from INIT, by a: Action -> EXPR)` | reach | on each state the model can get to |

A finite type is `bool`, an enum with no payload, an integer refinement with
a bounded range, or a struct whose fields are finite types. The compiler
numbers its values, so a test writes no `encode` or `decode`.

```flow
type Month = u8 where self >= 1 and self <= 12

function quarter(m: Month) -> u8 {
    return ((m as u8) - 1) / 3 + 1
}

test "every month has a quarter" (every m: Month) {
    expect quarter(m) >= 1 and quarter(m) <= 4
}

test "a quarter is three months" (some m: Month, some n: Month) {
    expect (m as u8) != (n as u8) or quarter(m) == quarter(n)
}
```

`every` with several parameters runs their product, the last parameter
turning fastest. A failure names the values:

```text
every failed:
  m = 7
  expect failed (line 19)
```

`some` takes a finite type or an integer. A failing case shrinks toward the
first value of a type and toward zero for an integer.

`reach` starts at the state after `from` and applies the expression after
`->` for each value of the action type. The expression has the state type, or
`Option<State>`, where `Option.None` means the action is refused.

```flow
import std.sum

enum Door { Shut, Open }
struct State { inner: Door, outer: Door }
enum Action { Inner, Outer }

function next(s: State, a: Action) -> Option<State> {
    let mut t: State = s
    if a == Action.Inner {
        if s.inner == Door.Shut and s.outer == Door.Open { return Option.None }
        t.inner = Door.Open
        if s.inner == Door.Open { t.inner = Door.Shut }
    } else {
        if s.outer == Door.Shut and s.inner == Door.Open { return Option.None }
        t.outer = Door.Open
        if s.outer == Door.Open { t.outer = Door.Shut }
    }
    return Option.Some(t)
}

function shut() -> State {
    return State { inner: Door.Shut, outer: Door.Shut }
}

test "both doors are never open"
    (reach s: State from shut(), by a: Action -> next(s, a)) {
    expect !(s.inner == Door.Open and s.outer == Door.Open)
}
```

A pass is a proof and prints its size, `reach proved: 3 states, 4
transitions`. A failure prints the shortest run of actions from the start,
each by name, and the state it reaches.

`flow test --list` shows the kind of each test, and `--kind` selects one:

```bash
flow test --list
flow test --kind reach
```

A finite type is declared in the file of the test. One type has at most
1048576 values, and `every` runs at most 1048576 cases. A type that is not
finite is a compile error that names the parameter or the field.

A test that is expected to fail has no form of its own. It takes the sibling
`.exitcode` and `.expected` files of a named test, which pin the printed
trace.

## Properties

A test block that takes a tape is a property. The runner calls it on many
random tapes, and the block draws its input from the tape:

```flow
import std.proptest { Tape, tape_pick, prop_note }

function add(a: i32, b: i32) -> i32 {
    return a + b
}

test "addition commutes" (random: ptr<Tape>) {
    let a: i32 = tape_pick(random, 1000) as i32
    let b: i32 = tape_pick(random, 1000) as i32
    prop_note(random, "a = " + a + ", b = " + b)
    expect add(a, b) == add(b, a)
}
```

`tape_pick(random, n)` is a choice in `[0, n)`. `tape_bits`, `tape_int` and
`tape_bool` draw other shapes, and `@derive(Draw)` on a struct or an enum
writes `Name_draw(random)`.

When an `expect` fails, the runner shrinks the tape. It drops choices and
lowers values, replays the block after each edit, and keeps every edit that
still fails. It then replays the smallest failing tape once more. During
that last replay `prop_note` prints, so the report shows the input that
breaks the property:

```text
test tests/vault.flow::a locked balance never decreases ... FAILED (run, 0.625s)
  exit code 1, expected 0
  stdout:
    property failed: case 20, seed 42, shrunk in 30 steps
      choices: 3 0 1 2 1 1
      Deposit(1)
      Lock
      Withdraw(1)
      expect failed (line 35)
```

`prop_note` is silent on every other run of the block.

A property runs 1,000 cases from seed 42, so two runs of `flow test` try the
same inputs. `--seed` and `--cases` change both:

```bash
flow test --seed 7 --cases 100000 tests/vault.flow
```

A failing property prints its seed, so `--seed` with that number runs the
same cases again. `FLOW_TEST_SEED` and `FLOW_TEST_CASES` set the same two
values, and an option wins over its variable.

There are two limits. The parameter is one `name: ptr<Tape>`. An `expect` is
shrunk only when it is a statement of the block: one inside a helper function
ends the process as it does in a plain test, and the failure is reported
without a shrunk input. The same holds for `every` and `reach`.

A property that is expected to fail, such as a demonstration of a known bug,
takes the same sibling `.exitcode` and `.expected` files as any named test.
[`examples/blood/vault.flow`](../../examples/blood/vault.flow) is one.

## Timeouts and failure control

```bash
flow test --timeout=10
flow test --fail-fast
flow test -v
```

The timeout applies independently to compilation and execution of each case. `-v` prints output even for passing tests. Generated isolation wrappers are removed automatically; `--keep` retains them for debugging.

## Project vs compiler-repository tests

The Flow compiler repository historically used `flow test` for its own broad transpile/clang tier sweep. That maintenance workflow remains available:

```bash
flow test --compiler
```

When invoked from the Flow repository root, `flow test` keeps that historical behavior by default. To exercise project-test semantics on the Flow repository itself:

```bash
flow test --project tests/project_testing
```

All other Flow projects get the project test runner from plain `flow test`.

## Test design guidance

Prefer small named semantic properties over large scenario scripts:

```flow
function gain_at(frame: i32, change_frame: i32) -> f32 {
    if frame < change_frame {
        return 1.0
    }
    return 0.5
}

function feedback_ok(delay: i32) -> bool {
    return delay > 0
}

function roundtrip(state: i32) -> i32 {
    return (state * 3) / 3
}

test "automation changes exactly at its frame" {
    expect gain_at(99, 100) == 1.0
    expect gain_at(100, 100) == 0.5
}

test "feedback without positive delay is rejected" {
    expect feedback_ok(0) == false
}

test "state roundtrip is deterministic" {
    expect roundtrip(41) == roundtrip(41)
    expect roundtrip(41) == 41
}
```

Use executable compatibility tests when the thing being tested is inherently process-level. Use goldens only when exact text or bytes are the public contract.

For numerical systems, an `expect` should encode a meaningful tolerance or invariant rather than merely checking that a number exists. Domain libraries are encouraged to provide richer helpers such as approximate equality, spectra/error bounds, property generators and deterministic fixtures.

## What comes next

The runner intentionally starts with a small durable semantic core. Natural extensions include:

- package-provided test fixtures and setup/teardown;
- `--seed` and `--cases` options beside the two environment variables for properties;
- benchmark cases separated from pass/fail tests;
- structured numerical/audio/image golden artifacts;
- test metadata such as `@slow` or required capabilities;
- compiler-native test enumeration so the temporary source-isolation transform can disappear;
- parallel execution once compiler/build artifact isolation is fully namespaced.

Those additions should extend `flow test` instead of creating competing test commands.
