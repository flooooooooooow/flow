# Deploy partitions: target facts, grammar and checker

Status: decisions recorded, slices 1 to 3 and the first C and MLIR lowering
shipped. The 3.0 `deploy` surface
was accepted on 2026-12-13
([record](../project/Questions.md#2026-12-13-flow-30-candidate-surfaces-accept-the-recommended-set)),
and the owner answered the four choices this design needed on 2026-12-14 by
accepting every recommendation
([record](../project/Questions.md#2026-12-13-deploy-partition-grammar-and-target-tables)).
The target table and `./flow tool targets` shipped in #1975, and flowc parses
the grammar below since slice 2. The checker holds a partition to the table
and to its members. The MLIR emitter puts the partition names on each
member's `func.func`, and the C emitter accepts the block and marks each
member function. The JS emitter still refuses it with `unsupported in
Stage-A: deploy partition`.

Related: [Flow 3.0 preparation](../project/roadmap-3.0.md#decision-packet-2026-12-13),
[safety profiles](../language/safety-profiles.md),
[the hardware example](../../examples/hardware/blink.flow) and the
[orchestration record](../project/Questions.md#2026-10-07-flow-30-structural-orchestration-algebra-syntax-or-library).

## The contract a partition carries

A partition says that one group of functions runs on one target with one set
of facts. Today the same promise is spread across four places:

| Part of the promise | Today |
|---|---|
| Which target | a flag on the build command |
| Which precision | a type the author picks, checked per expression |
| Which memory | `@rt_safe`, `@lifetime(callback)`, a review checklist |
| Which safety profile | `--profile` or, after 2026-12-13, `[build] profile` in `flow.toml` |

Each part is checkable on its own. None of them is checkable as one thing,
because no construct owns all four. A partition is that construct.

## Why the target facts come first

A checker can hold a partition to its promise only if it knows what the
target can do. `heap none` is enforceable when the target has no allocator;
`precision f32` is enforceable when the target has no f64 unit; `threads 1`
is enforceable when the target has no atomics. Today those facts live inside
the C and MLIR backends, in flags and attribute strings, where a type checker
cannot read them.

The first slice is therefore a table of facts, one file per target, read by
`./flow tool targets` and later by both backends. A grammar written before
the table would produce a block that parses and proves nothing, which is the
failure the 3.0 design rule in the
[tracker](../project/flow-3-0-feature-request-tracker.md) exists to prevent.

### The table

One TOML file per target, in `compiler/targets/`. A package may ship its own
board files in a `targets/` directory at its root, and a name in the package
wins over the built-in one: `./flow` sets `FLOW_TARGETS_DIR` to that directory
and the checker reads it instead.

```toml
name = "cortex-m4"
triple = "thumbv7em-none-eabihf"
pointer_bits = 32
floats = ["f32"]
heap = "none"                 # "none", "arena" or "free"
stack_bytes = 8192
threads = 1
atomics = "none"              # "none", "32" or "64"
simd = "none"                 # "none", "neon", "sse2", "avx2" or "wasm128"
clock = "monotonic"           # "monotonic", "wall" or "none"
static_bytes = 262144
profiles = ["default", "safety", "flight"]
```

Short names stay: `macos-arm64` and `linux-x86_64` are what the CLI already
prints in `flow info`, and a table row maps each one to its clang triple.

`./flow tool targets` lists the names and their key facts, and
`./flow tool targets <name>` prints one entry. An unknown name stops with the
list of known names, so a misspelt target cannot pass as a contract. The
checker and the two backends call the same reader, so there is one source of
facts.

The reader is a repository program (`tools/targets/main.flow`), which keeps
the first slice out of the CLI and its help goldens. A `./flow targets`
alias follows with the checker slice, when a bare command is worth the extra
surface.

## Grammar proposal

One new word, `deploy`. Partitions are named blocks inside it. The word
`partition` carries no meaning of its own, so the language gains one word and
one shape.

`deploy`, `on` and `partition` are contextual words, as `module`, `theorem`
and `handle` are: the parser reads them at the top level, and no identifier is
reserved and no token kind changes. A function named `deploy` still compiles
when it is not followed by `Name on "target" {`.

```flow-future
deploy Pedalboard on "macos-arm64" {
    partition audio {
        profile flight
        precision f32
        heap none
        threads 1
        lifetime callback
    }

    partition ui {
        profile default
        heap free
    }
}
```

Rules:

- A function joins a partition through `@in(audio)` or by being listed in the
  partition body. `@in` is the smaller of the two and is the first slice. An
  attribute name is its own namespace, so `@in` works even though `in` is a
  keyword in expressions.
- A function belongs to at most one partition. A second membership is an
  error.
- A partition with no functions is an error, so a typo in a partition name
  cannot pass as a contract.
- A partition with no `profile` inherits `[build] profile`. A partition may
  name a stricter profile. It cannot name a weaker one, because a weaker
  partition would drop the certified checks the package declared.
- An unknown key in a partition body is an error. That is how a misspelt
  `precision` stays visible.
- `on "name"` must match a table entry. An unknown target is an error that
  lists the known names.

Unchanged: `>>` and the other operators keep their one meaning, for the
reason the orchestration record gives. No partition syntax reuses an
operator symbol.

## The checker

Given a target table entry, the checker holds each function in a partition to
these rules:

| Fact in the table | Rule |
|---|---|
| `pointer_bits` | Reject a pointer type wider than the target's; report the partition, function and span |
| `floats` | Reject `f64` values and calls on an `f32`-only target |
| `heap` | `none` rejects allocation anywhere in the call graph, as `flight` does today; `arena` allows only the declared arena |
| `threads`, `atomics` | Reject `std.concurrent` use on a single-thread or atomics-free target |
| `profiles` | Reject a partition profile the target cannot certify |
| `clock` | Reject `every` and timer use when the target has no clock |

Each rule reuses a check that exists for the safety profiles. The new part is
the scope: the check runs over a partition, against a table entry, in one
message.

## The structural checker (shipped)

`compiler/src/deploy.flow` runs from the driver before the type checker and
holds a block to four promises:

- `on "name"` matches a file in the table;
- every key is one the language defines, so a misspelt `precision` stays
  visible;
- `profile` names a profile the compiler knows, and is not weaker than
  `FLOW_PROFILE`;
- every partition has at least one `@in` function, and no function joins two
  partitions.

Each function that joins a partition is then walked against the same facts:
a declared `f64` type needs an f64 unit, and a call to `malloc`, `calloc`,
`realloc` or `free` needs a heap. The walk covers the function's parameters,
return type and body. A call whose name starts with `flow_thread_` needs a
second thread, and one that starts with `flow_atomic_` or `__atomic_` needs
atomics; those are the runtime names the stdlib wraps. An f64 that arrives by
inference stays open.

The same module reads the entry's facts and holds the keys to them:
`precision f64` needs an f64 unit, `heap free` needs a free heap and `heap
arena` any heap, `threads N` may not exceed the target's, `atomics 32` and
`atomics 64` need that width, `clock wall` needs a wall clock, `stack_bytes`
may not exceed the target's stack, and a profile the entry does not list is an
error. A fact the entry leaves out counts as none, so it never weakens a rule
silently.

The table is read through `FLOW_TARGETS_DIR` when `./flow` sets it, else
`FLOW_REPO_ROOT/compiler/targets`. A build with no table says so once, because
a missing table must not read as a pass. Two gaps stay open:

- The unknown-target message points at `./flow tool targets` for the list of
  names. Listing the directory inside the compiler needs an `opendir` extern
  that the system `dirent.h` does not fight over; `@cEmbed` is read from the
  root module only, so it cannot hold that helper today.
- A package `targets/` directory is read: `./flow compile` and `./flow run`
  find the nearest `flow.toml` and set `FLOW_TARGETS_DIR` to its `targets/`
  directory when one exists, so a package board wins over the built-in table.
  A bare `flowc` run still reads only the built-in table.

## Lowering

| Backend | Partition becomes |
|---|---|
| C | Shipped: the block writes no C, and each member function carries `/* flow.deploy: Board partition core target cortex-m4 */` above its definition. The split into one translation unit per partition, compiled with that partition's flags, is open (slice 4c) |
| MLIR | One `func` attribute per function carrying the partition and target names, so a later pass can split the module. Shipped: `func.func @f(...) attributes {flow.deploy = "Board", flow.partition = "core", flow.target = "cortex-m4"}` |

The two backends read the same table, so a partition lowers to the same facts
on both. The C build keeps one binary per target, as it does today.

The MLIR attribute needs no `flow` dialect: the MLIR parser keeps an
attribute-dictionary entry it does not know, and the lowering pipeline drops
it on the way to LLVM IR. Checked with `mlir-opt` and `flow mlir-lower` from
LLVM 23. The type checker checks the functions of a `deploy` program and both
lowering emitters accept the block. The C marker is a comment, so the build
still makes one binary per target and passes no per-partition flag yet.

## Slices, in order

| Slice | What ships | Proof |
|---|---|---|
| 1 | Target tables and `./flow tool targets`; both backends read the table. Shipped in #1975 | `tests/scripts/deploy_targets.flow`: lists the table, prints one entry, rejects an unknown name |
| 2 | Grammar and AST; the formatter handles the block through its bracket pass. Preview only. Shipped | `tests/scripts/deploy_grammar.flow`: the block parses, the formatter is stable, and both an unknown body word and a target without quotes stop the parser; `compiler/fixtures/deploy/pedalboard.flow` for `parse_coverage` and `fmt_check` |
| 3 | The structural checks: the target name against the table, the partition keys, the profile names, the manifest floor, the membership. Shipped | `tests/scripts/deploy_check.flow`: 8 checks, one per error |
| 3b | The fact rules on the partition keys: `precision f64` where the target lists only f32, a heap the target does not have, more threads than the target runs, atomics the target lacks, a stack larger than the target's, a profile the target does not certify. Shipped | `tests/scripts/deploy_check.flow`: six fact checks |
| 3c | The facts inside a member function: an `f64` type needs an f64 unit, and a heap call needs a heap. Shipped | `tests/scripts/deploy_check.flow`: three member checks |
| 3d | A thread call needs a second thread and an atomic call needs atomics. Shipped | `tests/scripts/deploy_check.flow`: three thread and atomic checks |
| 3e | An f64 that arrives through inference rather than a declared type, which needs the checker's types | `tests/lang/` program per rule that fails on the old behaviour |
| 4a | MLIR lowering: a member's `func.func` carries `flow.deploy`, `flow.partition` and `flow.target`; the block produces no other output. Shipped | `tests/scripts/deploy_check.flow`: `mlir_attributes`; fixture `compiler/fixtures/mlir/deploy.flow` with its `.mlir` and `.out` goldens |
| 4b | C lowering: the emitter accepts the block, writes no C for it, and marks each member function with its block, partition and target. Shipped | `tests/cgen/deploy_partition.flow` golden; `tests/scripts/deploy_check.flow`: `good_block`, `member_facts_pass_on_wide_target`, `no_table_says_so` |
| 4c | Per-partition translation units: one C file per partition, each compiled with that partition's flags | `tests/cgen` goldens and a `./flow compile` fixture; needs the open decision in [Questions](../project/Questions.md#2026-12-15-per-partition-c-translation-units-and-flags) |

Slice 1 is the only one that changes no language behaviour, and it unblocks
the other three.

## Out of scope for 3.0

- Automatic partitioning: the author names the partitions.
- Per-partition stack sizing. The table gives one stack size per target.
- WCET. Issue #282 still owns it.
- Two targets in one program. That shape belongs to `twin`, deferred to 3.1.

## Owner decisions (recorded 2026-12-14)

The owner accepted all four recommendations, one word each, in
[the 2026-12-13 question](../project/Questions.md#2026-12-13-deploy-partition-grammar-and-target-tables).

| Choice | Decision |
|---|---|
| Keyword or attribute | One keyword, `deploy`, with named partition blocks inside, plus `@in(name)` for membership. |
| Target naming | The short names the CLI prints, mapped to clang triples in the table, so a program and a build log name a target the same way. |
| Where the tables live | `compiler/targets/` for the built-in set, and `targets/` in a package for its own boards, with the package winning on a name clash. |
| Profile interaction | A partition may be stricter than `[build] profile` and may not be weaker, so the manifest stays the floor of the package. |

## Slice 2 implementation (shipped)

The grammar landed as its own pull request: the parser records the block, and
no backend lowers it yet, so the program stops with a clear message instead of
compiling to something unchecked. Slices 3 and 4 follow on the same plan. The
3.0 gate asks for parser, formatter, LSP and both backends per surface, so the
series closes that gate when the lowering lands.

| File | Change |
|---|---|
| `compiler/src/ast.flow` | `AST_DEPLOY: 98`, `AST_PARTITION: 99`, `AST_PARTITION_KEY: 100`; `AST_PARSE_ONLY_LAST` moves to 100 |
| `compiler/src/lexer.flow` | No change: `deploy` is a contextual word, so the lexer keeps it an identifier |
| `compiler/src/parser.flow` | Top level: `deploy NAME on "target" { partition NAME { key value } }` |
| `compiler/src/fmt.flow` | No change: the layout pass indents by bracket and keeps source order, so the block formats as written |
| `compiler/src/sem_check.flow` | Unknown key, unknown target from the table, unknown partition name in `@in`, a partition with no functions, and a second membership |
| Fixtures | `compiler/fixtures/deploy/pedalboard.flow`, which `parse_coverage` and `fmt_check` both read, plus the negative cases inside `tests/scripts/deploy_grammar.flow` |

The C and MLIR backends emit nothing for a `deploy` block in slice 2 and
carry one function attribute per partition member in slice 4.
