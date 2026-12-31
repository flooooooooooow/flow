# Blood's examples in Flow

[Blood](https://blood-lang.org/) publishes eleven checked examples. This
directory ports each of them to Flow, then adds seven programs that go
further.

[Flow vs Blood](../../docs/comparisons/blood.md) shows each one beside its
Blood source.

Every program here is a test. `main` returns 0 when all its checks hold and
the number of the first failed check otherwise. The checks are the
assertions of the Blood test, with the same values. `airlock.flow`, `vault.flow` and
`vault_proved.flow` have no `main`: they are `test` blocks, and `flow test`
runs them.

## Running

Run `./flow tool blood_compare` to list complete file lengths, check the generated page and run the Flow ports. The command checks local examples. It does not time Blood.

```
flow test --project examples/blood/airlock.flow
flow run examples/blood/orbit.flow -- -n 3 --rings
flow test --project examples/blood/vault.flow
flow test --project examples/blood/vault_proved.flow
flow tool tests/scripts/blood_examples.flow
```

The last command runs every program in strict mode and compares its output
with its `.expected` file. It runs those three files with `flow test`,
which checks each failing test against the `.expected` file named for it.

## The page

[`page/`](page/) is Blood's home page, ported to Flow and turned blue. Each
section has a tab. Pull it and Blood's page turns back to show the Flow
version. `art/` draws the pictures, `src/` holds the programs the cards
print, and `build.flow` writes the page to `site/vs-blood/`. The models behind
the live pictures are in `src/` too: the code on the card is the code that
runs.

```
flow tool examples/blood/page/build.flow
```

It needs `emcc`. With `--check` it needs only a C compiler, and fails when
`site/vs-blood/` is out of date.

## The eleven ports

| Blood example | Flow port | What it shows |
| --- | --- | --- |
| [orbit](https://blood-lang.org/orbit.blood.txt) | `orbit.flow` | A complete command-line program. Stdio is an effect, so the test captures the output. |
| [derive-cli](https://blood-lang.org/derive-cli.blood.txt) | `derive_cli.flow` | Short, long and omitted options, and a usage error as a status. |
| [derive-json](https://blood-lang.org/derive-json.blood.txt) | `derive_json.flow` | Encode with a renamed field and an `Option` field that is `None`, then decode it back. |
| [derive-soa](https://blood-lang.org/derive-soa.blood.txt) | `derive_soa.flow` | One column for each field. Row order is kept. |
| [derive-http](https://blood-lang.org/derive-http.blood.txt) | `derive_http.flow` | A route's URL builder. A name stays in one path segment. |
| [examples](https://blood-lang.org/examples.blood.txt), effects | `notes.flow` | `save_note` runs in memory and on a disk that fails on request. |
| [examples](https://blood-lang.org/examples.blood.txt), SIMD | `simd.flow` | `has_byte` reads 32 bytes for each test. |
| [examples](https://blood-lang.org/examples.blood.txt), borrowing | `views.flow` | `longer` returns one of its inputs with no copy. |
| [concurrency](https://blood-lang.org/concurrency.blood.txt) | `concurrency.flow` | `all`, `race`, `race_ok` and a bounded scope. Every time in Blood's four tests is asserted, to the millisecond. |
| [incremental](https://blood-lang.org/incremental.blood.txt) | `order.flow` | The order program and its three tests. |
| [refinements](https://blood-lang.org/refinements.blood.txt) | `refinements.flow` | A month in one byte, checked on the way in. |
| [shrinking](https://blood-lang.org/shrinking.blood.txt) | `vault.flow` | A property in a `test` block. `flow test` finds the vault bug and shrinks the input to deposit 1, lock, withdraw 1. |
| [airlock](https://blood-lang.org/airlock.blood.txt) | `airlock.flow` | A `reach` test proves both doors are never open, and a second one fails with the 4-step path when the interlock is removed. |

Blood's `examples` file holds three programs. They are three files here.

## Seven more

| Program | What it adds |
| --- | --- |
| `vault_proved.flow` | The vault in two `reach` tests. The search needs no seed. It prints the same 3-step failure, then proves the fixed vault over every reachable state. |
| `mirror_outages.flow` | The four concurrency rules against all sixteen ways four mirrors can be down. 64 runs, each checked against what the rule promises. |
| `note_crashes.flow` | A disk fault at every operation of a save. The atomic save keeps the old note at all six. The in-place save tears it at four of five. |
| `kepler.flow` | The `orbit` command line over a `flow` block. Each moon runs until it comes round, and the measured periods obey Kepler's third law. |
| `airlock_pressure.flow` | The airlock with chamber pressure as a `flow` and an `always` rule. A controller that waits on a timer opens the outer door onto 9.19 kPa, and the check catches it. |
| `derive_function.flow` | A derive that runs at compile time. `Wire` adds up field sizes into offset constants, honours `@attr(align: 4)`, and stops the build on a field with no fixed size. |
| `derive_your_own.flow` | Four derives written in the program as templates: a CSV header and row, field by field equality, the names of the fields that differ, and the sum of the integer fields. Two structs use them. |

## Library modules

These started here and now live in the standard library.

| Module | Use |
| --- | --- |
| `lib/stdlib/sys.flow` | The `Fs`, `Clock` and `Stdio` effects, with handlers for memory, for a disk that fails on request, for captured output, and for the real machine. |
| `lib/stdlib/modelcheck.flow` | Breadth-first search over a model's states. Returns a proof, or the shortest path to a broken state. |
| `lib/stdlib/proptest.flow` | A tape of random choices, a runner, and a shrinker that drops and lowers choices while the property still fails. |
| `lib/stdlib/tasks.flow` | Tasks on a virtual clock under four rules, with cancellation and cleanup. |
| `lib/stdlib/simd.flow` | `U8x32`, a block of 32 bytes: load, splat, compare, any, count, first. |

## What Flow derives

`@derive(Json)`, `@derive(SoA)`, `@derive(Cli)` and `@derive(Url)` write the
encoder, the columns, the option parser and the URL builder from a struct.
The four derive ports use them. `@derive(Draw, Show)` writes the random generator
and the printer for the vault's `Action`.

## What Blood's compiler does that Flow's does not yet

The ports run. Some are longer than the Blood source, because Blood has the
feature in the language and Flow has it as a library or a written-out
function. The list is tracked in
[#2199](https://github.com/flooooooooooow/flow/issues/2199), and the design
questions are in [Questions.md](../../docs/project/Questions.md).

| Blood | In the port |
| --- | --- |
| `@derive(http.Api)` on a `service` | `@derive(Url)` on a struct that holds the path fields |
| `type Month = u8 where ...` rejects `quarter(13)` at compile time | The same declaration, and the same rejection. A plain `u8` becomes a `Month` through `let m: Month = n else { }`, where Blood narrows it inside an `if`. `Option<Month>` is not one byte |
| `Option<T>`, `let .Some(d) = ... else` | `enum Option<T> { None, Some(T) }` declared in the file, and `let Option.Some(d) = ... else { }`. The standard library has no generic `Option` yet |
| `all { }`, `race { }`, `race_ok { }`, `scope { fork { } }` | `all { }`, `race { }`, `race_ok { }` and `scope(n) { }`. A task is a call with any arguments, and runs on its own fiber on a virtual or a real clock |
| `layer` with fields and parameters | A `capability` with its state in module statics |
| `fails { IoError }` with `?` | `enum Result<T, E>` declared in the file. `?` reads an `Ok` and returns an `Err`. An effect row has no `fails` clause |
| `test "..." (seed, random)` with shrinking | `prop_check` from `lib/stdlib/proptest.flow`, with `@derive(Draw, Show)` on the enum |
| `std.simd.u8x32` | `U8x32` from `lib/stdlib/simd.flow`: fixed 32-byte loops that clang compiles to vector compares. Blood's is a vector type in the language |
| `-> view str` with a lifetime check | The view is returned. In strict mode a `span` of a local cannot leave its function, through calls in the same module. A `string` is unchecked |

Blood's home page also shows a drum machine on its UI library and a fluid
simulation in WebAssembly. Their source is unpublished, so they have no
port here.

## Reading the SIMD claim

```
flow compile examples/blood/simd.flow
cc -O2 -S -o simd.s build/simd.c
grep cmeq simd.s        # arm64; on x86-64 look for pcmpeqb
```

On arm64 `has_byte` compares each 32-byte block with two `cmeq.16b`.
