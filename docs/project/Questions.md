# Flow Development Questions

This file tracks questions that need human resolution before the AI can proceed.

New questions go in [`questions/`](questions/README.md), one file each. This
page keeps the earlier ones, and its links stay valid. An answer to a question
on this page is still written here.

---

## Open Questions

### 2026-12-31: Effects of the `stdlib/async` helpers (#2479)

**Context:** `async_delay`, `async_spawn`, `async_join`, `async_sleep_ms` and
`async_poll_read` performed `Async` and `AsyncIO` operations and declared no
effect, so no strict program could import `lib/stdlib/async.flow`.

**Options:**
1. Declare `with Async` and `with AsyncIO` on the helpers. This changes a
   public effect contract.
2. Keep them as they are and have importers use permissive effects.

**Answer (owner, 2026-12-31):** option 1. `async_delay`, `async_spawn` and
`async_join` declare `with Async`. `async_sleep_ms` and `async_poll_read`
declare `with AsyncIO`.

**Resolved:** 2026-12-31.

### Model construction and stepping with dot calls

Should Flow add `Model.new()` and `model.step(dt)` as additive spellings for generated flow-model operations?

Answer: pending design review.

### How should byte arithmetic and inferred locals narrow? (#2116)

The operator delegated this decision. Use the existing C behavior: promote
`u8` operands to `i32` when combined with another `u8` or an `i32` literal,
and narrow an inferred `u8` local on assignment. Check both backends over all
256 input values before expanding the verified-program profile.

Rules for mixed signedness, wider operands, overflow, and explicit casts
remain open.

The 2026-12-31 answer below (#2541) replaces the promotion of `u8` to `i32`
and settles wider unsigned operands and unsigned overflow. Mixed signedness
remains open.

### 2026-12-31: What happens when a function writes a const array it was given? (#2642)

**Context:** the C backend passed the `static const` array itself, so a write to
the parameter crashed at `-O0`. The MLIR backend passed a copy.

**Options:**
1. The callee gets its own copy and the constant is unchanged.
2. The checker refuses the call.

**Answer (owner, 2026-12-31):** option 1, as the MLIR backend already does, and
no program that works today may break. The C backend copies only where it finds
a write. A callee that only reads is given the constant, even when it keeps the
pointer. A body it cannot follow, such as a function value, is given the
constant too. A copy the callee writes and keeps is on the heap and is never
freed.

One result changes for programs that ran before. When a callee has a write that
does not run, and it returns the pointer, two calls used to return the same
address. They now return the addresses of two copies.

### 2026-12-31: Type a call by the function it calls (#2636)

**Context:** the checker typed a call by the first candidate that fitted, from
a list that spans every module. Typing it by the function it calls changes
what two kinds of program do in a program of several modules. One that
annotates a result with the type of another overload is now refused. An
unannotated `let` of an overload declared in the calling file now has the
result type of the function it calls, so its arithmetic can differ.

**Decision (owner, 2026-12-31):** approved, for the release after 2.1.0.

Measured after the decision: a bundle build of one file changes in the same
way. A build without the bundle is unchanged.

**Resolved:** 2026-12-31.

### 2027-01-02: An exact overload wins in a one-file build (#2842)

**Context:** a build without the bundle called the first overload that fitted,
so an `i64` argument could be cut to `i32` on C while MLIR kept it.

**Decision:** the owner asked for #2842 to be fixed, which takes the answer
the issue recommended: an exact match wins in a one-file build too. A
conditional, an integer under 32 bits and an operator under 64 bits keep the
first candidate, because the checker's type for them is not the width they are
computed in.

**Resolved:** 2027-01-02.

### 2026-12-31: What does `u16 - 1` mean when it wraps? (#2541)

**Context:** with `let z: u16 = 0`, `z - 1` was 65535 through C when stored
and -1 when compared or printed. MLIR gave other values again.

**Options:**
1. The result stays in the unsigned type and wraps.
2. The operation widens to a signed type and gives -1.

**Answer (owner, 2026-12-31):** option 1. Arithmetic on values of an unsigned
type stays in that type and wraps, for `u8`, `u16`, `u32` and `u64`, and for
`+`, `-`, `*` and every other operator that can leave the range.

**Resolved:** 2026-12-31.

### 2026-12-30: Four kinds of `test` block (#2527)

**Context:** `test "name" { }` runs once and
`test "name" (random: ptr<Tape>) { }` is a property. A proof over every
reachable state needed `stdlib/modelcheck.flow` called by hand, with an
`encode` and a `decode` written for the model's state.

**Decision (owner, 2026-12-30):** one `test` keyword with four kinds, under
the syntax authorization of 2026-12-28 (#2199). The kind is how the
parameters get their values. No parameter list is an example. `some m: T`
draws values at random. `every m: T` runs each value of a finite type.
`reach s: State from INIT, by a: Action -> EXPR` visits every state the model
can reach. A finite type is `bool`, an enum with no payload, an integer
refinement with a bounded range, or a struct of finite types. The compiler
numbers its values. `flow test --list` shows each kind and `--kind` selects
one. `(random: ptr<Tape>)` stays valid. The design and its acceptance are in
[#2527](https://github.com/flooooooooooow/flow/issues/2527).

Settled while building it:

- One test numbers at most 1048576 values of a type, and `every` runs at
  most 1048576 cases. A type past the limit is a compile error. A product of
  parameters past it fails the test with a message.
- A finite type is declared in the file of the test.
- A test that should fail has no form of its own. It is pinned by the
  sibling `.exitcode` and `.expected` files a named test already takes.

**Resolved:** 2026-12-30.

### 2026-12-29: Check reuse on by default (#2377)

**Context:** flowc can keep a record of what the check of each function
wrote and reuse it on the next build. It was opt-in, because nothing tied a
record to the compiler build that wrote it: a new compiler could read an old
compiler's records.

**Options:**
1. The `flow` command passes flowc the hash of `compiler/src` it already
   computes, flowc puts it in every record's key, and `flow` turns reuse on.
2. A schema number in the checker, raised by hand, as the parse cache has.
3. Keep reuse opt-in.

**Decision (owner, 2026-12-29):** option 1. flowc run without a build id
keeps reuse off. `FLOWC_CHECK_REUSE=0` turns it off under `flow`.

**Resolved:** 2026-12-29.

### 2026-12-28: Language features for Blood parity (#2199)

**Context:** `examples/blood/` ports Blood's eleven published examples. They
run, but eight Blood language features are libraries or hand-written code in
the ports. Each one below adds syntax or semantics, so each needs a decision
before work on the compiler starts. The full list, with the file that shows
each gap, is in [#2199](https://github.com/flooooooooooow/flow/issues/2199).

**Decision (owner, 2026-12-28):** build all of them, with syntax where syntax
makes the program shorter. The owner's words: "we want to improve flow so
that there is absolutely NO reason to use blood over flow. make syntax changes
so we can beat blood as well." The recommendation under each item is the
starting design. Item 4 goes straight to block syntax. Each item ships as its
own pull request against #2199, and `docs/comparisons/blood.md` records the
line counts as they fall.

1. **Derive.** Blood's `@derive(std.Json)` runs a function at compile time
   that reads a struct's fields and writes code.
   - Option A: a fixed set of built-in derives (`Json`, `SoA`, `Eq`, `Cli`),
     each a pre-parse expander like the Field DSL.
   - Option B: derives written in Flow, run by the compiler over the type's
     member table (`type_member_table` already exists).
   - Recommended: A first. It needs no compile-time evaluator and each derive
     can ship alone. B waits on a decision about compile-time execution.
   - Done under the owner's decision above: A, with six built-in derives,
     and a narrow form of B that needs no evaluator. `derive Name { }` is a
     template whose text is written after each struct that names it, with
     `$Name`, `$count` and `$each { }` over the fields
     (`compiler/src/derive.flow`). A template picks behaviour by field type
     through overloads, or with `$if(test) { } $else { }` on the field's
     type class, exact type, name or position. A template goes on an enum
     as well: a variant is a field, `$args` writes its pattern's binders,
     and `payload` and `unit` are tests. A field carries `@attr(name,
     name: value)` for templates: `$if(attr name)` tests it and
     `$attr(name)` writes its value. B is built as well:
     `derive function Name(t: Type) -> string { }` is Flow that the
     compiler runs on the type (`compiler/src/derive_fn.flow`). It is a
     walker over the parser's tree for a subset of the language: integers,
     booleans, strings, `let`, `if`, `while`, `for`, calls to other derive
     functions and thirteen built-in functions. It reaches no file, process
     or network, and a run is cut off after 5,000,000 steps, so it adds no
     way for a build to act on the machine. Open for the owner: whether a
     derive function should call ordinary Flow functions, which needs an
     evaluator for the whole language and a decision on what a build may
     touch.
2. **Refinement types.** `type Month = u8 where self >= 1 && self <= 12`.
   - Option A: integer range refinements only. A literal outside the range is
     a type error, `match` exhaustiveness uses the range, and a
     `Month.check(n)` constructor is generated. The match checker already
     computes the contiguous cover of integer patterns.
   - Option B: arbitrary predicates, discharged by the proof layer.
   - Recommended: A.
3. **Enums with payloads, generic `Option<T>` and `Result<T, E>`.** Today an
   enum is a tag and `stdlib/option.flow` has one struct for each element
   type.
   - Recommended: payload variants with `match` binding, lowered to a tagged
     union, and `==` on enum values. This also interacts with the path
     operator decision (#2184).
   - Decided with the implementation: #2184 made `Enum.Variant` the
     integer constant `Enum_Variant`, and that stays. For an enum with no
     payloads the compiler writes the constant as a value of the enum type
     where the expected type is that enum, and compares tags in
     `x == Enum.Variant` when `x` has the enum type. The rule reads the
     expected type, so one file can use both meanings. A first version
     chose per file and was dropped: it broke a file that holds the enum in
     a struct field and passes the constant as an integer.
   - Library home (2026-12-28): the generic `Option<T>` and `Result<T, E>`
     are in a new module, `std.sum`. The names `std.option` and `std.result`
     stay with the older modules, whose structs `Option_i32` and
     `Result_i32` are also the C names of the generic instantiations, so one
     program cannot hold both. Open for the owner: whether the older modules
     are retired in favour of `std.sum`, and whether `std.sum` should then
     take their names.
4. **Structured concurrency blocks.** `all { }`, `race { }`, `race_ok { }`,
   `scope(max_concurrency = n) { fork { } }`, and `defer` that runs when a
   task is cancelled.
   - Option A: keep them a library over the `Async` effect, add a
     deterministic virtual-time handler beside `FiberAsync`, and add
     cancellation to `Async`.
   - Option B: block syntax that lowers to that library.
   - Recommended: A, then B once the library's rules have settled.
     `docs/language/async-effects.md` already says not to add keywords first.
   - Done under the owner's decision above: the library is
     `lib/stdlib/tasks.flow`, with tasks on fibers and a virtual clock, and
     `all { }`, `race { }`, `race_ok { }` and `scope(n) { }` are short for
     its calls (`compiler/src/task_blocks.flow`). The four words are read as
     blocks only where an expression starts and a `{` follows, so they stay
     usable as names. The library does not go through the `Async` effect.
     A task is a call with any arguments, built as a closure with no
     parameters, and `tasks_real_time(true)` runs the same rules on the
     wall clock.
     A block gives its tasks' values to typed names, `let (a: T, b: U) =
     all { f(), g() }`, with one name for the winner of a race.
     Open for the owner: whether `Async` should carry cancellation so the
     two meet.
5. **Handlers with state and parameters.** Blood's
   `layer Trace.Recorder(t0: u64): Trace { let starts = ... }`. A Flow
   `capability` has no fields, and `async-effects.md` lists stateful handlers
   as deferred.
   - Recommended: fields and constructor parameters on `capability`, with the
     instance bound by `handle E with Cap(args)`.
   - Built as recommended: `capability Cap(params) { state f: T = v }`,
     functions use `self.f`, and `handle E with Cap(args)` gives the body
     fresh state and puts the old state back when it ends. The state is in
     thread statics and a field is a number, a bool, a string or a pointer.
     Open for the owner: struct and array fields, and whether a handler
     instance should be a value that can be passed around.
6. **Typed failure rows.** `fails { IoError }` with `?` and `try`/`catch`.
   - Recommended: decide after item 3, since `?` is sugar over `Result`.
7. **Property tests in `flow test`.** `test "name" (seed: u64, random: Tape)`
   with shrinking.
   - Recommended: move `examples/blood/support/proptest.flow` into the
     standard library first, which needs no decision. Add the parameter form
     to `test` blocks afterwards.
8. **A lifetime check on returned views.** Blood rejects a move of a value
   while a view of it is alive.
   - Recommended: defer. Region inference covers local cases today, and a
     borrow check is a large change to the ownership rules.
   - Done under the owner's decision above, without a borrow check: strict
     mode refuses a span, a pointer or a string into a local that leaves
     through a return, through a call that returns its argument, or
     through a store into what a parameter points to, a global or a
     returned struct. The store rule follows the 2026-10-10 decision
     below, applied to every function. A store made by a callee counts:
     each function records which parameter it stores in what another
     points to, and a call that hands over a local's address is judged by
     that record. The address is followed through a local array and
     through a local pointer to the heap, and through a pointer read out
     of memory to the variable it was read from. A call through a function
     value is assumed to return any argument and to store any argument in
     what another points to. A callee that reads a pointer out of one
     argument's memory and stores it in another's is recorded the same
     way, for the argument as a whole and with no record for each field.
     Open: a call into C, which is trusted.
9. **Property tests in the test runner.** Blood writes
   `test "name" (seed: u64, mut random: std.Tape) { ... }` and its runner
   shrinks a failing input.
   - Built: `test "name" (random: ptr<Tape>) { ... }` in `flow test`. The
     runner rewrites the block into a function over the tape, turns each
     `expect` that starts a line into a recorded failure, and hands the
     function to `prop_run` in `lib/stdlib/proptest.flow`. The seed and the
     case count come from `--seed` and `--cases`, or `FLOW_TEST_SEED` and
     `FLOW_TEST_CASES`. Both
     compilers skip the block when the file is compiled directly.

**Answer:** decided by the owner on 2026-12-28. See the decision above.

### 2026-12-29: Layout, vector types and check reuse for Blood parity (#2199)

**Context:** three rows of `docs/comparisons/blood.md` still favour Blood.
The owner's decision of 2026-12-28 covers new syntax. Each row below changes
a layout rule or what the checker may skip, which that decision does not
name, so each waits for an answer here.

1. **An `Option<Month>` of one byte.** `enum Option<T> { None, Some(T) }` is
   expanded before parsing into a struct with a tag, a slot for the value
   and a flag (`compiler/src/enum_payload.flow`). A refinement type is
   expanded the same way (`compiler/src/refine.flow`), and that pass knows
   which values of the base type the predicate leaves out.
   - Option A: a niche. When an enum has one empty variant and one variant
     whose value is a refinement type with a spare base value, store the
     empty variant as that spare value. The tag and the value become
     computed fields, so the C emitter and the MLIR emitter both change
     how they read and write them.
   - Option B: bit fields. Give each field of the generated struct the
     width its range needs (one bit for the tag, four for a Month). The C
     emitter can use C bit fields. The MLIR emitter needs shifts and masks.
     The address of such a field cannot be taken.
   - Option C: leave the layout alone and say so on the page.
   - Recommended: A, with the rule limited to two-variant enums over an 8
     or 16 bit refinement type, and `sizeof` checked on both backends.
   - A is built, under the owner's approval of 2026-12-29 for the Blood
     rows. `refine.flow` writes the unused value as `<Type>__niche`, and
     both emitters store the enum as its slot and compute `tag` and
     `is_ok`. `tests/lang/test_option_niche.flow` checks the sizes and the
     behaviour on C and MLIR.
2. **Vector types in the language.** `U8x32` is a library type in
   `lib/stdlib/simd.flow`. Each operation is a fixed loop that clang turns
   into vector code. `u8x32_mask` returns the mask of a comparison as an
   integer, which is what a JSON or CSV scanner needs, with four multiplies
   for each block.
   - Option A: built-in types `u8x16`, `u8x32` and `u8x64` with compare,
     `movemask` and bit operations, lowered to vector extensions in C and
     to the `vector` dialect in MLIR.
   - Option B: keep the library type and its `mask` function.
   - B is built, because it needs no syntax. Recommended: A only if a
     scanner written with the library type measures behind one written
     with intrinsics.
3. **Checking one definition again when only it changed.** flowc caches the
   parse of each module. The name check runs for each module and the
   semantic check runs over the whole bundle on every build
   (`flowc_bundle_semcheck` in `compiler/src/resolve.flow`). The semantic
   check carries facts from one function to its callers: which parameters a
   function returns, stores or reads through.
   - Option A: cache the result of the semantic check for each function,
     keyed on its text, the declarations it can see and the recorded facts
     of every function it calls. A hit is only stored for a function with
     no diagnostics.
   - Option B: cache for each module instead of each definition.
   - Recommended: A. A wrong key hides a diagnostic, so it needs a mode
     that runs both paths and compares them, in CI, before it is the
     default.


### Should `flow run` and `flow compile` stop at a type error by default? (#2276)

**Context:** A plain `flow run` or `flow compile` reports a type error as a
warning and builds the program: `FLOWC_LENIENT` defaults to 1. `flow
test-lang`, `flow test --strict` and the MLIR path are strict, so a program
can pass `flow run` and fail the test suite on its first type error. The
lifetime rules for spans and pointers run in strict mode only.

- Option A: strict by default, with `--lenient` for the old behaviour. It
  is a compatibility break: a program that builds today with a type warning
  stops building.
- Option B: keep the default and add `--strict` to both commands.
- Recommended: A, after one release in which B has shipped and the warning
  says the default will change.

**Answer:** A, decided by the owner on 1 January 2027. A file can opt out with
a `# flow:lenient - reason` line, and a command with `--lenient` or
`FLOWC_LENIENT=1`. `flow test`, the repository sweep, keeps its two modes.

### When are constant array initializers evaluated? (#2126)

The type checker accepts a constant array initializer that calls a function.
The MLIR backend currently evaluates such an initializer on every read. The
C backend can reject the same initializer at file scope. Sharing one global
array would evaluate the call once and change observable effects.

Should Flow require constant array initializers to be constant expressions,
or define when effectful initializers execute? Until this is decided, the
MLIR backend can share arrays whose initializers it can safely emit as
immutable globals and preserve the existing behavior for the rest.

**Answer:** _(pending human decision)_

### How long do the underscore spellings warn, and do exported C names change? (#2184)

The path operator decision of 2026-12-27 left two points open. Step 5 of its
rollout makes `Enum_Variant`, `name_T(...)` and `Type_Trait_method(...)` warn
for one release and then fail. The length of that release window is not
set. The same step mangles emitted names with `__`, which changes the C name
of every exported function of a type. A C caller of a Flow library links
against those names.

Options for the names: change them all in the release that ends the window,
or keep the current C name for a function marked `@export` and mangle the
rest.

Until the C names are decided, flowc emits the current ones.

**Answer (owner, 2026-12-29), the window:** the old spellings warn starting
with the next Flow release and fail in the release after it. Until that
release flowc accepts both spellings without a warning.

**Answer (owner, 2026-12-30), the release:** that release is compiler 0.12.0,
tagged Flow v2.1.0. The warning is on by default in it (`compiler/src/old_paths.flow`,
`FLOWC_OLD_PATHS=off` turns it off), and the release after it rejects the old
spellings.

**Answer (owner, 2026-12-30), the exported C names:** they stay. flowc keeps
emitting `Type_fn` as the C name of `Type.fn`, for exported functions and for
the rest. The `__` mangling in step 5 of the rollout does not land. A C
identifier cannot hold a dot, so this underscore is a C name only and no Flow
program writes it as a path. No C golden, exported header or linked package
changes.

### Who releases a package after a language change, and may a tool merge there? (#2186)

`flow tool ecosystem` checks the manifests of the packages that build with
Flow and builds them against a candidate compiler. Its command `propagate`
walks the layers bottom up. For each package it counts the old spellings,
applies the edits to a local clone with `--write`, and builds the package's
test programs. The steps after that are not written: open a pull request,
tag a release after the merge, and raise the pin in each package above.

Tagging a release and merging in a package repository are release policy.
Three points need a decision:

1. Who tags a package release: the tool, or the package's owner after the
   tool opens the pull request.
2. Whether the tool may merge its own pull request in a package repository
   when that repository's checks pass.
3. Which version a tag gets when the only change is a spelling migration.

`propagate` makes no commit, pushes nothing, opens no pull request and
creates no tag. It reports each package as current, pending or broken.

**Answer (owner, 2026-12-29), points 1 and 2:** an agent may tag a package
release and may merge its own pull request in a package repository, once
the package's test programs build with `flow tool ecosystem build`. The
first releases under this answer are flow-vehicle-sim v0.1.5 and
flow-game-engine v0.1.5, with the pins of the packages above them.
`propagate` does not do these steps yet.

**Answer (owner, 2026-12-30), point 3:** a patch bump. A release whose only
change is a spelling migration compiles to the same program, so 0.1.4 becomes
0.1.5. The three releases of 2026-12-29 (flow-vehicle-sim, flow-game-engine
and flow-drive-ui, each v0.1.5) follow this rule.

### Which evidence discharges a named assumption in a checked theorem?

The parser stores `assume` as a claim reference with arguments. Extending
the finite Boolean theorem checker to these nodes requires a rule for
resolving the claim, binding arguments, and detecting missing or circular
proof dependencies. The standalone checker rejects claim references until
that rule is reviewed. [Issue #2041](https://github.com/flooooooooooow/flow/issues/2041)

**Note (2027-01-01):** #2041's own acceptance is the checker, its vacuity
check and this rejection; its text is "Check a restricted Boolean theorem
directly from Flow source... Check assumptions, non-vacuity and conclusions
exhaustively. Reject unsupported source constructs. No compiler or optimizer
changes." `tests/scripts/vs_bool_theorem.flow` proves all four: `assumed_true`
and `assumed_false` check the `if` assumption, `vacuous_assumption` refutes a
contradictory one, and `assume_parameter_collision`, `assume_claim_with_argument`
and `named_assumption` reject the claim-reference form this question is
about. #2041 is complete without resolving this question; it stays open for
whichever issue first asks the checker to accept a named `assume`.

### 2026-12-16: Wiring Jester transformations into the live cgen and MLIR path (#1980)

**Context:** The Jester subsystem and the #1980 symbol-obfuscation foundation
are implemented as opt-in, test-only modules (`compiler/src/jester*.flow`,
`compiler/src/symbol_obfuscation.flow`) with fixtures under `tests/lang/` and
the `flow tool jester_eval` harness. They select, verify and audit seeded
name obfuscation, representation diversification, signed entitlements and
watermarks, but they do not yet rewrite the code flowc actually emits.

Applying seeded symbol renaming and representation diversification inside
`compiler/src/cgen.flow` and `compiler/src/mlirgen.flow` would change default
compiler output. That is a security-policy and output-contract change, which
AGENTS.md and RFC #1544 require a recorded design decision for, and it forces
a bootstrap-C regeneration plus a goldens re-record. It must not be bundled
with unrelated work on those files.

**Options:**
1. A `--obfuscate=SEED` release flag, off by default, that applies the name
   model at the C-emission boundary only (exported symbols preserved). Lowest
   risk, no IR change, re-records only the stripped-name goldens for programs
   built with the flag.
2. The flag plus representation diversification inside the MLIR lowering,
   gated by an RSSA equivalence certificate per rewrite. Larger goldens and
   parity impact.
3. Hold at the module boundary until the symbol/ABI milestone of #1980 is
   closed and reviewed by a CODEOWNER.

**Recommendation:** Option 1 first, as its own pull request on a clean base,
with the bootstrap C regenerated as the last commit per the AGENTS.md
workflow. Option 2 follows once the equivalence gate is wired through MLIR.

**Implementation note (2026-12-16):** cgen has no single chokepoint for C
symbol names. They are emitted in many places in `compiler/src/cgen.flow`:
`flowc_cgen_put_mangled_fn`, `flowc_cgen_put_na_fn_name`,
`flowc_cgen_fn_name_shared`, direct source-span emission for non-mangled
names, the call sites near lines 9519 and 9675, generic struct literals, and
the forward-declaration and header paths. An obfuscation pass must rename an
internal symbol consistently at its definition, every call, every forward
declaration and the header, or the emitted C fails to link. That breadth, plus
the RFC #1544 requirement that a security-critical compiler change be reviewed
by a human CODEOWNER, and the mandatory bootstrap-C regeneration, is why this
is held as a reviewed pull request rather than applied autonomously. The
`symbol_obfuscation.flow` model and its fixtures are ready for that pull
request to call into; the missing piece is the cgen emission hook and the
regen, both gated on the decision above.

**Answer:** _(pending human decision)_

### 2026-12-15: Per-partition C translation units and flags

**Context:** Slices 1 to 4b ship `deploy` partitions: the checker holds the
block and its members to the target table, MLIR puts `flow.deploy`,
`flow.partition` and `flow.target` on each member's `func.func`, and the C
emitter accepts the block and writes one marker comment above each member
(docs/design/deploy-partitions.md). Slice 4c, the split into one C
translation unit per partition compiled with that partition's flags,
changes the build output and the compile command.

**Open questions:**

- Does `flow compile` write one `.c` file per partition next to the main
  unit, or one combined C file that the build splits? A per-partition file
  needs a shared header for types, prototypes and statics, or every unit
  repeats them.
- What are a partition's compile flags for a host build: the target triple
  from the table, the profile as `-DFLOW_PROFILE_*`, or both? A cross-target
  partition cannot link into the host binary, so a host build keeps the host
  triple and the flags only carry the profile and facts.

**Recommendation:** Emit a shared header plus one C unit per partition, and
compile each unit with `-DFLOW_DEPLOY_PARTITION` and the partition's profile
macro. Keep one binary per target.

**Decision:** pending.

### 2026-12-13: Deploy partition grammar and target tables

**Context:** The owner accepted the `deploy` surface for 3.0 on 2026-12-13.
[The design](../design/deploy-partitions.md) turns that into four choices
before the first slice starts, and every slice after the first depends on
them.

**Recommendation:**

- Keyword: one `deploy` keyword with named partition blocks inside it, and
  `@in(name)` for membership. Per-function attributes alone are what exists
  today.
- Target naming: the short names the CLI already prints (`macos-arm64`),
  mapped to clang triples in the table, so a program and a build log name the
  same target the same way.
- Tables: `compiler/targets/` for the built-in set, and a `targets/` directory
  in a package for its own boards, with the package winning on a name clash.
- Profile: a partition may name a stricter profile than `[build] profile` and
  may not name a weaker one, so the manifest stays the floor of the package.

**Answer:** Answered 2026-12-14. All four recommendations accepted:

- One `deploy` keyword with named partition blocks inside it, and `@in(name)`
  for membership.
- The short target names the CLI already prints (`macos-arm64`), mapped to
  clang triples in the table.
- `compiler/targets/` for the built-in set, and `targets/` in a package for
  its own boards, with the package winning on a name clash.
- A partition may name a stricter profile than `[build] profile` and may not
  name a weaker one, so the manifest stays the floor of the package.

These unblock the deploy grammar, the checker and the lowering. Slice 1, the
target table and `flow tool targets`, shipped in #1975.

### 2026-12-10: Tunable parameters in @gpu kernels

**Context:** `flow gpu-tune` tries every combination of a kernel's
parameters. Today the parameters are `${NAME}` placeholders in a
`.flow.in` template, substituted as text, so the template is not a Flow
program and nothing type-checks it until a variant is built. Workgroup
size, items a thread, tile shape and register blocking all want to be
parameters, and the last two want compile-time arrays sized by them.

**Options:**

1. Keep templates. No language change; the spec file is the interface.
2. A `@tune(NAME: v1 | v2 | ...)` attribute on a `const` in a `@gpu`
   function's module. The program stays valid Flow with the first value;
   `flow gpu-tune PROGRAM.flow` enumerates the rest. Needs `const` usable
   in `@workgroup_size` and array lengths.
3. Compile-time function parameters (`comptime` in Zig, const generics in
   Rust), with the tuner choosing the arguments.

**Answer:** open. `flow gpu-tune` ships with option 1 and does not
implement the others.

### 2026-12-09: Should the merge queue wait for a current Stage-A snapshot? (#1576)

**Context:** #1576 kept the generated snapshot out of compiler-source pull
requests and had the merge queue hold each compiler-source change until the
snapshot on its base was current. That needed one pull request per merge
group and two queue cycles per compiler change. The snapshot workflow failed
on all 13 of its runs, so the snapshot was regenerated by hand five times
(#1846, #1848, #1887, #1897, #1898). While it was stale, the queue ejected
every compiler change and every workflow change behind it.

**Options:**

1. Keep the gate and repair the workflow.
2. Drop the gate. Let the snapshot on `main` lag, record which sources it was
   built from, and have the `flow` command build the current compiler when
   they differ. Only the workflow may change the snapshot.

**Answer (owner, 2026-12-09):** option 2. It is how Lean 4 keeps `stage0`.
The stamp `compiler/bootstrap/flowc_stage_a.srchash` and the rebuild are in
#1912. The gates are removed and the queue may merge several pull requests
per group. See `docs/project/bootstrap-regeneration.md`.

### 2026-12-08: Workgroup memory and workgroup size in @gpu kernels (#1885)

**Context:** `flow gpu-lower` kernels had a fixed 64 x 1 x 1 workgroup and
no workgroup memory, so a tiled GEMM or a tree reduction could not be
written. #1885 proposed `@workgroup_size(X[, Y[, Z]])` and
`@shared let mut NAME: [T; N]`, and asked for objections before the PR.

**Answer (decided in the PR, review requested):**

- CPU model: each workgroup's threads are ucontext fibers that switch at
  `gpu_barrier()` (`std.gpu_cpu`). KernelAbstractions.jl and pocl split
  the kernel into loops at each barrier instead, which needs the compiler
  to spill every value live across a barrier. Fibers need no compiler work
  and keep the C and MLIR CPU builds identical.
- `@shared` on the CPU is static storage, because one workgroup runs at a
  time. `gpu_cpu_launch` is therefore not reentrant, and the header says
  so.
- Barrier placement follows WGSL's uniformity rule, written conservatively:
  only literals, constants, scalar parameters, block ids and sizes, grid
  sizes and immutable locals built from those count as uniform.
- Element types are f32, f64 and i32 for now. i64 and u32 were in the RFC;
  they need the matching gpu-dialect loads and are left for a follow-up.
- `flow gpu` (the direct Metal and WGSL emitter) refuses both attributes
  by name and points at `flow gpu-lower`.

### 2026-12-08: Smallest FIR-G to interaction-net translation (#1796, acceptance items 3 to 5)

**Context:** The eligibility report and the reference reducer (#1794) are on
main. The maintainer delegated the choice of representation, result decoding
and supported subset for the first translation. The translation stays
read-only and opt-in, adds no syntax, does not touch `compiler/src` and keeps
`@rt_safe` regions excluded.

**Answer (decided under that delegation, review requested):**

- Representation: Church numerals as Lafont interaction combinators.
  `gamma` is both lambda and application, `delta` is the duplicator and
  `epsilon` the eraser, using the node kinds of
  `tools/interaction_nets/core.flow` unchanged. A lambda has the term on its
  principal port, the variable on aux1 and the body on aux2. An application
  has the function on the principal port, the result on aux1 and the argument
  on aux2, so beta is the existing gamma-gamma rule. A positive integer n is
  `\f.\x. f^n x`, with the n uses of `f` on a chain of n-1 deltas. Addition is
  `\m.\n.\f.\x. m f ((n f) x)`.
- Result decoding: the root numeral is applied to S and Z. S is
  `\k. cell(k)`, where `cell` is a gamma with the value on its principal port,
  the rest on aux1 and an epsilon on aux2. Z is an epsilon. The normal form is
  a chain of n cells that ends in Z, attached to an inert boundary. The decoder
  counts cells and fails closed on any other shape. The tool also checks that
  the canonical form of the normal form equals a chain of the decoded length
  built directly, and that a second reduction order reaches the same canonical
  form (isomorphism modulo node ids).
- Supported subset: a function whose body is one `return EXPR`, with
  `(i32, ..., i32) -> i32` signature text, where EXPR is built from `+`, `*`,
  parameters and decimal literals from 1 to 4096. Arguments are concrete
  integers from 1 to 4096. Each parameter read instantiates a fresh numeral.
  A product is translated by unrolling a leaf factor (a literal or a
  parameter) into repeated addition, so one factor of every `*` must be a
  leaf. Nets are bounded by a node capacity and a rewrite limit. Reaching
  either reports a status and no value.
- Rejected, with the reason the tool prints: everything the eligibility report
  rejects other than unsupported arithmetic and parameter fan-out
  (`ineligible_region`); `-`, `/`, `%`, comparisons and unary operators;
  zero literals and zero arguments (`zero_not_representable`); non-decimal or
  float literals; locals, stores, calls, branches and loops; any signature
  with a type other than `i32`; a product with no leaf factor
  (`mul_without_leaf_factor`); shared intermediates; dead code.
- Why zero is out: Church zero is `\f.\x.x`. Its body is its own variable, an
  internally looped auxiliary, and the reference reducer rejects that rewrite
  by design. The test suite records that zero surfaces as `INET_INVALID`.
- Why fan-out is not a delta copy of a value: the two reads of a parameter
  are two fresh numerals. The only net that a delta copies is the successor
  gadget S, which contains no delta. The reducer has one unlabelled delta, so
  a delta that copies a net containing deltas has no soundness argument here.
  An experiment with a Church multiplication gadget gave correct values for all
  64 pairs from 1 to 8, but a passing grid is not a soundness argument, so the
  translator does not use it.
- Why locals are out: FIR-G keeps an operand edge for parameter reads,
  literals and arithmetic results. A read of a `let` local lowers to a load with
  no operand, so the region cannot be rebuilt from FIR-G.
- Integer semantics: the net computes the mathematical sum and product of
  positive integers. Flow `i32` wraps at 2^31. The node capacity bounds the
  result far below that, and the tool refuses arguments above 4096. No claim is
  made for wrapped values.
- Claim: for the subset above and the tested arguments, the decoded net value
  equals the value the C backend, and the MLIR backend where available,
  returns. This is differential evidence. It is not a proof of equivalence for
  every program in the subset.

**Status:** Decided. The owner accepted this on 2026-12-09 and #1796 closed
with it. Details and measured costs are in
[fir-g-net-translation-2026.md](../research/fir-g-net-translation-2026.md).

### 2026-12-08: f32 logit vectors for categorical KL (#1806)

**Context:** The scalar functions in `lib/stdlib/stable_kl.flow` already take
f32 inputs and widen them. The logits functions take `span<f64>`. Issue #1806
lists f32 as a remaining stage.

**Decision:** Add `stable_kl_logits_f32` and `stable_kl_logits_grad_f32`.

- Each f32 entry is widened to f64 exactly and the f64 routines run on the
  widened values. The value is therefore bit-identical to the f64 value for
  the same inputs. The arithmetic is f64, as in the scalar functions. A
  native f32 accumulation would lose the compensated-sum and series accuracy
  that the f64 path provides, and is not offered.
- The library does not allocate, so the caller passes `scratch: span<mut f64>`.
  The value function needs `scratch.len >= 2n` and the gradient function
  `>= 4n`, with n the logit count.
- Gradients are computed in f64 and rounded once to f32. The tolerance is a
  relative error of at most 2^-24 per entry against the f64 gradient.
- Unequal lengths, n = 0, a wrong gradient length or short scratch give
  `valid=false` and write nothing. Invalid logits, `-inf` handling and the
  infinite flag follow the f64 contract. Gradients are zeroed as in f64 when
  the result is invalid or infinite.
- f16 and bf16 are not covered.

**Status:** Decided under delegation. Open for maintainer review.

### 2026-12-08: Categorical KL from raw logits (#1806)

**Context:** Issue #1806 asks for stable categorical KL with shifted logits,
compensated reductions and analytic gradients, and asks that raw logits,
normalised probabilities and elementwise log-target KL stay distinct. The next
slice adds f64 functions to `lib/stdlib/stable_kl.flow`.

**Decision:** The three inputs are three different functions of different
inputs. This slice implements the first only.

1. Raw logits. `stable_kl_logits(p, q)` takes unnormalised logits and defines
   P = softmax(p) and Q = softmax(q). The result is
   KL(P || Q) = sum_i P_i (log P_i - log Q_i). Adding one constant to every
   entry of p, or of q, changes nothing.
2. Normalised probabilities are left for a later function. A probability
   vector is a different input from a logit vector, and taking the log of a
   probability first loses the stability this API exists for.
3. Elementwise log-target KL, P_i (log P_i - log Q_i) per entry with no
   normalisation, is also left out. Normalised KL is a different quantity and
   the two must not share a name.

Choices made for the logits functions:

- Element type f64, one shared length. Inputs are `span<f64>`. Unequal lengths
  are invalid and nothing is truncated. Empty input is invalid, because no
  distribution has zero outcomes. Length 1 is valid and gives 0.
- Invalid input returns `valid=false` with value 0, following the scalar
  functions. Invalid means NaN, +infinity, an unequal or zero length, or a
  vector whose entries are all -infinity (no distribution). Huge finite
  logits are valid.
- A logit of -infinity is allowed and gives probability exactly 0.
  P_i = 0 contributes 0 to the sum, whatever Q_i is (0 log 0 = 0). A logit
  of -infinity in q with P_i > 0 makes the divergence infinite. That returns
  `valid=true, infinite=true, value=0`, as `stable_kl_poisson_boundary` does.
  A logit of -infinity in both contributes nothing.
- Reductions use max-shifted exponentials and Neumaier compensated sums.
  The result is never clamped. A tiny negative value from rounding would be
  reported as is.
- Value path. Let a = p - max(p), b = q - max(q), w = a - b. When every
  P_i > 0 and |w_i| <= 1/2, the value is sum_i P_i k(w_i) minus
  (m - log1p(m)) with m = sum_i P_i expm1(-w_i) and k(w) = expm1(-w) + w, all
  from series, so it keeps relative accuracy as P approaches Q. Otherwise the
  value is sum_i P_i w_i + log(S_q / S_p) with S the shifted exponential sums.
  Identical inputs give exactly 0.
- Gradients are analytic and written to caller-supplied `span<mut f64>`
  outputs of the same length. With respect to q: softmax(q) - softmax(p).
  With respect to p: P_i (w_i - E_P[w]), which is 0 where P_i = 0. When the
  result is invalid or infinite the outputs are filled with 0. An output span
  of the wrong length makes the call invalid and writes nothing.
- Accuracy: absolute error of order eps times the largest |w| in general, and
  relative accuracy near identity. No correct-rounding claim is made.
- f32 is out of this slice. It is covered by the f32 entry below.

**Status:** Decided under delegation. Open for maintainer review.

### 2026-12-05: Zero-rate Poisson KL contract (#1806)

**Context:** `stable_kl_poisson` in `lib/stdlib/stable_kl.flow` returns
`valid=false` for any rate that is not positive and finite. The divergence
D(Poisson(p) || Poisson(q)) = p log(p/q) - p + q has defined limits at the
boundary. With p = 0 and q > 0 the value is q, the gradient with respect to q
is 1, and the gradient with respect to p diverges to negative infinity. With
q = 0 and p > 0 the divergence is infinite. With both rates zero it is 0.

**Options:**
1. Keep `valid=false` for every zero rate.
2. Return the limit values with a flag for an infinite gradient or infinite value.
3. Add a separate boundary function and keep `stable_kl_poisson` unchanged.

**Recommendation:** Option 3. It leaves the shipped contract untouched and
gives the boundary cases their own documented result type.

**Status:** Decided. Option 3 shipped in #1853 as
`stable_kl_poisson_boundary`, with `stable_kl_poisson` unchanged.

### 2026-12-05: Implicit float-to-int conversion (#1792)

**Context:** flowc accepts implicit f64-to-integer conversion in every
position, including `let k: i32 = 1.5` under default flags. The integer
parameter work in #1819 therefore cannot reject `param k: i32 = 1.5` or a
named-stage override of the same kind. The integer-specific negative cases on
#1792 depend on this rule.

**Options:**
1. Reject implicit float-to-int conversion everywhere, behind a strict flag first.
2. Reject it only for flow `param` defaults and named-stage overrides.
3. Keep the current rule and document it.

**Recommendation:** Option 1 behind an opt-in flag, then make it the default
after the corpus passes. It fixes the general cause and covers the #1792 cases.

**Status:** Open. Awaiting a human decision. This is a compatibility change.

### 2026-11-30: Reverse-mode gradients for tensor loops and parameter trees (#1824)

**Context:** [Issue #1824](https://github.com/flooooooooooow/flow/issues/1824)
asks for reverse-mode gradients through loops over tensor inputs and for
gradients that preserve the shape of trainable parameters. The existing
`flow tool grad flow` tool handles a small scalar expression subset and
generates reverse-mode code by expanding that expression into a static tape.
The seven-feature ridge failure is tracked separately in #1826.

**Decision:** Extend the opt-in Flow code-generation tool. Add no source
syntax and no compiler-wide autodiff pass in this slice. Preserve the current
scalar generator behavior for its existing input subset.

The new mode accepts a pure, deterministic scalar-loss function and an
explicit `--wrt` argument naming one trainable parameter. That parameter is
one `f32` or `f64` value, a fixed-size array of that value, or a recursively
nested struct containing only that value and fixed-size arrays. The generated
gradient has the same shape and field names. Other arguments are read-only
data. The loss and every differentiable operation use one floating-point
width per invocation.

The generator instruments executed arithmetic on a runtime reverse tape. It
preserves Flow `for` and `while` loops instead of expanding their bodies at
generation time. Loop bounds and branch conditions may use integer or boolean
values. They cannot depend on trainable values. The gradient is with respect
to the executed arithmetic path. It does not differentiate shapes, indices,
loop counts or branch selection. Writes are allowed to local arrays and
structs owned by the function. Trainable arguments and read-only input data
remain immutable, and pointer aliases cannot enter the differentiated
function.

The generated entry point takes a positive `max_tape_nodes` limit and returns
the primal loss, shape-preserving gradient, status and tape-node count. A
limit or allocation failure returns a non-success status. Callers must ignore
the gradient on failure. A status failure invalidates all gradient fields.
The first supported operations are the scalar primitives already handled by
the gradient tool.
The tool rejects recursion, FFI, external effects, pointer/span values,
unsupported operations and writes through aliases before generating output.
Generated Flow runs through C and MLIR. Backend results are compared with
analytic fixtures and finite differences using per-type tolerances.

**Compatibility:** Existing scalar invocations and generated modules retain
their current API. Structured and looped objectives opt in with `--wrt` and a
runtime tape limit. GPU execution, gradients through data-dependent control
flow, dynamic or pointer-backed tensor shapes, mixed-precision trainable
trees, higher-order differentiation and general compiler-pass integration
remain later work.

**Execution plan:**

- [x] Keep the first slice opt-in, source-compatible and outside the compiler
  pipeline.
- [x] Use runtime tape records so loop bodies remain loops in generated Flow.
- [x] Preserve the recursive fixed-array parameter shape in the gradient
  result.
- [x] Require an explicit tape-node budget and status; reject partial results.
- [x] Implement the `--wrt` parser, structure and array analysis, and runtime
  tape code generation.
- [x] Add an analytic scalar-loop fixture, a matrix/sample-loop fixture, a
  nested parameter-struct fixture, and negative fixtures for unsupported
  effects, aliases, control dependencies, recursion and tape exhaustion.
- [x] Run exact C and MLIR executions without backend fallback. Check all
  gradient leaves against independent analytic or finite-difference values.
- [x] Run formatter, language, CLI, self-host and backend parity gates on the
  exact implementation head. The merge queue ran them for PRs #1859, #1860
  and #1862. The CODEOWNER review step no longer exists (#1854).

**Follow-ups, not part of this issue:** pass a trainable aggregate whole to a
helper function, type check integer helper arguments, `loop`/`break`/`continue`,
mixed precision, GPU lowering and compiler integration. A matrix gradient is
`array<RevRow_f, M>` until struct fields of type array of arrays work on both
backends (#1861).

The implementation of #1826 remains a separate PR. It must not be folded
into the #1824 design or implementation changes.


### 2026-11-30: Where does the Sofia PDE work live? (#1650 to #1653)

**Context:** The Sofia solvers, their examples and their benchmark datasets
grew inside core Flow under `lib/stdlib/science`, `apps/sofia`,
`examples/science/sofia` and `tests/lang`.

**Answer (owner, 2026-11-30, confirmed 2026-12-09):** they belong in the
package repository `flow-numerics` (then named `flow-ODE-PDE-Schnizz`). Core Flow keeps the compiler and
runtime features the package needs. The core copies are removed once the
package holds everything core has and its tests pass against a pinned
compiler. Issues #1650 to #1653 closed on 2026-12-09, and their remaining
work is tracked in the package repository. See
[research backlog](research-backlog.md).

### 2026-11-29: First Sofia typed lowering-plan contract

**Context:** Issue #1650 has an experimental scalar expression DAG and a CPU
interpreter in `sofia_ir.flow`. The next planned slice adds a typed lowering
plan before any MLIR or GPU code generation. The DSL-versus-library API
question is still open in this document, but its answer controls the scope of
this implementation.

**Decision:** Keep `sofia_ir` as an experimental library builder API. Add no
parser syntax and do not stabilize its public names yet. The first plan records
only the behavior the current interpreter supports: a uniform 1D grid, one
cell-centered scalar field, explicit periodic or Dirichlet boundaries,
second-order centered derivatives, one stencil layer, `f64`, and the CPU
interpreter backend. The plan is descriptive and validates compatibility; it
does not execute, interpolate fields, infer boundary conditions, or claim
MLIR/GPU lowering. Reject every unsupported dimension, location, precision,
stencil order, boundary, and backend explicitly.

### 2026-11-29: Discrete parameters in flow blocks (#1792)

**Context:** [Issue #1792](https://github.com/flooooooooooow/flow/issues/1792)
asks for a semantic decision before implementation. At main revision
`85bc444664c1033a91d954680b03c4d3dde04e8b`,
`compiler/src/flow_blocks.flow` applies `fb_is_member_type` uniformly
in `fb_validate_members`: only f32, f64 and declared dimensions pass.
`fb_is_scalar_type` already recognizes the eight fixed-width integer
types but is also used for elided-state classification; widening the
common member predicate would accidentally admit integer states and
ports. The existing `compiler/fixtures/flow_blocks/err_member_type.flow`
explicitly rejects an i32 state.

**Options:**
1. Keep all flow-block members continuous; document the existing workaround.
2. Admit fixed-width signed and unsigned integers only as parameters first;
   retain continuous states and ports. Evaluate payload-free enum parameters
   as a second, separately verified slice.
3. Admit integers and enums as all member kinds and specify hybrid/discrete
   state evolution, event and connection semantics simultaneously.

**Recommendation:** Option 2. A discrete parameter is an ordinary typed
configuration field, not a numerical state or a hidden floating-point
encoding. Require an initializer of the declared type, subject to ordinary
Flow type checking. Keep existing default initialization, named-stage
parameter overrides and externally assigned configuration fields; apply
exactly the ordinary type rules for the field. A parameter may select a
derivative, output expression or guard through ordinary supported typed
operations. It is not differentiated, interpolated, incremented by a solver
or assigned by a state-transition clause. Its value must remain unchanged
during a synchronous step; caller mutation is supported between steps only,
with no new guarantee for concurrent mutation or aliases that write it from
a derivative. Use the same value for Euler, all four RK4 evaluations and
event/guard evaluations within that step. This contract must not silently
promise event root localization or new hybrid-state semantics.

Preserve the declared integer width and signedness through the generated
struct, defaults, overrides and both C and MLIR lowerings. Do not introduce
implicit conversions to floats. Existing floating/unit parameters, member
ordering and generated API behavior remain unchanged.

For the enum follow-up, propose ordinary named payload-free enums only,
preserving their nominal type and existing representation; reject payload
enums in this slice. Do not accept arbitrary named types by weakening
validation. First establish how enum names reach the expansion stage and how
typed enum initialization and matching work in both backends. No enum support
is claimed here.

**Implementation and evidence after approval:**

- Restrict the validation change to `MK_PARAM` in `fb_validate_members`.
  Preserve the existing state/input/output diagnostics and explicitly reject
  unsupported parameter kinds. Audit the parameter-default diagnostic,
  `fb_emit_struct`, `fb_put_zero` (currently uses a floating zero cast for
  non-flow, non-float types other than i64), `fb_emit_init`, stage overrides,
  derivative expression emission, and `fb_emit_rk4`. In particular, inspect
  the generated initialization path before enabling enum types; a numeric
  zero cast is not a general enum initializer.
- Add a positive fixture for each integer width and signedness and negative
  fixtures for integer state/input/output, missing defaults, incompatible
  initializers/overrides, and attempted parameter transitions. Check diagnostics
  using the existing expansion gate. Keep all existing continuous fixtures.
- Run constant-rate models with integer modes selecting different rates, on
  Euler and RK4, including a nested named-stage override. Assert the exact
  parameter value before and after each step and compare state with the
  analytical solution. Add a nonconstant-state RK4 case whose expected
  value depends on every stage using the same mode. Include negative signed
  selectors and a u64 selector greater than 2^53 (to detect a lossy f64
  round trip). Check that changing the parameter between steps selects the
  new rate. Compare independently executed C and MLIR results without
  backend fallback.
- Run `flow tool compiler/scripts/parity_flow_blocks.flow`,
  `flow test-lang`, `flow tool compiler/scripts/parity_mlir.flow`,
  and the current compiler self-host/roundtrip gates. Follow the active
  bootstrap ownership policy and record actual outputs rather than claiming
  successful execution from source inspection.

The existing `examples/evoleco/replicator_dynamics.flow` uses a floating
game parameter and payoff interpolation. Keep that example's interpolation
behavior unless a separate migration explicitly selects categorical regimes
and demonstrates the original endpoint invariants.

**Decision (2026-11-29):** Select option 2. Fixed-width signed and unsigned integers are supported for `param` members only. State, input and output members remain continuous, and this slice adds no enum support.

Parameter storage preserves declared width and signedness through generated structs, defaults, overrides and C/MLIR lowering. Ordinary Flow type checking applies to initialization and named-stage overrides. The parameter value remains stable through one synchronous step, including every Euler or RK4 stage evaluation. Callers may change it between steps. This decision adds no solver transition, interpolation, concurrent-mutation guarantee or hybrid-state semantics.

Implement the integer parameter slice in a separate PR with the positive and negative fixtures, analytical cases and C/MLIR checks listed above. Keep enum support as a separate decision after typed enum initialization and matching are verified in both backends.

### 2026-11-29: Sofia domain geometry and grid-field layout

**Context:** Issue #1650 needs grid dimensions to distinguish array indices
from physical coordinates, and it needs field lengths to match their grid
locations. `sofia_domain.flow` uses separate 1D, 2D and 3D uniform grids, but
the existing descriptors have no common validity checks and `SofiaGridField`
does not verify its storage length.

**Decision:** Keep the dimension-specific rectilinear grid structs. `nx`, `ny`
and `nz` count cells. `lx`, `ly` and `lz` are physical extents. Each spacing
must agree with extent divided by cell count, and each origin is the lower
physical boundary. A cell-centered axis has `N` values; a face-staggered axis
and a vertex-staggered active axis have `N + 1`. Fields remain flat,
caller-owned f64 buffers with an explicit host or device memory tag. Validation
checks metadata and never reads field storage. Invalid layouts and lengths that
overflow signed i32 return `-1` from expected-length helpers and `false` from
validators. Variable spacing, geographic transforms, multi-block grids and
mesh domains remain separate extensions.

### 2026-11-29: Sofia shallow-water boundary input contract

**Context:** Issue #1651 needs explicit river inlet and outlet behavior. The
existing bed-aware shallow-water step uses reflective side walls on every
edge. The published Waal case does not provide its complete boundary series,
so the solver primitive can be added before its real input data is available.

**Decision:** Keep `sofia_sw_step_with_bed` as the existing reflective-wall
entry point. Add a separate boundary-aware entry point with west and east
boundary descriptors. Each edge supports a reflective wall, a transmissive
zero-gradient state copied from the adjacent cell, or caller-supplied ghost
states and bed elevations, one per boundary cell. Prescribed ghost states
pass through the same hydrostatic reconstruction and Rusanov flux as interior
faces. South and north remain reflective walls in this slice. The API accepts
conserved states directly. It does not infer stage, convert total discharge
to a profile, interpolate data, or claim Waal benchmark parity. Callers own
the boundary buffers and provide them at the grid's boundary-cell count.

### 2026-11-29: Sofia D3Q19 precision API (#1652)

**Context:** The Amsterdam issue requires deterministic f32 and f64 solver
modes and a Taylor-Green viscosity check at both precisions. The current
`sofia_lattice_boltzmann.flow` API stores populations and evaluates the solver
in f64. Reinterpreting its buffers or silently narrowing values would make
the precision contract unclear. The current Taylor-Green test is z-invariant.
Published sources describe the closed-form exponentially decaying solution
for the 2D vortex. The canonical 3D Taylor-Green flow is a separate
time-dependent benchmark, so this project must not label the existing test a
true 3D analytic viscosity check.

**Decision:** Keep the existing f64 API and its signatures unchanged. Add a
sibling f32 API with f32 population buffers, solver parameters, intermediate
moments and arithmetic, including `sqrtf`. Keep i32 indexing. Preserve the
same D3Q19 direction order, weights, opposite-direction table, pull streaming,
BGK collision, bounce-back, Guo forcing and Smagorinsky equations. Name f32
entry points explicitly so callers select precision at compile time. Do not
convert through f64 inside the f32 step.

The CPU implementations define the numerical reference. This decision does
not promise bitwise CPU/GPU agreement; GPU qualification uses the issue's
stated error and conservation tolerances. Boundary conditions, wind profiles,
physical-to-lattice conversion and source-case parity remain separate stages.

**Validation:** Keep an exact 2D Taylor-Green decay test for the 0.5% viscosity
error limit in both precisions. Add a true 3D Taylor-Green test as a separate
stability and convergence benchmark with a documented reference. Do not report
its result as an analytic viscosity error. Preserve the existing f64 API and
test while adding the f32 API and both precision tests in a separate #1652 PR.

**Source:** [Toward learning Lattice Boltzmann collision operators, section
4.2](https://link.springer.com/article/10.1140/epje/s10189-023-00267-w)
states the analytic decay for the 2D periodic Taylor-Green initial condition.

**Resolved:** 2026-11-29, by project direction.

### 2026-11-28: How should MLIR lowering families share recursive emission?

**Context:** Issue #1576 proposes moving operation-family lowerings out of
`compiler/src/mlirgen.flow` behind a stable dispatch facade. Today the file
owns `Mlg`, the recursive `mlg_emit_expr` dispatcher, and the helpers used by
lowerers. Flow resolves imports into a dependency-first acyclic order
(`flowc_resolve_topo`), so an operation module that imports the facade cannot
be imported back by that facade. Copying helpers into each operation module
would create multiple implementations of the same MLIR state and emission
rules.

**Options:**
1. Move `Mlg` and a small, explicit builder API into a dependency-leaf module.
   Keep recursive AST traversal in the facade. Operation lowerers receive
   already-lowered child values and return emitted values plus type metadata.
2. Pass typed callbacks or a visitor table through the lowering context, so
   operation modules can request recursive expression emission without
   importing the facade. First verify that Flow function values support the
   required ABI and Stage-A bootstrap path.
3. Keep recursive emission and operation dispatch together. Extract only
   leaf lowering helpers whose inputs are already emitted values.

**Recommendation:** Start with option 1 and prove it on one operation family.
Keep the facade responsible for AST traversal. Require byte-identical MLIR
for existing fixtures and corpus records, plus the C-versus-MLIR parity gate.
Expand the shared builder API only when the first extraction demonstrates a
need.

**Answer:** Option 1 selected on 2026-11-29. Move `Mlg` and a small,
explicit builder API into a dependency-leaf module. Keep recursive AST traversal
in the dispatch facade, and have operation lowerers consume already-lowered
child values. The first extraction will establish the smallest usable builder
API. Each operation family gets its own PR and must preserve emitted MLIR bytes
and C-versus-MLIR behavior.

### 2026-11-28: Who owns generated bootstrap updates after compiler merges?

**Context:** Issue #1576 proposes release-owned bootstrap regeneration so
independent `compiler/src/` PRs can avoid conflicting edits to
`compiler/bootstrap/flowc_stage_a.c` and its executable. The checked-in
snapshot currently supports offline builds and is verified against a
self-hosting fixed point. `compiler/scripts/roundtrip.flow` verifies that
snapshot, including on merge-group CI. A merge-group workflow can test a
regenerated artifact, but it cannot commit that artifact to `main`. Moving
regeneration out of source PRs therefore needs an explicit rule for the
follow-up commit, queue serialization, and the interval when source and
snapshot differ.

**Options:**
1. Keep regeneration in every compiler source PR as a final commit. The merge
   queue always sees source and snapshot together.
2. Let an integration-owned workflow regenerate from a pinned, reproducible
   seed after each compiler source merge, then commit the output before the
   next compiler source PR is integrated. Preserve fixed-point, parity,
   offline-build, and exact-head merge-group checks.
3. Regenerate only during release preparation. This needs a separate policy
   for building and testing `main` while its checked-in snapshot lags source.

**Recommendation:** Evaluate option 2 first. Require a prototype that proves
seed-to-stage1 compatibility, stage1/stage2 convergence, deterministic Linux
and macOS output, offline builds, and merge-queue behavior before changing
snapshot ownership. The seed's update authority and retention policy must be
part of the same decision.

**Answer:** Option 2 selected on 2026-11-29. A trusted integration workflow
owns bootstrap regeneration after each compiler-source merge. It runs from a
pinned local seed, proves seed-to-stage1 compatibility and stage convergence,
then commits generated artifacts before another compiler-source PR enters the
queue. The queue must serialize those steps. Merge-group checks, offline builds,
fixed-point proof, Linux/macOS reproducibility, and current required checks stay
mandatory. Seed rotation gets its own reviewed workflow and fixed-point proof.

### 2026-11-25: Integer `%` in `@gpu` kernels: lower it, or keep requiring branches?

**Context:** Issue #1770. An `@gpu` kernel lowers `+ - * /` but refuses integer
remainder (`flowc mlir: unsupported: binary operator in an @gpu kernel`), so a
ring that advances by one has to wrap with `let next = i + 1` and
`idx = if next == n { 0 } else { next }`. #1766 made that conditional form
carry the assigned local out of the `scf.if`, which is why
`tests/gpu_lower/kernels/ks_delay.flow` is written with one branch per tap. A
stride larger than one, or several taps at different offsets, becomes one
branch per term `(i + d) % n`, and every one of those is a comparison, a select
and a fallback. On device that is more instructions than an integer remainder,
and for a signed ring index it is also a different result from the host when an
operand is negative. The host operator truncates: the constant folder at
`compiler/src/mlirgen.flow:16097` computes `l - (l / r) * r`, so a fold and a
device lowering that disagree would be a parity bug rather than a compile
error.

**Options:**
1. Lower integer `%` to `arith.remsi` for signed and `arith.remui` for unsigned
   operands, and change the constant folder to match truncating semantics, so
   folded and unfurled forms agree. Needs the same check on the PTX, MSL and
   SPIR-V paths and a parity case in `tests/gpu_lower/`.
2. Keep rejecting `%` in kernels and document the branch form as the supported
   idiom, accepting one branch per tap.
3. Lower it only where the operands are provably non-negative (for example a
   ring index and an `n: i32` proven positive), and keep rejecting the rest.

**Answer:** Option 1. Integer `%` lowers to `arith.remsi`, with the parity
case `tests/gpu_lower/kernels/remainder.flow`. #1770 closed with it.

### 2026-11-18: Should MLIR emission be byte-identical across build hosts?

**Context:** `parity_mlir` fails on macOS at `origin/main` for four goldens
(`compiler/fixtures/mlir/complex.mlir` and the recorded digests of
`tests/cgen/complex_real_scale.flow`, `tests/cgen/complex_types_arith.flow`
and `tests/lang/test_complex_scaling.flow`) while the same commit passes on
the Linux CI runner, and both runs report `flowc = compiler/build/flowc_bootstrap`
built from the same checked-in bootstrap C. The only difference is the order
in which the two components of a complex multiply or divide are evaluated:
the golden computes the imaginary part first and hands it to `insertvalue [1]`
last, macOS computes the real part first. Both IRs compute the same functions,
and both hosts are deterministic run to run, so the goldens are recording a
host-specific valuation order rather than a semantic one. Re-recording them on
macOS would turn the Linux job red, so the four are left as they are on `main`.

**Options:**
1. Make the ordering host-independent in the emitter, then re-record once and
   require the gate to pass on both hosts.
2. Normalize the gate so that a pure reordering of independent SSA ops does not
   change the digest.
3. Treat the Linux runner as the only recorder and document that the gate is
   Linux-only, failing `--check` on macOS by design.

**Answer:** Option 1, implemented in `f52088b42`. `mlg_emit_cplx_binop` built
  the complex value from two emitting calls inside the `mlg_cplx_make`
  argument list, and C leaves the evaluation order of arguments unspecified,
  so each host picked its own order for the independent `arith.mulf` /
  `arith.divf` pair. Each part is now emitted into a local first, which fixes
  the SSA order everywhere. `flow tool compiler/scripts/parity_mlir.flow`
  passes on macOS arm64 at that commit (2736 corpus programs, 0 fail) with the
  four goldens re-recorded once. Option 2 is still open as a follow-up: a pure
  reordering of independent SSA ops, from any other cause, still changes a
  digest.

### 2026-10-08: Float literals in f32 arithmetic: f32 or f64?

**Context:** #729 lists "unnecessary f32<->f64 promotion" as a codegen tax.
The two halves of the compiler disagree about what `y[i] * 0.1` means when
`y` is `span<f32>`. The type checkers (`sem_check_literal`, `ut_expr`) give
a float literal the type f32. The C backend copies the literal digits, so C
reads `0.1` as a double, promotes `y[i]`, multiplies in double and rounds
once on the store. The MLIR emitter also types a float literal f64
(`docs/design/mlir-in-flow.md`: "float literals f64"). Only
`let x: f32 = 1.5` appends `f`.

The cost is real. On macOS arm64 at -O3, `a[i] = a[i] * 0.1 + 1.3` over
4096 floats runs 3.24x slower than the same loop with `0.1f` and `1.3f`:
clang widens to two-lane f64 vectors with `fcvtl`/`fcvtn` around them. The
results also differ: for 1677722 of the 8388608 floats in [1, 2),
`(float)(x * 0.1)` is not `x * 0.1f`. The fix changes numeric output of
existing f32 programs in the last bit.

#1450 fixed the one place where the C backend mixed both rules in one loop
(the f32 vector kernel lanes against the scalar tail). It keeps today's
double semantics.

**Options:**
1. A float literal takes the type of the other operand when that is f32
   (as the type checker already says). The C backend emits `0.1f` there,
   MLIR emits an f32 constant, and the docs change. Removes the tax;
   changes results.
2. Keep double evaluation (today's behaviour) and change the type checkers
   and docs to say a float literal is f64 and an f32 operand is promoted.
   No numeric change; the tax stays.
3. Option 1 behind a flag or edition first, with a diff tool that reports
   which programs change.

**Recommendation:** Option 1. f32 code is written for f32 throughput (DSP,
graphics, ML), and the type checker already promises f32. It needs an owner
decision because it changes output bits.

**Status:** Open.

---

### 2026-10-05: Algebraic effects: abort, retry, and multi-shot continuations?

**Context:** Issue #564 records that shipped handlers are tail-resumptive
only: an operation returns to its call site, and a capability method cannot
decline to resume (abort / exception encoding), replay the continuation
(retry), or invoke it more than once (multi-shot / generators / schedulers).
The C backend implements this as a `_Thread_local` handler pointer plus a
direct call. Full continuations need CPS, heap stacks, or a state machine,
which conflicts with the zero-overhead C ABI path. See
[rfc_effects_continuations.md](../research/rfc_effects_continuations.md)
and [effects-continuations.md](../language/effects-continuations.md).

**Options:**
1. Keep tail-resumptive handlers as the language rule. Reject reserved
   `resume` / `resume_multi` forms in capability methods. Encode abort as
   `Result` / status, retry as a caller loop plus a policy effect.
2. Add abort (0-shot) only, via longjmp or an extra handle-block status,
   without retry or multi-shot.
3. Add general one-shot and multi-shot continuation capture (Koka / Eff /
   OCaml 5 style).

**Recommendation:** Option 1. It is the conservative choice already
accepted by the RFC. Options 2 and 3 change control-flow and ABI
predictability and need an explicit human design decision before anyone
plans a scheduler or exception encoding on top of `handle`.

**Status:** Conservative option implemented (2026-10-05): spec + compiler
rejection of `resume` / `resume_multi` in capability methods + tests.
Options 2 and 3 remain open for post-2.0 design decisions.

---

### 2026-08-04: Declarative ordering: Phase 2 scope and semantics follow-ups

**Context:** Phase 1 shipped (`docs/language/ordering.md`): `xs |> sort`,
`sort by` / `sortBy [asc .f, desc .g]`, `stable`/`unique`/`descending`,
plus parsed-but-ignored policies (`parallel`, `gpu`, `with entropy`, ...).
Phase 2 selector and float ordering are decided and shipped. The four
semantic design questions from Phase 1 remain open for human resolution.

**Open decisions:**
1. **`unique` length**: keep compact-in-place with stale tail (current), or
   return `(array, len)`, or shrink via slices?
2. **Entropy**: first-class effect (`with entropy`) or optional seed arg only?
3. **`order { }` block**: required sugar, or keep pipeline-only?
4. **Copy vs mutate**: pipeline looks pure; today is in-place. Pure
   `sorted` copy as default?

**Recommendation:** Keep Phase 1 semantics; decide (1) and (4) before
advertising `unique` widely; defer GPU/distributed until adaptive selector
exists.

**Status:** Open follow-ups awaiting human decision.

---

## Resolved Questions (Archive)

### 2026-12-27: Which operator qualifies a name, and may an identifier's spelling carry meaning? (#2184)

**Context:** flowc gives meaning to the underscore inside an identifier.
`Kind_B` is the only way to name an enum variant. `identity_i32(x)` resolves
to `identity<i32>(x)`. `Sq_Shape_area(s)` calls the method of
`impl Shape for Sq`. These derived names share one flat namespace with user
identifiers. A user function named `Kind_B`, `wrap_i32` beside a generic
`wrap<T>`, or a struct `Pair_i32` beside `Pair<i32>` passes the type checker
and fails in the C compiler. Issue #2184 has the reproductions.

**Options:**
1. Keep the underscore spellings and only report the collisions.
2. Add `::` as a path operator for types, variants and modules.
3. Use `.` as the only path operator and stop deriving meaning from the
   spelling of an identifier.

**Decision:** Option 3. An identifier's spelling never carries meaning. `.` is
the only path operator: `Kind.B`, `Type.fn(...)`, `Shape.area(s)` and
`module.name`. `.` already qualifies effect operations, module paths and
import aliases, and flowc has no `::` token. The underscore stays an ordinary
identifier character, so snake case is unaffected. Generic instances are
written `name<T>(...)` only. Associated functions are declared in
`impl Type { ... }`. Emitted names are mangled with `__`, and `__` is reserved
in user identifiers.

**Rollout:** In this order.
1. flowc reports the three collisions as errors. No new syntax.
2. flowc accepts the `.` spellings and `impl Type { ... }` beside the old
   spellings.
3. flowc gains a mode that emits exact source edits for the old spellings.
4. The edits are applied to this repository, then to each repository that
   builds with Flow.
5. The old spellings warn for one release and then become errors. The `__`
   mangling lands in that release, because it changes the C names of exported
   symbols.

Steps 1 to 4 keep existing programs compiling. Each step is its own pull
request.

**Closed since:** the window of step 5 and the exported C names were answered
on 2026-12-29 and 2026-12-30. See "How long do the underscore spellings warn,
and do exported C names change?" above.

**Resolved:** 2026-12-27, by project direction.

### 2026-12-24: Type aliases in span elements for Rust bindings and C header (#2109)

**Context:** Flow programs can use `span<Alias>` where `Alias` is a type
alias or a unit. The C backend lowers this to `flowc_span_Alias`. The Rust
bindings and C header emitters rejected the span element with the unsupported
boundary type error, because the element check looked up only structs, enums
and extern types.

**Recommendation:** Resolve the alias chain in the span element check before
the named type lookup. An alias to a scalar, `bool`, unit, or non-generic
struct or enum is accepted. Rust writes the resolved element type in
`FlowSpan<T>`, and the C header writes the resolved `flowc_span_<ctype>
typedef`. An alias to a string, pointer, array, span, closure, generic struct,
extern type or alias cycle stops the emit with the existing unsupported
boundary type error.

**Answer (owner, 2026-12-15):** Accepted under the Rust FFI decision ("go
for it"). Issue #2109 tracks this slice.

### 2026-12-18: Type aliases and units in Rust bindings and C header (#2026)

**Context:** Flow programs can use `type Name = Base` and `unit Name` in
exported signatures. The Rust bindings and C header emitters looked up only
structs, enums and extern types, so these names failed with the unsupported
boundary type error. The C backend lowers a unit to `double` and an alias to
a C typedef of its base type.

**Recommendation:** Resolve alias chains to the underlying boundary type in
both emitters. Unit declarations map to `f64` in Rust and `double` in C. An
alias to an array maps to a pointer, matching the C backend's pointer
typedef. The resolver guards against an alias cycle with the existing
unsupported boundary type error.

**Answer (owner, 2026-12-15):** Accepted under the Rust FFI decision ("go
for it"). Issue #2026 tracks this slice.

### 2026-12-18: Opaque extern types in Rust bindings and C header (#2023)

**Context:** Flow programs expose opaque C handles with `extern type Name`.
The Rust bindings and C header emitters only looked up structs and enums, so
an exported function with `ptr<Name>` failed with the unsupported boundary
type error.

**Recommendation:** Find `extern type` declarations by name. In Rust, emit a
zero-sized `#[repr(C)]` struct with a private field and map `ptr<Name>` to
`*mut Name`. In the C header, emit the `typedef struct Name Name;` forward
declaration and use `struct Name*` for pointers. Reject a by-value opaque
type with the existing unsupported boundary type error, because it has no
size or layout.

**Answer (owner, 2026-12-15):** Accepted under the Rust FFI decision ("go
for it"). Issue #2023 tracks this slice.

### 2026-12-17: Zero-copy FFI buffer ABI in the C header (#2020)

**Context:** The generated Rust bindings always include the zero-copy FFI
buffer ABI (`FlowFfiLayout`, `FlowFfiBuffer`, the `FLOW_FFI_*` constants and
the inline helpers). The generated C header did not include it, so a C
consumer had to include `runtime/flow_ffi_buffer.h` by hand.

**Recommendation:** Emit the same buffer ABI section in the generated C
header behind the same `FLOW_FFI_BUFFER_H` guard as
`runtime/flow_ffi_buffer.h`. Both headers can then be included in any order
without duplicate definitions, and the generated header is self-contained.
The C header already includes `<stddef.h>` for `NULL`.

**Answer (owner, 2026-12-15):** Accepted under the Rust FFI decision ("go
for it"). Issue #2020 tracks this slice.

### 2026-12-17: Spans in Rust bindings and C header (#2018)

**Context:** The C backend lowers `span<T>`, `span<mut T>`, `span<T, N>` and
the `&[T]` / `&mut [T]` sugar to `flowc_span_<ctype> { T* data; int32_t len; }`.
The Rust bindings and C header emitters rejected every span, so a caller
could not use Flow libraries with span parameters or returns.

**Recommendation:** Map spans in both emitters to the C backend ABI. Rust
emits `#[repr(C)] FlowSpan<T> { pub data: *mut T, pub len: i32 }` when a span
is used and maps all span spellings to `FlowSpan<T>`. The C header emits the
guarded `flowc_span_<ctype>` typedef for each used element type before the
prototypes. Span elements that the C typedef cannot name (string, pointer,
array, nested span, closure, void) stop the emit with the existing
unsupported boundary type error.

**Answer (owner, 2026-12-15):** Accepted under the Rust FFI decision ("go
for it"). Issue #2018 tracks this slice.

### 2026-12-16: Rust ownership helpers on FlowFfiBuffer (#2012)

**Context:** The Rust FFI bindings decision (#1995) named Rust ownership
helpers as a later slice. The zero-copy buffer ABI (`FlowFfiBuffer`,
`FlowFfiLayout`, `try_borrow`, `try_own`, `layout_compatible`, `clear`) was
available only in `runtime/flow_ffi_buffer.h` and the Flow `FFIBuffer`
package, so a Rust caller needed hand-written declarations or a copy of the
layout rules.

**Recommendation:** Write the Rust mirror of the buffer ABI into every Rust
bindings file: `#[repr(C)] FlowFfiLayout` and `FlowFfiBuffer`, the
`FLOW_FFI_*` constants, and the helpers. `try_borrow` and `try_own` return
`Result<FlowFfiBuffer, i32>` with the C status code as the error and never
copy payload bytes. The C header keeps its inline helpers from the runtime
header. A test checks borrowed and owned handoff, pointer identity,
incompatible-layout errors, `clear`, and field sizes and offsets against the
C header.

**Answer (owner, 2026-12-15):** Accepted under the Rust FFI decision ("go
for it"). Issue #2012 tracks this slice.

### 2026-12-16: Rust bindings and C header in bundle mode (#2008)

**Context:** Issues #1995 and #1998 named imports and bundle mode as a later
slice. `flowc_emit --rust-ffi` and `--c-header` stopped when a program had
imports, while the C library build bundles the entry and its imports.

**Recommendation:** Read the entry module and its imports in C bundle order,
match `--export` names across modules, and take types from every module.
Take `@flow_api` declarations from the entry module only, because an
imported module's helper can be renamed in the C bundle.

**Answer (owner, 2026-12-15):** Accepted under the Rust FFI decision ("go
for it"). Issue #2008 tracks this slice.

### 2026-12-15: C header output for Flow C ABI exports (#1998)

**Context:** Issue #1995 added direct Rust bindings. C and C++ callers, and
Rust projects that use bindgen, still need declarations for the same exports
and `#[repr(C)]`-compatible layouts. The owner asked to continue with the
later slices named in that decision.

**Recommendation:** Add `FLOWC_EMIT=c-header` and `flowc_emit --c-header`
to the same module, sharing the export and type validation.

**Answer (owner, 2026-12-15):** Accepted as the next slice under the
2026-12-15 Rust FFI decision. Issue #1998 tracks it.

### 2026-12-15: Rust FFI bindings from Flow C ABI exports (#1995)

**Context:** A Rust crate that calls a Flow library needs declarations for
`flow_export_<name>` aliases and `@flow_api` functions plus matching
`#[repr(C)]` struct and enum layouts. Today they are written by hand or
through a C header and bindgen, and there is no C header emitter.

**Options:**

1. Generate Rust bindings from the Flow AST on the C path with a new mode
   in `flowc`.
2. Generate them through MLIR. The MLIR emitter has no stable exported-ABI
   view; the exported symbols and runtime linkage still come from the C
   backend.
3. Emit a C header first and call bindgen from the build.

**Recommendation:** Option 1. The C ABI owns symbol names, struct layout,
enum wrappers and parameter ABI, so one generator on the same AST keeps a
single owner and needs no LLVM tools.

**Answer (owner, 2026-12-15):** Accepted ("go for it"). Issue #1995 tracks
slice 1. It adds `compiler/src/rust_ffi.flow`, `flowc_emit --rust-ffi`
(`FLOWC_EMIT=rust-ffi`) and `tests/scripts/rust_ffi.flow`. Unsupported
boundary types and overloaded exports fail with a line-numbered error.
Imports and bundle mode, a C header emitter, and Rust ownership helpers are
later slices.

### 2026-12-13: Flow 3.0 candidate surfaces: accept the recommended set?

**Context:** [The 3.0 preparation page](roadmap-3.0.md#decision-packet-2026-12-13)
listed five candidate surfaces. One carried a recorded decision: orchestration
is library first (2026-10-07). The other four waited for an owner answer
before any parser or checker work could start, and three of them depend on
each other in a fixed order.

**Recommendation:** a decision packet on the page gave one recommendation
per candidate, with the smallest real slice and its cost.

**Answer (decided 2026-12-13):**

- `orchestrate`: the 2026-10-07 library-first record stands. No 3.0 syntax.
  The next slice is a `Plan` value in `std.orchestrate`, so a composition can
  be printed and tested as a graph.
- `deploy` partitions: accepted for 3.0. The target-capability table and the
  partition grammar come first, and the checker follows them. The grammar
  design is the next document on this page's queue.
- `profile`: accepted as the manifest form. `flow.toml` gains
  `[build] profile`, read from the nearest manifest above the program, and a
  `--profile` that disagrees with it is an error. Per-partition profiles wait
  for the `deploy` grammar.
- `equation` systems: accepted at stage 0 in Flow Numerics, as typed
  residuals and derivative nodes. Parser work stays out of 3.0.
- `twin`: deferred to 3.1. A twin is a deploy partition plus a simulate
  partition plus a sync clause, so it reopens after `deploy` lands.

### 2026-11-30: Contracts for compiler research experiments (#1668)

**Context:** The research initiative needs explicit legality, effects,
numerical, evidence, timing, resource, target, and report contracts before
adding more optimizer experiments. The first work remains opt-in and does not
change Flow semantics or production compiler defaults. See the
[representation-aware design](../design/representation-aware.md#initial-experiment-contracts-1668).

**Answer:** Use typed, interoperable projections with source identity and
provenance. Start optimizer experiments on restricted typed FIR-G. Default to
bit-exact observable behavior. Preserve effect order and treat incomplete
effect summaries as unknown barriers. Require a named numerical model and
error bounds for floating-point transformations. Keep proofs, empirical
tests, cost estimates, measurements, and WCET claims as separate evidence
types. Bound search and use deterministic source fallback. Keep report schema
1 experimental until a separate public API review. Start equality saturation
on pure FIR-G and ISA generation on a small virtual target. Treat external
proposals as untrusted input and validate them before selection or execution.

Production guarantees require implementation review by a human CODEOWNER and
independent evidence for the stated domain and assumptions.

**Resolved:** 2026-11-30, by project direction.

### 2026-11-29: Sofia solver IR: library builder API, no parser syntax (#1650)

**Context:** The Sofia-class engine needs a serializable solver IR for inputs,
outputs, assignments, loops, code blocks, staged RK methods, time-dependent
boundary updates and source terms. The `sofia_ir` library builder API shipped
in #1703 as experimental.

**Options considered:** Add dedicated parser syntax, keep the standard-library
builder API, or ship the builder first and add syntax later.

**Answer:** Keep the solver IR as the experimental `sofia_ir` library builder
API. Do not add `@physics` or `field` parser syntax as part of #1650. Keep its
names and behavior experimental while the physics and use cases are being
validated. A future syntax proposal needs a separate design review backed by
concrete repeated use cases and a specified grammar.

**Resolved:** 2026-11-29, by project direction.

### 2026-10-10: Stores through unbounded pointer parameters

**Context:** PR #1472 follows issue #684. A function with a declared
lifetime domain can store a frame-local reference through an unannotated
pointer or span parameter. The callee cannot establish how long the
caller-owned pointee remains live.

**Answer:** Reject that store when the value contains a reference rooted in
the writing frame. An explicit field `@lifetime(D)` contract permits the
store when `D` is the same or shorter-lived than the writer. This applies
to field stores and whole-composite assignment through the parameter.

**Resolved:** 2026-10-10, decided by the project owner.

### 2026-10-08: AST parse cache: how far should flowc distrust its own cache directory? (#736)

The user cache directory stays trusted as #1345 set it. Records carry a
payload checksum and a size cap, so a torn or corrupt record is a miss and
is re-parsed. No ownership or mode checks on the directory and no
`O_CREAT|O_EXCL` writes. #1402 implements this (record schema 2).

**Resolved:** 2026-10-08, decided by the coordinator with the owner's
delegation.

### 2026-10-08: RT summary cache: may a stored snapshot skip RT checks? (#765)

**Context:** PR #1355 considered a persistent summary cache under
`$FLOWC_RT_CACHE_DIR` or `~/.cache/flow/rt/`. Skipping Stage-A RT consult on
stored snapshots introduced trust concerns across compiler versions and
shared directory paths.

**Answer:** Option 1 adopted. No persistent RT cache is stored. The
refinement relation remains a pure function in the compiler. Serialized RT
and lifetime summaries fail closed with framing and range validation. Issue
#765 is closed.

**Resolved:** 2026-10-08, landed in PR #1355 and issue #765 hardening.

### 2026-10-08: Is Flow 1.0.2 still released?

**Context:** Issue #760 tracked a 1.0.2 patch release over Stable 1.x.
`VERSION` on main is `2.0.0`, the newest release is `v1.0.1`, and no
frozen 1.x maintenance commit exists to qualify. The Python compiler and
the Python host that the 1.0.2 qualification notes relied on are deleted
from main, so a release cut from main is not a 1.x patch. Issue #652
listed 1.0.2 publication as its last acceptance box.

**Answer:** 1.0.2 is superseded by 2.0. No 1.0.2 tag or release is
made. #760 is closed, with each of its items mapped to the 2.0 work or
to the pull request that delivered it. #652 is retargeted to the 2.0
release: qualification, RC promotion and Homebrew apply to `v2.0.0`.

**Resolved:** 2026-10-08, decided by the coordinator on the project
owner's behalf.

### 2026-10-08: GPU descriptor mismatches: compile time or run time?

**Context:** Issue #811 asks that resource format/access and
vertex/fragment interface mismatches be compile-time errors. After #1405
the descriptor structs in `lib/stdlib/gpu_resource_types.flow` and
`gpu_stage_codegen.flow` were checked only by library validators when the
program ran. Moving the checks into flowc changes what programs compile,
so it needed a design decision (AGENTS.md).

**Answer:** Texture format, access and stage-interface mismatches are
compile-time type errors in flowc when the descriptors are compile-time
constants (fields that fold through literals, module consts, integer
operations, record updates and immutable `let` bindings). The rules are the
library validators, applied by `compiler/src/sem_gpu.flow` with codes
`GPU001` to `GPU062`. The runtime validators stay as the backstop for
descriptors built at run time. Only the library's own structs are checked.
See [GPU descriptor errors](../gpu/descriptor-errors.md) and
LANGUAGE_SPEC §10.6.1.

**Resolved:** 2026-10-08, decided by the coordinator with the project
owner's delegation.

### 2026-10-07: Flow 3.0 Structural Orchestration Algebra: syntax or library?

**Context:** Issue #723 proposes syntax-native orchestration. PR #1393
overloads `>>` by operand type: integer shift for integers, orchestration
sequencing for other operands, and `>> { ... }` for fan-out. Its type
check falls back to unknown, and its description claims parser and C
lowering changes that the diff does not contain.

**Answer:** Not accepted in this form. Overloading `>>` by operand type
gives one symbol two meanings decided by inference, so a mistyped shift
silently becomes orchestration. Orchestration starts as a library:
`std.orchestrate` combinators (`seq`, `fanout`) with no new syntax.
Syntax is decided later from real use. If syntax is added, it uses a
dedicated operator or keyword, never `>>`. #1393 is closed; #723 stays
open. See the
[Flow 3.0 tracker](flow-3-0-feature-request-tracker.md#orchestration-library-first).

**Resolved:** 2026-10-07, decided by the project owner.

### 2026-10-07: Lifetime domains: `request` and `persistent` (Axiom §7)

**Context:** [lifetime-domains.md](../language/lifetime-domains.md)
listed `request` and `persistent` as unimplemented with no position in
the domain order. PR #1369 (issue #679) adds them.

**Answer:** Accepted. The lattice is
`callback < frame < request < session < application < persistent`.
`request` may allocate and is not `@rt_safe`. `persistent` is the
outermost domain and outlives the process. Follow-up #1421, decided by
the project owner on 2026-10-07: yes, a value stored in `persistent` must
be TransportSafe (the trait from #1340), and the checker names the field
or element that carries the reference.

**Resolved:** 2026-10-07, decided by the project owner.

### 2026-10-07: `@lifetime(D)` on struct fields and rule LD5

**Context:** The 2026-08-06 entry covers `@lifetime(D)` on functions and
module statics only. PR #1358 (issue #684) propagates domains through
struct fields and collections, adds `@lifetime(D)` on a struct field as a
contract, and adds rule LD5.

**Answer:** Accepted. `@lifetime(D)` is allowed on struct fields as a
contract, together with rule LD5. #1358 merges after #1369.

**Resolved:** 2026-10-07, decided by the project owner.

### 2026-10-07: Last-use moves without a `move` keyword or COW

**Context:** Issue #696 asks for value semantics with compiler-inferred
move defaults. PR #1354 recorded three options: conservative last-use
lowering, a `move` expression with use-after-move errors, or inferred
copy-on-write and implicit sharing.

**Answer:** Option 1. There is no `move` keyword and no copy-on-write or
implicit sharing. A move is inferred only at a proven last use of a
uniquely owned function-scoped local or by-value parameter. Observable
value semantics are unchanged: the move is a pure optimisation. #1354
merges after #1367.

**Resolved:** 2026-10-07, decided by the project owner.

### 2026-10-07: Public type reflection API and its stability tier

**Context:** Issue #775 asks for stable type identity and reflection for
cross-target runtime schemas. PR #1365 adds the `@schema_revision(N)`
attribute, `type_member_count<T>()`, `type_member_table<T>()` and the
per-target `type_sizeof_*`, `type_alignof_*` and `type_layout_*` names for
native64 and wasm32.

**Answer:** Accepted. These names become public API at Experimental
stability. They are registered as `experimental` in
`stability/surfaces.json` so they can change before a 1.x review.

**Resolved:** 2026-10-07, decided by the project owner.

### 2026-10-07: Linux release qualification policy

**Context:** Issue #652 needs a rule for what qualifies a Linux release
and which run is the authority. PR #1399 adds source archive
qualification and Debian packaging.

**Answer:** Policy accepted. Qualification is local and checksum-gated.
The `.deb` is reproducible, source-built from a pinned commit with
`SOURCE_DATE_EPOCH` and root ownership. Hosted CI is not qualification
authority. Linux arm64 is explicitly unqualified. Conditions before
merge: the PR's three shell scripts become Flow tools that use
`std.process`, with callers and docs pointing at `flow tool ...`, and
one real qualification run on Linux with the real flowc (on the CI VPS,
runner `vps-linux`) is recorded in the PR.

**Resolved:** 2026-10-07, decided by the project owner.

### 2026-08-11: Multi-implementation selection beyond sort (#147)

**Context:** The cost-based selector in `plan_selector.py` is construct-agnostic.
`ordering_plans.py` registers sort and search. The issue asks for the same
mechanism to cover non-sorting transforms (DSP, ML, numerics) with a
constraint vocabulary (`require` / `prefer`).

**Decided:**
1. **Implementation declaration** stays a stdlib registry, not a new
   syntax block. Each construct registers `Implementation` objects via
   `register()`. `src/flow/general_plans.py` registers `matmul` (naive vs
   blocked) and `reduce` (sequential vs parallel_tree).
2. **Constraint vocabulary** lives in `src/flow/constraints.py`.
   `require(memory < N)` becomes `require_memory_bytes = N` in the Facts
   data dict. `prefer(parallel)` becomes `prefer = "parallel"`.
   Implementations check these in their applicability predicates and
   cost models. The selector itself does not know about constraints.
3. **Surface syntax** for `require` / `prefer` is attribute-based:
   `@require(memory < 4096)`, `@prefer(parallel)`. The parser is in
   `constraints.py` but not wired into the compiler. The compiler
   builds Facts programmatically today. Wiring the attribute form is a
   follow-up once the cost IR has real units.
4. **Two constructs, two implementations each, constraint flips choice:**
   - matmul: naive (small n) vs blocked (large n). `require(memory < 4096)`
     flips large n back to naive.
   - reduce: sequential (small n) vs parallel_tree (large n).
     `prefer(parallel)` flips small n to parallel_tree.
5. **`--explain`** works for any construct. The report includes
   matmul and reduce selections with the same format as sort.

**What stays parsed-only:** `prefer` for objectives other than `parallel`
(latency, energy, memory) is parsed but does not bias the cost model yet.
The cost IR has one dimension (estimated element operations). Real units
need a target model.

**Resolved:** 2026-08-11. Implemented in `general_plans.py`, `constraints.py`,
and test suite.

### 2026-08-07: Heterogeneous FIR-G compiler architecture

**Context:** Design for FIR-S -> FIR-G -> FIR-M with GPU/MLX analysis and learned
optimisation (MLGO-style profitability only). See [fir-g.md](fir-g.md).

**Options:**
1. Bolt ML onto existing AST walkers
2. Introduce dense-ID FIR-G as first-class IR; CPU analyses first; MLX later
3. Jump straight to MLX-in-core / C++ rewrite

**Recommendation:** (2). Phase order locked in fir-g.md. Correctness stays
deterministic; ML only for profitability. Dual C/MLIR/WASM backends remain.

**Resolved:** 2026-08-07. Phases 1-4 landed in Flow alongside existing
emitters (`flow fir-g`, measured routing, opt candidates).

### 2026-08-06: Lifetime domains: annotation-only or `domain` blocks in v0?

**Context:** Issue #148 asks for `callback` / `frame` / `session` /
`application` as a first-class memory model, and leaves the v0 surface open:
annotations on declarations, or a `domain frame { ... }` block that implies an
arena reset at the block's end.
([lifetime-domains.md](../language/lifetime-domains.md))

**Options:**
1. Annotation-only: `@lifetime(D)` on a function and on a module static.
   Reuses the existing decorator grammar, no parser work beyond a new
   attribute name, and a value takes its domain from its allocation site.
2. `domain frame { ... }` blocks: nicer at the frame boundary because the
   reset is implicit, but it needs new grammar, a new scope kind, and a
   decision about what a domain block means when nested or when it contains
   a `return`.
3. Both.

**Recommendation:** Option 1 for v0, shipped. `@lifetime(...)` parses on
functions, statics and struct fields; the five rules (LD1 escape to a
longer-lived static, including through composite storage, LD2 escape by
return, LD3 allocation discipline, LD4 call ordering, LD5 field-declared
domains) are enforced by the type checker. Block sugar is listed under
Future work with `frame_begin` / `frame_end` as the explicit form it would
expand to. Field annotations are issue #684.

**Resolved:** 2026-08-06 (annotation-only v0); field contracts landed 2026-10-05.

### 2026-08-06: Declarative ordering: Phase 2 selector and new surface

**Context:** Phase 2 shipped (#144, #145, #146, #147). A cost-based selector
picks among six sort lowerings and two search lowerings; ordering provenance
carries sortedness and integer-range facts through straight-line code;
`--explain` prints every decision. Measured payoff in
`benchmarks/ordering/RESULTS.md`.

**Decided:**
1. **Float ordering**: IEEE 754-2008 totalOrder for sort / unique / find;
   arithmetic comparison stays IEEE. Rationale in `docs/language/ordering.md`.
   Supersedes the NaN-before / NaN-after question in #144.
2. **New surface**: two additions, both pipeline-position only:
   `xs |> find(t)` (index of the first match under the same total order, or
   `-1`) and the `general` sort policy (pin the general plan, ignore hints).
   `find` is claimed only after `|>` and only when followed by `(`, so an
   ordinary `find(...)` call is untouched.
3. **Cost vocabulary**: one dimension, estimated element operations, plus a
   single hard resource budget (256 KiB of compiler scratch). `require` /
   `prefer` and a `supports cpu / simd / gpu` axis wait for a cost IR with
   real units.

**Resolved:** 2026-08-06 for selector and new surface. Four Phase 1 semantics
questions remain open under Open Questions.

### 2026-08-05: `gfx_run`: callback vs block sugar?

**Context:** Pattern adoption ([pattern-adoption.md](pattern-adoption.md)) wants
to kill the repeated poll/esc/clear/present loop in every gfx demo. Two sketches:

**Options:**
1. Stdlib/runtime callback: `flow_gfx_run` + user `flow_gfx_frame(g, frame) -> i32`
   (works today; slightly awkward naming).
2. Block sugar: `gfx_run(g, max_frames: N) { ... }` (nicer; needs parser/lowering).
3. Both: A now, B later when frame blocks exist.

**Answer:** Option 3 (shipped MVP): `gfx_frame_pump` for inline loops;
`flow_gfx_run` / `gfx_run` calling weak-overridable `flow_gfx_frame`. Block
sugar deferred.

**Resolved:** 2026-08-05.

### 2026-08-05: `represent phase_portrait`: language form or stdlib trail helper?

**Context:** Lorenz north-star wants `represent phase_portrait(x, z) { trail ... }`
inside a `flow`. We already have `represent linear`.

**Options:**
1. Full `represent phase_portrait` lowering (ring buffer + window + maps).
2. Stdlib-only `portrait_trail_*` helpers; keep `represent` for linear/analysis.
3. Hybrid: stdlib trail now; grammar sugar later that expands to helpers.

**Answer:** Option 3. Lorenz uses `flow` + trail in `main`; grammar sugar later.

**Resolved:** 2026-08-05 (MVP stdlib trail helpers shipped).

### 2026-08-05: LQR n>2: stdlib first or extend `dsys`?

**Context:** Cartpole control reimplements 4x4 Riccati because dynamics DSL is n=2.

**Options:**
1. Stdlib `lqr`/`dare` over LAPACK/Accelerate; DSL stays n=2 until matrix literals mature.
2. Extend `dsys`/`analyze`/`lqr` to arbitrary n in the DSL immediately.
3. Codegen-only for fixed n=4 cartpole (one-off).

**Answer:** Option 1 selected. General, dogfoods BLAS, and unblocks cartpole
without rushing DSL matrix codegen. Discrete LQR helpers implemented in
`lib/stdlib/dynamics/lqr.flow` (`dlqr_diag_q_scalar_u` up to n=8).

**Resolved:** 2026-08-05.

### 2026-08-05: Field / laplacian: stdlib MVP or grammar card?

**Context:** `heat_diffusion.flow` is nested Euler; vision wants
`T evolves as alpha * laplacian(T)`.

**Options:**
1. Stdlib `laplacian_1d` + ordinary `flow` over array-backed state (no new keywords).
2. Full `field` / `boundary` grammar from north-star.
3. Defer until after Lorenz/`gfx_run` land.

**Answer:** Both shipped. Option 1 landed as stdlib `laplacian_1d` in
`lib/stdlib/dynamics/pde.flow`. Option 2 landed as the Field DSL preprocessor
in `compiler/src/field_dsl.flow` supporting `field T : f64[N] on Line` and
`T evolves as laplacian(T)`.

**Resolved:** 2026-08-05.

### 2026-08-05: Self-hosting cutover: when does `flow` drop Python?

**Context:** Plan in `docs/project/self-hosting.md`. Stage-A `flowc` exists
as a bootstrap; production is now `flowc` (`src/flow/` is deleted).

**Options:**
1. Hard cutover after Phase C parity suite green (recommended).
2. Soft forever dual-host (`FLOW_HOST=python|flowc`) with no deadline.
3. Freeze Python features and only grow `flowc` (slow user-facing velocity).

**Answer:** Soft dual-host launched initially, followed by hard cutover.
Python compiler `src/flow` deleted, Stage-A `flowc` is the only compiler.
`FLOW_HOST=python` returns an error.

**Resolved:** 2026-08-05 (soft cutover); Phase D hard retirement completed.

### 2026-08-04: Dynamics DSL namespace style

**Context:** Top-level bare keywords `dsys` / `horizon` / `sense` / `ga` /
`analyze` / `closed` collide with ordinary identifiers and the vision-layer
`analyze Name { }` form. Editors need a clear namespace for IntelliSense.

**Options:**
1. Additive `dyn.` / `dynamics.` prefixes + `dynamics { ... }` block (bare forms kept)
2. Require namespace only; deprecate bare keywords
3. No syntax change: IntelliSense-only labeling

**Answer:** Option 1 shipped. Bare forms remain; prefer namespaced forms in new
code. See `docs/language/dynamics-dsl.md` section Namespaces and
`examples/dynamics/ga_dsys_namespaced.flow`.

**Resolved:** 2026-08-04.

### 2026-08-04: Concurrency vs Go: Phase 2 priorities

**Context:** Phase 1 shipped ([docs/language/concurrency-vs-go.md](../language/concurrency-vs-go.md)):
real channels, WaitGroup wait, TLS effect handlers, `parallel for`->OpenMP,
`ThreadedAsync` over pthreads. (Later the same day: `select2`, FiberAsync M:N,
asm fctx, `NetpollAsyncIO`. Delimited continuations / N-way `select` pending.)

**Options:**
1. Continuations + fiber scheduler next (true effects-native async)
2. `select` + generic channels next (Go API parity)
3. Go-comparison benchmarks next (credibility before more runtime)
4. Real `AsyncIO` (kqueue/epoll) next (server path)

**Answer:** Option 3 then 1. Measure channel/ping-pong and parallel-for
vs Go before inventing fibers; keep effect surface stable. Flow wins ping-pong
and fan-out vs Go ([replace-go.md](../language/replace-go.md)). Follow-ups
shipped: `select4`, fiber-park IO, HTTP microbench, `FLOW_RACE=1` hooks,
`flow_cont` scaffold.

**Resolved:** 2026-08-04.

### 2026-08-04: Effect-row typing vs soft defaults

**Context:** Unhandled effect ops originally returned zero / no-op (documented
"safe defaults"). Interim opt-in abort shipped: `FLOW_STRICT_EFFECTS=1` and
`--strict-effects` (see `docs/effects-showcase.md`).

**Options:**
1. Keep soft defaults as language default; rows later; strict via env/flag
2. Flip default to fail-loud; soft defaults only with an explicit pragma
3. Effect-row typing on signatures (Koka/Unison style): reject unhandled at compile time

**Answer:** Phase 1 enabled compile-time unhandled effect errors via a
lexical handler stack in the type checker. Phase 2 added effect row signatures
(`function f() -> T with E1, E2`). Phase 3 added first-class row types.
Stable compilation and runtime fail loudly by default. Setting
`FLOWC_PERMISSIVE_EFFECTS=1` while compiling and `FLOW_PERMISSIVE_EFFECTS=1`
while running retains the legacy zero/no-op behavior.

**Resolved:** 2026-08-04.

### 2026-08-04: Self-hosting bootstrap strategy

**Context:** Started `compiler/` (`flowc`): Flow lexer + subset parser that
runs under Python host. Next phases: syntax expansion, then backend.

**Options:**
1. Heterogeneous: Flow front-end, keep C/MLIR codegen in Python until Flow
   can emit C to compile itself.
2. Stage-A C emitter in Flow: subset->C in Flow; compile `flowc`, then `flowc`
   compiles larger `flowc`.
3. Interpreter first: Flow AST interpreter for dogfooding before codegen.

**Answer:** Option 2 adopted. Stage-A C emitter written in Flow. The compiler
self-hosts and reproduces identical fixed-point C output (`gen1.c == gen2.c`)
with no Python dependency.

**Resolved:** 2026-08-04.

### 2026-08-04: Ecosystem packages: registry vs stdlib

**Context:** Seeded `json`, `toml`, `http`, `sqlite` under `registry/packages/`
so apps pull them with `flow add` / `flow.toml`. Stdlib owns POSIX,
collections, audio, gfx, concurrency.

**Options:**
1. Keep app-facing libs in the registry; stdlib stays language/runtime primitives
2. Graduate mature packages into `lib/stdlib/` / `std.*` once stable
3. Dual-publish (stdlib re-exports registry)

**Answer:** Option 1 adopted. App-facing libraries live in `registry/packages/`
resolved by `tools/pkg_sync` / package manager (PR #989). Standard library owns
language and runtime primitives.

**Resolved:** 2026-08-04.

### 2026-07-28: Allow hyphens in `import` module paths / symbol lists?

**Answer:** Implemented Option 1, plus one additional low-risk change
discovered while verifying it end-to-end:

1. `_parse_module_path` / `_parse_import_symbol_list` route through
   `_parse_dashed_identifier()` helper that merges `IDENTIFIER (- IDENTIFIER)*`
   runs into one dashed name (`Group-inv-unique`, `inv-unique`). Scoped to those
   two grammar productions only. MINUS has no other meaning in an import
   path/symbol-list position, so ordinary subtraction elsewhere is untouched.
2. Parsing alone was not sufficient to unblock the corpus: `import_symbols`
   are validated for existence in `ModuleResolver._validate_import_symbols`,
   and the cited hyphenated names (`inv-unique`) never match a real declaration
   (declarations are always named by claim path, e.g. `«Group» «inverse» «is unique»`;
   no Flow declaration name can itself contain a hyphen). This list is
   citation-only. It does not gate which declarations get pulled in
   (`all_declarations` includes every transitively-imported declaration
   regardless of the symbol list), so skipping the exists/exported checks
   specifically for symbol names containing a hyphen is safe: it only affects
   the legal hyphenated-citation syntax, never a real (non-hyphenated) imported
   binding, so existing typo detection is unaffected.

Verified with `triage_verify_failures`: 43 of the 56 files tagged purely
"hyphenated import path/symbols" transpile cleanly with zero regressions.

**Resolved:** 2026-07-28.

### 2026-07-28: Package registry design

**Answer:** Defer + design doc. No central registry until 3+ real third-party packages; git/path deps are the supported path. See [docs/project/package-registry.md](package-registry.md).

**Resolved:** 2026-07-28.

### 2026-01-09: Web Playground Debugging Support

**Context:** The web playground exists (`docs/playground/index.html`) but lacks debugging capabilities.

**Options:**
1. Source maps + breakpoints
2. Step-through interpreter in the playground
3. Print-based debugging only

**Answer:** Option 2 adopted. Visual step-debugger targeted via wasm playground.

**Resolved:** 2026-01-09.

### 2026-01-09: Parser `ptr[0].field` Syntax

**Answer:** Fix the parser. Unified postfix chaining shipped (parser + C codegen). Ring buffer, memory pool, hash table, 2048, tetris, csv_parser, flowdb recovered.

**Resolved:** 2026-07.

### 2026-01-08: Should we use `let mut` or `var` for mutable variables?

**Answer:** Use `let mut` - matches Rust, explicit about mutation.

**Resolved:** 2026-01-08.
