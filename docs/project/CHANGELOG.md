# Changelog

All notable changes to FLOW will be documented in this file.

Changes since the last release are also in `changelog/` in the repository, one file each.

## Unreleased

## [3.0.0] - 2027-01-02

Flow 3.0.0, with compiler 0.13.0. Read the next section before you upgrade. Some programs that
built with 2.1 now stop at an error, and some compute or print something else.
[Moving from 2.1 to 3.0](migrating-to-3.0.md) shows each change.

### What may need a change in a program

- `flow run`, `flow compile`, `flow build` and project tests stop at a type error. They used to warn
  and build. `--lenient`, `FLOWC_LENIENT=1` or a `# flow:lenient - reason` line in the first five
  lines of a file brings the warning back.
- The underscore spellings of a path are errors (#2184). `Color_Red` is written `Color.Red` and
  `Point_new(...)` is `Point.new(...)`. `flow tool path_migrate --write --dir DIR` rewrites them.
- `"${expr}"` in a string is now the value of the expression. Write `$${` for a literal `${`.
- Unsigned arithmetic wraps in its own type (#2541). With `a: u8 = 200` and `b: u8 = 100`,
  `a + b > 250` is now false. To join bytes, cast first: `(hi as u32) << 8`.
- The checker refuses more mistakes: a function that can end without a `return`, a `match` arm that
  names a variant the enum does not have, a mixed array literal, and a read after `free` in straight
  line code.
- A number in a type's arguments is part of the type, so `Stream<f32, 44100>` is not
  `Stream<f32, 48000>` (#2766).
- `flow` exits 2 for an unknown command, and package commands exit 1 when they fail.

### What is new

- Language: methods on `impl` types, `dyn Trait`, `x is .Some(_)`, tuples, typed failures with
  `fails` and `try`, struct field defaults, string interpolation and `match` as a value.
- Standard library: `std.list`, `std.map`, `std.str`, `std.csv`, `std.blake3`, `std.byte_dfa` and
  `std.widgets`.
- Commands: `flow lint`, `flow build` with release options, and `flow compile --tune`.
- DSP: `@fir` and `@biquad` declarations write streaming filters.
- Speed: an unchanged program reruns without the C compiler. Modules are emitted in parallel and
  reused between builds.
- Windows: the runtime links natively for C and MLIR builds.

### Known problems

- A build of one file on the C backend can still take the first overload that fits when an argument
  is a conditional, an integer under 32 bits or arithmetic under 64 bits (#2842).


- macOS: `flow` no longer runs `cc --version` through Apple's stub on every
  build, which cost about 25 ms (#2593).
- Every element of an array literal is type checked. Only the first was, so
  `[1, "x"]` was accepted as an array of `i32`.
- C backend: `x in a` looks at every item of an array parameter. It looked at the first two of five `i32`
  (#2517). `in` on strings compares their text, and takes spans, slices and literal lists.
- C backend: `for n in [3, 42]`, `let c = s.v` of an array field, `let e = ys` of a span, and an array field
  read through `let q = &s` compile.
- DSP: `@fir_bank`, `@biquad_bank` and `@chain` take span signals, plain or `distinct type` (#2766).
- DSP: `@biquad` now refuses an input and output of different `distinct type`s, as `@fir` does.
- DSP: `@biquad` and `@biquad_bank` declarations are held as a verified node too, printed by
  `FLOW_DSP_DUMP=node` (#2767). The emitted code is unchanged.
- Benchmarks: the Blood pair harness records the commits, the time and the
  instructions of both sides. The Blood comparison workflow also has CSV, SHA-256, BLAKE3
  and JSON lines rows for WebAssembly.
- Verification: `flow tool vs_bool_theorem` checks a claim under an assumption,
  written `if A { therefore C }`, and refutes an assumption that no
  assignment satisfies. See `docs/third-party/flow-verify.md`.
- Programs that import the standard library and open a window run on the documentation pages. The window takes the
  keyboard and the mouse, and Run becomes Stop while it is open. The browser interpreter also gained the `rk4`
  solver, variables of the file, the `sinf` family, and strings read as bytes. A program that computes every pixel
  of a large window still needs the compiler, and the page says so.
- The build cache sweep now removes old check records (`.check`) too. A new
  page lists every build cache, its key, its hits and its misses (#2593).
- `flow audio` and `flow test` look for the program where `FLOW_BUILD_ROOT` put it. Homebrew and Nix
  installs set that variable, and both commands failed there.
- `tools/build_trials` times a build on two trees and records commits, machine and every row (#2593).
- The job counts of the runtime and split builds never exceed the cores, and drop when memory is short (#2593).
- Standard library: `std.byte_dfa` finds a set of literal strings, 16
  positions at a time with byte shuffles, and gives
  the start, length and number of each match (`bd_lits_new`, `bd_lits_add`,
  `bd_lits_find`).
- An untyped `let` of `e?` or of an `if` value keeps the wide type.
- The ends of a `for` range are read once, and calls in operands, arguments,
  fields and compound targets run once, from left to right.
- A product or shift of plain numbers is worked out in the wanted 64-bit type.
- `f32` and `f64` arguments pick the matching math function.
- `let x = x + 1` reads the outer `x`.
- A number, bool, string or pointer declared without a value starts at zero.
- A module static may name constants. A function or constant of the program
  wins over a builtin or C name of the same spelling.
- These hold on C. The first six also hold on MLIR.
- A function named like a C library or POSIX function, such as `send`,
  `connect` or `write`, builds on both backends and no longer replaces the
  library's function at link time. It is emitted as `__flowc_libc_<name>`.
  `@flow_api` functions and `--library` units keep plain names.
- CLI: the cache of parsed files and emitted C stays under 1 GB, and only the newest
  compilers built from `compiler/src` are kept.
- C backend: a struct field can hold a `cfn` function pointer. The C for such a struct did not
  compile.
- Project: a visible change adds a file to `changelog/`, and `flow tool prepare_release` moves the
  files into the changelog at a release. `prepare_release` compiles again; it was refused by the type
  checker.
- `std.deflate` and the JPEG decoder build their code tables through spans,
  so a bad length in a file cannot write outside a table.
- The fast decode loops of `std.deflate`, its match loops and the baseline
  block loop of the JPEG decoder test a span once a turn over the bytes
  they read and write. Table entries stay unchecked.
- Compiler: `break` or `continue` outside a loop is named with its place, a
  constant without a type says how to write it, and under the strict default a
  name on its own line has to exist.
- `flow compile --tune PROGRAM -- ARGS` times a few C builds of the program
  and keeps the fastest for later compiles. See
  `docs/book/appendix-c-command-reference.md`.
- Standard library: `std.csv` looks for the end of a field 64 bytes at a
  time, and `csv_count` reads the same blocks. `csv_count_events` is the
  form that reads one event at a time.
- Standard library: `std.blake3` hashes four chunks at once when the input
  is longer than 4096 bytes. `blake3_one_lane` is the form with no lanes.
- Runtime: SHA-256 writes its rounds out sixteen at a time.
- Debugging: a generic function of an imported module keeps its file and
  lines, and `flow debug --break FILE:LINE` breaks there.
- Compiler: the checker reports a struct with two fields of one name, an enum with
  two variants of one name, and a struct that holds itself.
- `std.deflate` levels 6 to 9 file positions under 3 bytes for binary data
  and 5 for text. Output is smaller. The compressed bytes differ from the
  last release.
- Packages: a dependency with a `path` or `git` address installs from there,
  also when the standard library has a module of the same name.
- Compiler: a bundle takes up to 256 modules.
- Language: `dyn Trait` works across files. Declare the trait as `export trait`, and the types that
  implement it and the code that uses it can be anywhere (#2517).
- C backend: two files can each implement the same trait, and a trait method with no result can be
  called from another file. The C for both did not compile.
- Modules: two files can each have a private function of one name when one of them uses a form that is
  rewritten before parsing, such as `dyn Trait`. The C had both and did not compile.
- Language: `dyn Trait` with `&x as dyn Trait`, within one file.
- A bundle emits its modules in parallel by default, up to 8 jobs, never more than the cores or one per 256 MB free. `FLOWC_EMIT_JOBS=1` keeps one job (#2593).
- `flow` keeps the C of each module of a program and reads it back while the module, the signatures
  it sees and the compiler are unchanged. `FLOWC_EMIT_REUSE=0` turns it off, and
  `FLOWC_EMIT_REUSE=verify` emits every module and compares it with the stored C. A direct `flowc`
  run without a build id is unchanged. See #2377.
- Language: `x is .Some(_)` tests which variant an enum value holds.
  `x is Option.Some(_)` names the enum when two share a variant's name. See
  `docs/language/syntax.md`.
- Error columns after a nested generic call or a payload `match` are the
  columns of the source as written.
- A function that `fails` and lacks its closing `}` is a parse error. The compiler did not finish.
- DSP: the signals of `@fir` and `@biquad` can be `distinct type` spans declared in the same file, one
  per sample rate and channel count (#2766). The checker then refuses a buffer of another rate.
- DSP: the filter documentation states that buffers need only the alignment of their element type
  (#1993).
- DSP: `FLOW_FIR_REMARKS=all` lists every `@fir` form with its multiplies, state, stack and rounding,
  or why it is refused (#1993).
- Language: `@fir(...)` and `@biquad(...)` on a function with an empty body
  write streaming filters, with decimation, interpolation and, under
  `relaxed`, FFT convolution. `@fir(auto)` lowers a hand written filter loop
  of one exact shape. The C and MLIR backends compile the same loops. Results
  are those of the plain loop unless the attribute says `relaxed`. See
  `docs/language/fir.md`.
- Language: `@fir_bank`, `@biquad_bank`, `@fir_fixed`, `@oscillator` and
  `@chain`, the `transposed` and `ola` forms, and the `block=` and `memory=`
  options. Strict filters round every product, so x86-64 and AArch64 give the
  same bits. A literal biquad section that is unstable needs `unstable`.
- Language: `span<f32>` signatures on `@fir` and `@biquad`, `@oscillator(table)`,
  `hz=`, `target=` and the `mask` form. Short calls stay in vector lanes.
- DSP: `@fir` declarations are held as a verified node before their loops are written (#2767).
  `FLOW_DSP_DUMP=node` prints it. The emitted code is unchanged.
- CLI: `flow build` takes the options of `flow compile` and `--release`, and
  writes `build/<name>` in the project. `FLOW_BUILD_ROOT` still wins.
- CLI: `flow lint [FILE | DIR ...]` reports unused locals, imports and
  functions, a `let mut` that never changes and unreachable statements.
- `flow test --strict` in a project type checks the tests in strict mode
  whatever `FLOWC_LENIENT` says. `flow compile --backend=mlir --strict` now
  stops at a type error too.
- An imported function can be passed, returned and stored as a value.
- `let f = s.field` of a function field, and arrays of functions, work.
- An imported const array keeps its element type.
- A slice of a pointer plus an offset keeps the pointer's element type.
- A generic `&[T]` or `&mut [T]` parameter takes a fixed-size array or a span.
- A generic function may call generic functions, with the type arguments written or
  inferred, including itself and across modules.
- Generics: a function type can be a type argument, as in `Box<(i32) -> i32>` and
  `keep<(i32) -> i32>(twice)` (#2517). It did not parse. A field declared as `(T) -> T` in a generic
  struct now takes a function by name.
- Language: `impl<T> Type<T>` methods are called as `x.m()`, and a
  `T: Trait` parameter calls the trait's method of its type.
- Checker: a generic function is checked again with the types each call gives it (#2766). A wrong
  type, such as another `distinct type`, passed through a generic function used to be accepted. Bodies
  that use a generic struct or enum over the parameter are not covered.
- C backend: a lambda inside a generic function compiles. Each instance of the function has its own (#2517).
- A generic call takes its type from `&place`: `at(&arr[0], 1)[0] = 5` works without `at<i32>`.
- Generic types: a method can be called on the result of a call or on an array element, as in
  `make().add(2).get()` (#2517). It was reported as an undefined function.
- A generic may return `Option.Some(x)` or `Result.Ok(x)` of its type parameter on
  MLIR, and C reads the payload with that type.
- Compiler: a span of a type parameter and a generic struct that points to
  itself build on C. Both named a type that C had not seen.
- Homebrew: `brew uninstall flow` and `brew upgrade flow` delete all of Flow. The formula made one folder
  read-only, and Homebrew could not empty it.
- An `if` used as a value takes `elif`.
- Language: methods of another module's `impl` are called as `x.m()` on C
  too, also on a value no type is written for.
- Language: methods of `impl Type` are called as `x.m()`, with `self`, `&self`
  and `Self`. A function named `m` still wins. An `impl` block may sit on one
  line.
- Compiler: an import cycle is reported with the modules in it.
- C backend: a number from a closure call, a generic call or a `for` variable
  inside a string is formatted as a number. It printed as empty or crashed.
- `${...}` in a string may hold braces, as in `${if n > 0 { 2 } else { 1 }}`.
  Such a string was printed as written.
- The JPEG decoder converts colour, upsamples and runs the row pass of the
  inverse transform in forms a baseline x86-64 build can keep in vectors.
  The pixels are the same.
- std.json_pull decodes a run of escapes, such as two newlines, without a new scan between them.
- Compiler: the last generic function of an imported module is emitted on C.
- A `let` with no annotation keeps the type of its value. Inside a `for` over `i64` bounds or a `match` arm, `let next = i + 1` was stored as an `i32`, and an `f64` became 0.
- `flow run` checksums the compiler sources once per command. It did so
  several times, and an unchanged program now reruns in about half the time.
- Compiler: a fixed array declared inside a loop no longer makes the C backend
  run without finishing.
- `println`, `+` and `${...}` of a loop variable or a name bound by a `match` arm use its own type. A variable of the same name in another function could decide it, and a number was then printed as text and crashed.
- The type checker reads the variable of a `for` over `i64`, `u64` or `u32` bounds as an `i64`.
- A generic function called with no type arguments takes them from a loop variable or an array element. Both were refused.
- `same(small + big)` with an `i32` and an `i64` calls `same<i64>`. It called `same<i32>` and cut the value. The same holds for an integer beside a float.
- C backend: an overloaded function can be called with a loop variable or with arithmetic such as `a + 1`. The C compiler refused the call in a bundle build.
- MLIR backend: a loop variable over `i32` bounds picks the `i32` overload. It picked the first one declared, a `string` one included.
- A `for` over `i64` or `u32` bounds has a 64-bit variable on both backends. Through MLIR, `i + 1` was cut to `i32`. Through C, a `u32` bound over 2147483647 counted in negative numbers.
- Language server: diagnostics are the compiler's own, on the text in the
  editor (`FLOWC_TEXT`).
- A `let` directly in a `match` arm may take a name the pattern binds. It was a C error.
- Language: a `match` can be an operand of a number `let` or an argument of a
  function of the file. `for x in xs[a..b]` works where the type of `xs` is
  written.
- A named array used as a row of a table is converted to the row type, on C
  and MLIR (#2517).
- MLIR: a function that only reads a const array is given the constant, so
  pointers into it are equal from call to call, as in C (#2729).
- MLIR: a program with imports gets the same semantic check as on C, so an
  assignment to an imported constant, a missing import name and unknown types
  are refused there too.
- Compiler (C backend): `-x` of an `i8` or `i16` value has the type of `x`. `-x` of
  an `i8` that holds -128 was 128, and is now -128.
- `./flow tool native_emit program.flow out` writes an x86-64 Linux executable without a C compiler,
  for a small `i32` subset of the language. It refuses anything else. See #2593.
- Standard library: `std.widgets` has labels, buttons, sliders, text fields
  and lists on the rectangles of `std.ui_layout`, and `std.widgets_window`
  joins them to a gfx window. See `examples/ui/widgets.flow`.
- Graphics: `gfx_text_input` gives typed and pasted text, following the
  keyboard layout. Widget text fields take it, and lists scroll with the
  wheel. Input methods for other scripts are not supported.
- Runtime: on a host with neither kqueue nor epoll, `poll_read` and
  `poll_write` no longer report a descriptor as ready after a sleep. They
  use `poll(2)`, and return an error where there is none.
- A fiber that waits on a descriptor is no longer woken by the leftover timer
  or descriptor event of an earlier wait.
- Types: a number in a program type's arguments, as in `Stream<f32, 48000>`, is now part of the type
  (#2766). It used to be dropped, so a 44100 stream was accepted where 48000 was asked for. Programs
  that mixed the two now fail to compile.
- Compiler: three spellings that still passed are now refused (#2184). A call after `|>` such as
  `4 |> Dial_new()`, written `4 |> Dial.new()`. A variant of an enum that carries values or has
  type parameters, `Shape_Disc(3)` and `Shape_Dot`. Build a value with `Shape.Disc(3)` and test it
  with `match` or `is`, in place of a `Shape { tag: ... }` literal. A spelling in a file that binds a variable
  under the type's name, where the error asks for the variable to be renamed. `x |> Type.fn()`
  now compiles, and `flow tool path_migrate --functions` rewrites piped calls.
- Compiler: a function marked `@flow_api` keeps its C name at every call, so the text a `flow`
  block expands to compiles again.
- The browser interpreter reads `Enum.Variant` and `Type.fn(args)`.
- `flow tool ecosystem propagate` without `--write` reports a package in the old spelling as
  pending and does not build it.
- Compiler: an underscore spelling of a path is now an error (#2184). `Color_Red` is written
  `Color.Red`, `Point_new(...)` is `Point.new(...)`, `first_i32(...)` is `first<i32>(...)` and
  `Sq_Shape_area(s)` is `Shape.area(s)`. This includes a function declared in `impl Type`.
  `FLOWC_OLD_PATHS=off` no longer does anything. `flow tool path_migrate --write --dir DIR`
  and `--functions` change the first two in the files that git tracks. A function declared in
  `extern` keeps its C name.
- CLI: `flow compile --symbol-key FILE` gives private functions opaque names
  in the C and CPU MLIR output, and `--strip` strips the executable. Off by
  default. This hides names and does not stop reverse engineering. See
  `docs/design/symbol-obfuscation.md`.
- A build of one file on the C backend calls the overload whose parameters
  match the argument types exactly. It took the first that fitted, so an
  `i64` could be cut to `i32` (#2842).
- C backend: the result of an overloaded call has the type of the function it calls in a build of one file too (#2842). `println(show(a))` crashed when the first `show` declared returns a `string`.
- C backend: a program's own `f32` function named like a maths function, such as `exp(x: f32)`,
  is called for an `f32` argument. The C function ran in its place.
- `flow add`, `install`, `info` and the project commands exit 1 when they
  report an error. `run` and `run-native` of a project exit 1 when the program
  exits nonzero.
- A name bound by a struct or list pattern, or by a `match` arm with a guard, uses its own type in `println`, `+`, `${...}` and field reads. A variable of the same name in another function could decide it, and the program then crashed or printed the wrong value.
- A `match` keeps the type of its value. An `i64`, `f64` or other value, and the parts a struct or list pattern binds, were cut to `i32`, so an arm could match the wrong number. A lambda also keeps the type of a loop variable or pattern name it captures.
- Language: an arm over a payload enum can have a guard, a nested pattern
  such as `Wrap.One(Shape.Rect(w, h))`, or a literal argument. A match arm
  can be one statement without braces. On the MLIR backend a guard now runs
  only when its pattern matched.
- CLI: a plain build links the window backend, SDL2, GPU audio and BLAS when
  the program calls them. The Vulkan example packages find their native
  sources.
- Two modules may each declare a private `const` or `struct` of one name. An
  exported name keeps its plain symbol.
- Queue keeper: the table of decisions is in the job summary of its workflow
  run. The `--status-issue` flag and the `Loop status` issue are gone. When
  the token may not enqueue, the output names the `QUEUE_KEEPER_TOKEN` secret
  the owner has to add.
- `flow check` accepts a cast from a refinement value to any number its base
  type casts to, such as `rate as f64`.
- `flow fir-g` reads programs that use refinement types.
- `let r: Rate = if c { a } else { b }` is an `if` value. Its `else` was read
  as the `else` of a checked conversion.
- `@derive(Json)` accepts a field of a refinement type. Reading a value that
  does not pass the type's check fails and leaves the field as it was.
- C backend: `%` of integers stays an integer when a float elsewhere in the file has the same name (#2808).
- Issues and pull requests can be reserved for the owner, for the owner's agents or for one named agent, or held for
  a discussion first. CI enforces the labels. `./flow tool issue_access` lists, claims and releases issues.
- `compiler/scripts/roundtrip.flow` compiles `cgen.flow` on its own again: a struct is declared before the one that points at it (#2732).
- `flow run`: a program that emits the same C as before runs the executable
  built last time, without the C compiler (#2593). `FLOW_RUN_CACHE=0` always
  builds. With MLIR, and for programs with local headers, native packages or
  graphics and GPU backends, every run still builds.
- The runtime library is compiled in parallel (`FLOW_RUNTIME_JOBS`, 4 by default), and a change to
  it emits and compiles only what it reaches. A change to a header of `runtime/` or to the C
  compiler's binary rebuilds the archive.
- The caches of emitted C, runtime objects and split build objects each stay under 512 MB.
- A split build (`FLOW_SPLIT_BUILD=1`) keeps an executable whose inputs did not change.
- Language: `for x in xs`, `xs[..b]`, `&=`, `|=`, `^=`, `<<=`, `>>=`, `'a'`,
  `0b1010` and `1_000_000`. A loop over a slice takes it by a
  name with its type.
- `flow run`, `flow record` and `flow jit`: two builds at the same time no longer share a half written
  `gfx_record.c`. It is written beside the old file and renamed.
- `flow test-scripts --jobs N` runs N test files at once.
- MLIR builds: `flow run` and `flow build` with `--backend=mlir` run the two vector passes only for a
  module that has vectors (#2593). On the compiler's driver this took `mlir-opt` from 4.2 s to 3.1 s.
- MLIR backend: slicing an array that was copied from another builds (#2517). It failed at MLIR
  lowering.
- Compiler: a sort after `sort unique` runs. It was skipped, although the array
  still held stale elements after the survivors.
- C backend: a span of rows, `&[array<f64, 2>]`, reads and writes the rows. It read them as pointers and
  crashed (#2517).
- C backend: `let es = m.items()` of a generic method that returns a span can be indexed, and a slice
  compiles in a file that names no span type.
- Compiler: a `span<string>`, or a span of pointers, no longer gives C that
  does not compile.
- A fixed array, a whole `const` array and `null` become a `span<T>` in a
  `let`, a `return`, a struct literal field and an assignment, on both
  backends, as they already did for a parameter.
- A span where a `ptr<T>` is expected is a type error that names `&s[0]`.
- Split build: `FLOW_SPLIT_BUILD=1` links with ThinLTO where the LLVM tools can, so calls between
  groups are inlined and the program runs close to a whole build (#2593). `FLOW_SPLIT_LTO=0` turns it
  off.
- `FLOW_SPLIT_BUILD=1` compiles the generated C in groups, several at a time, and caches each object
  under `build/flowc_split`. It is for development builds, since calls between groups are not
  inlined. `FLOW_SPLIT_GROUPS` (32) and `FLOW_SPLIT_JOBS` (8) set the sizes. It needs `clang`,
  `llvm-split` and `opt`, and builds the file whole when a step fails.
- Standard library: `std.csv` reads CSV where it lies, and `std.blake3`
  has the BLAKE3 hash, keyed hash and key derivation.
- SHA-256 no longer rebuilds its round constants on every round.
- Library: `std.list` has `List<T>`, and `std.map` has `Map<V>` with string
  keys. `std.str` has `split`, `lines` and `join`.
- Library: `std.str` has slices, searches, case, padding, number parsing
  and a `Text` builder.
- `flow run`, `flow compile`, `flow build` and project tests stop at a type
  error. They used to warn and build the program. `--lenient`,
  `FLOWC_LENIENT=1` or a `# flow:lenient - reason` line in the first five
  lines of the file brings the warning back.
- Compiler: the checker reports an unknown field or parameter type, `&T`, a
  function that can end without a `return`, a number its type cannot hold,
  a span of a local that leaves in a struct, and an import of a name the
  module lacks. Undefined names and unknown types suggest a near name.
- Language: `"${expr}"` in a string is the value of the expression. This
  changes what such a string prints: before, it printed the text. Write `$${`
  for a literal `${`. Text that is not an expression, such as
  `${TMPDIR:-/tmp}`, stays as written.
- Language: a struct field can have a default, `moons: u64 = 1`, and a
  literal may leave that field out. A default is a literal, a constant or an
  enum variant. See `docs/language/syntax.md`.
- A `tensor_f32` in a program built with the C backend is an error from flowc that names the MLIR backend. It was an error from the C compiler.
- CLI: `flow test FILE.flow` at the root of the repository tests that file, with `--strict` too. It
  used to ignore the file and run the compiler's sweep (#2660).
- `flow tool PATH` finds the shared helpers of `scripts/tools`.
- `doc_links` and `wiki_links` read no links inside fenced code.
- `?` works when the operand's success type differs from the function's and the
  error type is the same. The error is returned in the function's own type.
- `flow compile --tune` also tries the MLIR backend, with and without loop
  tiling, and counts processor cycles where the host can.
- Language: tuples and `let (a, b) = ...`, in a file with
  `import std.tuple`.
- Language: a module's own `type` alias of an array or function type is usable.
- Language: a function can `fails { A, B }`. `fail` raises, `?` passes a
  failure on, and `try` with `catch` handles it.
- A command `flow` does not have exits 2.
- A `match` arm that names a variant the enum does not have is an error. It matched every value.
- A `match` arm that names a variant the enum does not have is an error when the name of the enum starts with a small letter too. It matched every value. An arm like that before the last one is named, where the message was "catch-all match arm must be last".
- Compiler (C and MLIR backends): arithmetic on unsigned values stays in the unsigned type and
  wraps (#2541). With `let z: u16 = 0`, `z - 1` is 65535 wherever it is used. Before, C widened
  `u8` and `u16` to `int` and MLIR gave other values again.
- These programs compute something else now (#2541). A `u8` or `u16` result of `+`, `-`, `*`,
  `<<`, unary `-` or `~` that is compared, shifted right, divided, printed, returned or passed on
  as a wider type before it is stored: `a + b > 250` with `a: u8 = 200` and `b: u8 = 100` is now
  false. Joining bytes as `(hi << 8) | lo` on a `u8` now gives `lo`: cast first,
  `(hi as u32) << 8`. The MLIR backend also changes the same operations on `u32` and `u64`, to
  match C. In this repository two UTF-8 lines of `compiler/src/proof_doc.flow` relied on the old
  result and are fixed. Covered by `tests/lang/test_unsigned_wrap.flow`.
- Compiler (MLIR backend): `n + p`, an integer plus a pointer, compiles. It is `p + n` (#2541).
- C backend: `let a = [0.5, 1.5]` with no written type keeps the type of its values. `let y = a[1]` gave 1
  where 1.5 is right. Looping over such an array, copying it and passing it as a span now compile (#2517).
- C backend: `%` of two floats is `fmod`, as on MLIR. `let q = &b` with no written type is a pointer.
- Checker: `?` in a `defer` is an error. It crashed the compiler. A generic call whose type parameter
  appears in no parameter and no result has to write it, and the error says so.
- Checker: a read through a pointer after `free`, through a copy or a slice
  of it, or a second `free`, is an error when straight line code makes it
  certain.
- Language: `match` gives the value of a `return`, of a `let` with a type and
  of an assignment to a name. A case with no arm is an error there.
- Language: `vec_shuffle(table, index)` shuffles the bytes of a `vec16<u8>`.
  An index of 16 or more gives 0 on every target. `vec_shuffle_fast()` says
  whether it is one instruction or two. See
  `docs/language/vectors.md`.
- CLI: `flow flow-to-llvm --wasm32 --simd128` lets the MLIR backend use
  `i8x16.swizzle`. Compile the result with `-msimd128`.
- Editor: the VS Code extension can be packaged again. Its editor types were newer than the oldest
  version of VS Code it supports.
- MLIR on Windows: a program with imports compiles from a path such as `D:/dir/file.flow`, and the
  compiler's questions about C headers run through `sh`, from MSYS2 or Git for Windows (#2181).
- Runtime: native Windows C and MLIR links get a runtime archive with the
  thread, fiber, netpoll and socket kernels and a Win64 context switch. The
  Windows qualification workflow runs them on a Windows runner.
- MLIR backend: a pointer into a const array that comes back from a function value stays valid (#2722).
  The array was copied to the caller's frame. It is now copied to static storage when the result can
  carry a pointer.
- MLIR backend: adding to an address expression such as `&a[0] + n` moves `n` elements (#2702). It moved
  `n` bytes.
- Compiler: in a program of several modules, a call is typed by the function it calls (#2636). `mk(7).v`
  had the type it has in the first overload declared, and a call of a function had the result type of a
  function of the same name in another file. A bundle build of one
  file types a call of its own overloads the same way. A build without the bundle is unchanged. Covered by `tests/lang/test_overload_result_type_imported.flow`.
- `std.byte_dfa`: a search starts from the part of the pattern that says the most, such as `ms=[89]` in
  `svc-[01].*ms=[89]`. `bd_part_len` gives its length.
- C backend: a function may write a const array it was given (#2642). It gets its own copy and the
  constant is unchanged. It crashed at `-O0`. A function that only reads is still given the constant.
- MLIR backend: a loop counter combined with a 64-bit or 128-bit value gives a result of that width.
  `big + i` and `(1 as u64) << i` were computed in 32 bits.
- C backend: a range loop over 64-bit bounds has a 64-bit counter (#2667). The counter was 32 bits, so
  `for i in 5000000000 to n` ran over the wrong numbers. This covers bounds such as `xs.len` and `u64`
  values. A literal bound above 32 bits is read whole.
- Checker: a function with `@lifetime` may return a struct that holds a copy of a local fixed array
  of numbers or bools. It was refused as a lifetime escape.
- MLIR backend: a span or pointer whose elements are fixed arrays, such as `span<array<i32, 2>>`, is refused with the line. It gave an LLVM parse error.
- MLIR backend: a refusal about an index or a slice names its line and its file. It said line 1.
- CI: the merge queue runs the same jobs as `main`, so a change that breaks
  them does not land. A queue run takes about as long as a `main` run.

## [2.1.2] - 2027-01-01

Flow 2.1.2, with compiler 0.12.0. This is the first published release of 2.1. Everything under 2.1.0
below is new in it. The tags v2.1.0 and v2.1.1 point at an earlier commit and have no downloads.

- Tests: four test programs declared C functions with types that macOS refuses. They compile now.

## [2.1.0] - 2026-12-31

Flow 2.1.0, with compiler 0.12.0.

### In short

- HTTP and HTTPS: a server, a client and TLS in the standard library. See `docs/library/http.md`.
- A test block can run on every value of a type, on drawn values, or over every state a model can reach.
  `flow test` runs files in parallel and splits a run over machines. See `docs/language/testing.md`.
- `embed_file` puts a file into the program when it is compiled.
- New modules for JSON queries, `.env` files, number formatting, big integers, HKDF and spatial search.
- Many programs that the MLIR backend refused or compiled wrongly now give the same result as with C.

### May need a change in your program

- An underscore spelling of a path, such as `Color_Red` for `Color.Red`, prints a warning.
  It will stop compiling in the next release. `flow tool path_migrate --write --dir DIR`
  changes the files that git tracks in a folder.
- With `--strict`, an array from a variable or a function must have the declared number of elements,
  and a literal that is too long is an error.
- A negative index into a span stops the program.
- `std.net` has no `http_get` and `http_post`. Use `std.http_client`.

### Known problems

- Reading a `const` whose type is an array of arrays can crash on both backends (#2641). A local `let` works.
- A function that writes a `const` array it was given crashes in unoptimised C (#2642).
- MLIR backend: passing a whole `const` array of arrays to a function in a very long loop can overflow
  the stack, and some copies of a `const` array above 64 KiB are not freed.

### Every change

- Compiler (C backend): a call of an imported function that declares an effect is written with the right
  name when the type of an argument is not worked out, as for a loop variable. `count(i)` was written as
  `count_Count(i)`. Covered by `tests/lang/test_effect_import_untyped_arg.flow`.
- Standard library: `std.json_path` finds values in JSON text with the query language of RFC 9535. See
  `docs/library/json-path.md`.
- Standard library: `std.rtree` answers which of many rectangles touch a given one, `std.clock` waits
  until a moment, `std.wire` turns arrays of numbers into bytes in either order, and `slice_run_end`
  finds the end of a run of equal items.
- Compiler: an enum variant in an arm of an `if` expression, or passed to a generic function of a
  module imported twice, is a value of its enum. The C was given an `int`. Covered by
  `tests/lang/test_enum_value_if_expr.flow` and `tests/lang/test_enum_value_import_twice.flow`.
- `flow test`: `@skip("reason")` before a named test leaves it out of a normal run. `--skipped`, or the
  full name of the test in `--filter`, runs it.
- Compiler (C and MLIR backends): a struct field can hold a function that takes pointers, structs or
  enums. The C used its type before declaring it. A function named as the value of a field, in a
  struct literal or an assignment, is stored as a function value. It was stored as a bare pointer, and
  the call through the field crashed. Covered by `tests/lang/test_struct_function_field.flow`.
- `flow fmt` formats files that use `dsys`, `dynamics`, `field` and `represent` blocks, `shader fill`
  files with `fn` helpers, `derive Name { }` templates and `let Option.Some(x) = value else { ... }`
  (#2588). It refused them. It parses what the compiler expands the file to, and checks that the new
  layout expands to the same program. Covered by `compiler/fixtures/fmt/`.
- `flow test --jobs N` tests N files at once, and `--shard K/N` runs one part of the tests on each of
  several machines.
- C backend: a trap flushes stdout before it aborts, so lines printed before a failed bounds,
  arithmetic, refinement, effect or `@max_iterations` check reach a pipe or a file on Linux (#2538).
  Covered by the `tests/cgen/trap_flush_*` cases.
- Standard library: `bigint_mul`, `bigint_div_u32`, `bigint_mod_u32` and `bigint_mod_pow_u32` gave wrong
  results for limbs of 2^31 and more, because they worked in signed 64 bits. The top limb of
  `(2^32 - 1)^2` was one too large. Covered by `tests/lang/test_bigint_limbs.flow`.
- Compiler: a constant can name the size of an array: `array<f32, BANDS>` (#2594). The constant is one of
  the file or one that an imported file exports. The name used to be dropped without an error, and the
  program crashed. Covered by `tests/lang/test_array_size_const.flow` and `tests/scripts/array_size.flow`.
- Checker: `==` and the other comparisons on a struct are refused inside a generic function too
  (#2240). `same<T>(a: T, b: T)` with `a == b` passed the checker for a struct and failed in the C
  compiler or in mlir-opt. It now says "'==' is not defined for struct 'Two': compare its fields".
  Covered by `tests/scripts/struct_compare_refused.flow`.
- Standard library: `std.bigint` reads and writes decimal text and big-endian bytes, divides by a number
  of any size (`bigint_div_rem`), and has `bigint_mod_pow` with an exponent and a modulus of any size.
- Standard library: `hkdf_sha256_extract` and `hkdf_sha256_expand` in `std.crypto` (RFC 5869).
- `embed_file("logo.svg")` is the text of a file, read when the program is compiled, and
  `embed_size("logo.svg")` is its number of bytes. The path is relative to the source file.
- Compiler: an enum returned by a function value can be compared with a variant before it has a name, as
  in `f(1) == Verdict.Go` (#2607). Both backends refused it. Covered by
  `tests/lang/test_enum_compare_function_value.flow`.
- Standard library: `std.dotenv` reads `.env` text, with `$NAME` expansion when asked for.
- Compiler (C backend): an overload picked by a struct literal argument is called by its mangled
  name. `area(Ci { r: 2 })` failed to link. Covered by `tests/lang/test_overload_struct_literal.flow`.
- Compiler (C and MLIR backends): `s.method()` on a trait impl calls the impl's function. It passed
  the type checker and failed to link. Covered by `tests/lang/test_trait_method_call.flow` and
  `tests/lang/test_trait_method_call_imported.flow` (C backend).
- Standard library: `std.float_format` writes an `f64` with a chosen number of decimals or significant
  digits, or in hexadecimal.
- C backend: a field read from the result of a function in another file has the type of the field,
  so an `Option` of a struct from that file can be opened (#2585). Covered by
  `tests/lang/test_imported_call_field_type.flow`.
- Standard library: an HTTP/1.1 server. `std.http_server` serves a handler on one thread, with limits
  and timeouts, `std.http_message` reads requests and builds responses, and `std.socket` has the TCP sockets.
  See `docs/library/http.md` and `examples/net/web_server.flow`.
- Compiler (MLIR backend): a whole const array passed to a function, borrowed as a span or bound with `let`
  in a loop no longer grows the stack on each pass (#2126). A copy above 64 KiB passed to a function is freed
  after the call when the callee only indexes it. Nested const arrays are still rebuilt at each read.
  Covered by `tests/lang/test_const_array_argument.flow` and `tests/scripts/mlir_const_arrays.flow`.
- Standard library: `str_next_word` in `std.string` splits on Unicode white space.
- Compiler: a refinement type keeps its checks in the files that import it (#2576). `next(13)` was
  accepted where `next` takes a `Month` of another file, and `let m: Month = n else { ... }` did not
  parse there. Covered by `tests/lang/test_refinement_import.flow` and
  `tests/scripts/refinement_import.flow`.
- Standard library: `std.net` no longer has `http_get` and `http_post`. They returned a failure
  without sending anything.
- C backend: a variable, parameter or field named `far` or `near` compiles on Windows, where
  `windef.h` defines both as empty macros (#2555).
- `flow analyze --stack-depth` and `--wcet` count a call of an overloaded function as a call of
  its costliest overload. They kept only the last overload, so the bound could be too low.
- Standard library: an HTTP/1.1 client, `std.http_client`, with redirects, a time limit for the whole
  call and a connection that is kept for the next one. See `docs/library/http.md`.
- Compiler (C and MLIR backends): a negative index into a span stops the program, and an `i64` index into
  a sized array is checked in full. The C backend let a negative span index through and cut an array index
  to 32 bits. The MLIR backend did the same with the `i64` index. Covered by
  `tests/lang/test_index_out_of_range.flow`, `tests/cgen/negative_index_span.flow` and
  `tests/cgen/negative_index_array.flow`.
- `stdlib/async`: the helpers declare their effects (#2479). `async_delay`, `async_spawn` and
  `async_join` are `with Async`. `async_sleep_ms` and `async_poll_read` are `with AsyncIO`. A strict
  program can now import the module. A call with no handler has to declare the effect. Covered by
  `tests/scripts/async_effects_declared.flow`.
- `flow fmt`, `flow python` and the language server read a file with a refinement type or a checked
  conversion (`let m: Month = n else { ... }`). They stopped at `where` and at `else` (#2576).
- Standard library: HTTPS. `std.https` runs the HTTP client and server over TLS 1.2 and 1.3, and
  `std.tls` is the layer for other protocols. A client always checks the certificate and its name.
  See `docs/library/http.md`.
- Dynamics: `matrix_spectral_radius` works for a square matrix of any size. `ga_analyze_control_search` and
  `guide_state_evolution` read only the top left 2x2 of a larger plant. Covered by
  `tests/lang/test_spectral_radius.flow`.
- `flow python` leaves out a function that takes or returns a struct and exports the others. One such
  function used to stop the whole module. A function with no parameters builds: its wrapper did not
  compile.
- Compiler (C backend): a number with a leading zero is decimal. `010` was read as 8, and `0099` did not
  compile. Covered by `tests/lang/test_leading_zero.flow`.
- Compiler: `Trait.method(x)` calls the method that the type of `x` gives the trait (#2184).
  `impl Shape for Sq` with `function area(self)` still declares `Sq_Shape_area`, and now
  `Shape.area(s)` calls it. Each such method also gets a function `Shape_area`, one overload per
  implementing type. A method without `self` and a generic method get none.
- Compiler: a local of function type hides a function of the same name (#2289). A call of the local asked
  for the function's effects, and `@safe` and lifetime domain rules judged it by the function's attributes.
  Covered by `tests/lang/test_local_value_hides_function.flow`.
- MLIR backend: an integer constant from an `@cImport` header has its C value, read with clang. It was
  written as `# Undefined variable`. A header name with no integer value refuses the program and is
  named in the message (#2575).
- Compiler: the old-spelling warning also reports a trait method called by its old name:
  `Sq_Shape_area(...)` where `Shape.area(...)` is meant (#2184). It no longer passes over
  `Type_fn(...)` in a module that holds `impl Trait for Type`.
- Compiler: the old-spelling warning also reports a call of a generic function written with its
  type arguments in the name: `first_i32(...)` where `first<i32>(...)` is meant (#2184). That form
  links only when another call makes the same instance.
- Compiler: flowc warns about each underscore path spelling, with its file, line and column:
  `Door_Open` where `Door.Open` is meant and `Latch_new(...)` where `Latch.new(...)` is meant
  (#2184). `flow tool path_migrate --write` and `--functions --write` make those edits. The old
  spellings still compile in this release and fail in the next one. `FLOWC_OLD_PATHS=off` turns the
  warning off. `FLOWC_WARNINGS=0` and `FLOWC_WERROR=1` apply.
- Compiler (C backend): a local or parameter that holds a function wins over a builtin of the same
  name. With `let print: (i32) -> i32 = f`, the call `print(1)` printed 1 and returned printf's
  count. `find`, `sort` and `len` gave C that did not compile.
- Compiler (C backend): `ptr<cfn(A) -> B>` gives valid C.
- Compiler: calling the result of a call, as in `make()(5)`, or an element of an array is a parse
  error. `make()(5)` used to compile as `make(5)`. Give the function a name first:
  `let f: (i32) -> i32 = make()`.
- Compiler (C and MLIR backends): a sized array can be stored in every place that has its type. This
  adds assignment to an array field of a struct or to a row of a nested array, array variables and
  calls used as rows of an array literal, array fields set by a record update, and array fields of
  generic structs. Each store copies the elements.
- Compiler (C backend): an array literal can be passed to a generic function or to a function of
  another module. The C did not compile. A struct field set from a call that returns an array gets
  the elements, where it used to get other bytes.
- Type checker: the size of an array is part of its type. An array from a variable or a function
  must have the declared number of elements. Before, `let b: array<i32, 7> = five()` was accepted
  and read past the end of the five elements. A literal may be shorter than the array it fills, and
  the rest is zero. A literal that is too long is an error.
- Compiler (C and MLIR backends): a short array literal passed as an argument is padded to the size
  of the parameter. The function used to read past its end. On MLIR this also covers a literal that
  is returned or assigned, and `[v; 2]` in a longer array.
- Compiler (MLIR backend): a function that returns an array of structs returns a copy. It used to
  return the address of its own stack frame.
- `scale_note` in `lib/stdlib/audio/livecode.flow` uses the five notes of the pentatonic scale. It
  used to read two values past the end.
- Compiler (MLIR backend): a local without a type annotation in an `@gpu` kernel no longer makes the
  compiler read outside its syntax tree. The read could crash it.
- Compiler (C and MLIR backends): a generic struct is defined wherever generic code needs it. MLIR
  refused a program where only a generic function names one, as in `let b = make<f64>(2.5)`. C did
  not compile a generic struct whose field is another generic struct that the program had not named
  earlier.
- Compiler (C and MLIR backends): leaving a `handle` block by `return`, `break`, `continue` or `?` puts
  the previous handler back. It used to stay installed, so the caller's next operation went to the
  handler of a block that was over. A pending `defer` from outside the block runs under the outer
  handler. On MLIR, a lambda written inside a `handle` uses the handler in force when it is called, as
  on C, and its `return` no longer runs the defers of the function around it.
- Compiler (MLIR backend): three things that only built on the C backend now build. A generic struct
  literal takes its type arguments from its fields or annotation, as in `Box { value: 1.5 }`. A
  parameter may be typed by an effect, `c: Counter` or `c: capability Counter`, and a call inside a
  `handle` may leave it out. `extern const` reads a C macro or expression through the C compiled next
  to the program.
- Compiler (C and MLIR backends): a generic struct can be the type argument of another, as in
  `Box<Box<f64>>`, in a declaration, a field, a literal, a call or the body of a generic function.
  Neither backend compiled it. On C, two such types that differ only in the inner argument shared one
  name.
- Compiler (C backend): a call that leaves out a capability parameter compiles when the function
  returns a struct, and the C expression of an `extern const` may hold a quoted string.
- Compiler (C backend): indexing a string gives a `u8`, as the type checker and the MLIR backend have
  it. The C read a plain `char`, so on most targets a byte above 127 came out negative.
- Compiler (MLIR backend): `r?` is lowered. A program with a `FiberAsync` or
  `FiberCont` capability runs `main` on a fiber, so `delay` and a continuation
  shift suspend it. `type_family_id<T>()` and the other type functions link for
  struct types.
- Compiler (C backend): a checked `/`, `%`, `<<` or `>>` evaluates each operand once, left before
  right. An operand with an effect, such as a call that reads the next byte of a stream, used to run
  twice on the left of `<<` and up to three times on the right of any of the four, so
  `read_byte(s) << 8` consumed two bytes.
- C backend: signed integers wrap on overflow, as they do on the MLIR backend. C leaves signed
  overflow undefined, so at `-O2` clang could decide that `x + 1 > x` always holds. The `flow`
  commands now pass `-fwrapv`. `FLOW_SANITIZE=ub` leaves the flag out and still reports overflow.
  Pass `-fwrapv` when you compile emitted C yourself.
- Compiler (both backends): a type function called in a generic answers for the
  type of the call. It used to answer for the name of the type parameter.
- Compiler (C backend): a generic function that returns a struct links in a program with no
  imports on the C backend. The call used the name without its type
  suffix. The struct is also defined when only the generic function
  names it, as in `let b = make<f64>(2.5)`.
- Compiler (MLIR backend): several programs that built and gave wrong results
  now match the C backend. An array bound to a second name is a copy; `&a` of
  an array is its address; a struct local with no initializer has storage;
  a store through a cast, such as `(p as ptr<Box>).inner.n = 42`, is kept, and
  a store the emitter cannot place is an error. Sizes of structs and lambda
  environments follow the C ABI. Two modules may define private functions of
  one name. `\x` takes two digits and `$${` spells `${`. Arrays of structs with
  no initializer, `alignof<T>()` and the arena hook of `stdlib/memory.flow` now
  build.
- Compiler (MLIR backend): a module array may be written `[value; count]`, as in
  `let mut trail: array<Point, 3000> = [Point { x: 0.0, y: 0.0 }; 3000]`. It used to be refused.
- Compiler (C backend): a lambda captures only the names bound in the function
  around it, each with its own type. Writing a module variable in a lambda used
  to change a copy, and an f64 constant, module variable or unannotated local
  used to be truncated to i32, both with no diagnostic. A captured name after
  the first argument of a call, an imported function, a field behind a captured
  pointer, and the outer lambda's parameters in a nested one now compile. Two
  modules may pass private functions of the same name as closures, and a module
  variable may be named like a C library function, such as `log`.
- Packages: `image` decodes every format in Flow, and the bundled `stb_image.h` and the package's
  C file are removed. The package has no native code. The modules are `image.png` with
  `image.inflate`, `image.jpeg`, `image.bmp`, `image.gif`, `image.tga`, `image.psd`, `image.pic`,
  `image.pnm` and `image.hdr`. Pixels match stb_image 2.30 except where each module notes a
  difference. PNG checks every chunk CRC and the zlib Adler-32. JPEG refuses a scan that uses a
  table the file never defined, and a file with no scan. A PNM file with a maxval other than 255 is
  scaled to 0..255. An image of zero width or height is refused. Files for which stb_image returned
  memory it never wrote are refused or decode to a defined result.
- Runtime: the #740 memory profiler attributes user `malloc`/`memcpy` calls to the Flow source path in a capped source-site map (`src:` / `src_map_overflow`). Record-update, struct-literal array fields, and proven span copies go through `flow_mem_memcpy_site`. SIMD type-pun copies stay unrouted. Covered by `tests/scripts/mem_profile.flow` and `tests/cgen/mem_profile.expect`.
- Compiler (MLIR backend): emitting a large program no longer reads every call of a module again for
  each call it emits. `tests/lang/test_vs_fir_fold.flow` went from 136 s to 19 s.
- Compiler: semantic analysis reserved its module tables for 64 modules while the resolver bundles up to 128, so a program whose import chain passed the 64th module wrote past the end of four tables and killed flowc with SIGBUS. Both now use the same capacity; covered by `tests/scripts/sem_module_capacity.flow`.
- `flow jit` compiles and runs a program in memory with LLVM's ORC JIT. It used to link an executable
  with clang and start that. The program gets its own arguments, may use the package's `[native]`
  code and may open windows. `--backend=c` compiles through the C backend, and the default turns to C
  for a program the MLIR backend does not support, or one that passes structs of a kilobyte or more
  by value. The cache notices an edit to any imported module,
  including one found through `[paths]`. `FLOW_JIT_ASAN` is gone: use `flow run --sanitize=asan`.
  `FLOW_JIT_TIMEOUT` is gone too, and a program now runs for as long as it likes.
- `flow jit --hot-reload` watches the program's files and swaps changed functions into the running
  program. Module variables keep their values, and callbacks and lambdas handed out earlier run the
  new code. Only the functions that an edit changes are compiled, and the message says how many.
  An `@inline` function is compiled into its callers.
- CLI: Flow remembers where it found OpenSSL and OpenMP. It used to run Homebrew and up to four test
  compiles each time it built a program, which took longer than building a small one.
- Compiler: `FLOWC_DEPS=FILE` writes the path of every module a bundle read, one a line.
- CLI: `flow run <program> -- <args>` passes the arguments to the program; a word after
  the program path is passed the same way, where it used to be an "Unexpected argument"
  error. The MLIR backend now links a program's `flow.toml` `[native]` sources, libraries
  and frameworks, as the C backend does, and honours `FLOW_OPT_LEVEL` in its link step,
  which a hardcoded `-O2` overrode. Covered by `tests/scripts/run_program_args.flow`.
- Compiler: flowc reads a module of ordinary size in less time and memory. It used to fill in 262,144
  empty syntax tree nodes before parsing each one. A program of 16 modules compiles to C in about 125 ms,
  from 190.
- Audio: a Linux device layer written in Flow, `lib/runtime/audio_device_alsa.flow`, built when
  `FLOW_AUDIO_DEVICE=alsa` is set. It loads `libasound.so.2` at run time, opens the `default` PCM (or
  the one `FLOW_ALSA_DEVICE` names) and runs one thread per direction. miniaudio stays the default on
  Linux until this backend has been run on a sound card.
- GPU: `flow gpu-tune SPEC` expands a `.flow.in` kernel template over
  every combination of its `param` values, soft-runs each variant against
  its own CPU build, ranks the passing ones by the `flow gpu-report` model,
  and with `--measure` times the best few through Metal. Results are
  cached by variant source and chip. Example: `tools/gpu_tune/scale.spec`.
  Checked by `flow tool tests/gpu_tune/run.flow`. See docs/gpu/gpu-tune.md.
- `flow compile --backend=mlir` and `flow run --backend=mlir` compile the lowered LLVM IR with the
  clang of the LLVM that wrote it. Apple's clang cannot read some of the text LLVM 23 prints, such as
  `float 3.333300e-03`, and the build failed.
- GPU: `flow gpu-report PROGRAM` runs the kernel module `flow gpu-lower`
  builds in a SIMT interpreter, checks its buffers against the CPU build,
  counts each dispatch's warp instructions, FLOPs, global sectors, shared
  wavefronts and footprint, and models the time on a T4, A100, H100,
  RTX 4090 or this Mac. `--measure` times the Metal build, `--calibrate`
  fits this Mac's chip, and the report is JSON (`flow.gpu-report/1`), a
  Chrome trace and an HTML page with plots. Checked by
  `flow tool tests/gpu_report/run.flow`. See docs/gpu/gpu-report.md.
- GPU: `flow gpu-lower PROGRAM --target spirv|msl|metal|mlx|ptx|cubin|hsaco|all`
  lowers `@gpu` kernels from the MLIR gpu dialect to every GPU target, and
  `--run` compares each result buffer with the CPU build of the same
  program. SPIR-V runs through Vulkan (MoltenVK on macOS), MSL and the
  .metallib through Metal, and the MLX target as `mx.fast.metal_kernel`;
  PTX and the AMDGPU code object are generated and checked. The saxpy,
  reduction, 2D stencil, Lennard-Jones and zero-trip kernels in
  `tests/gpu_lower/kernels/` match the CPU bit for bit on all three Apple
  paths (`flow tool tests/gpu_lower/run.flow`). `flow mlir-spirv spirv`
  now uses the same passes and produces valid SPIR-V; `--emit-spirv` and
  the `flow ml test` SPIR-V smoke succeed. See
  docs/gpu/lowering-pipeline.md.
- GPU (#811): render jobs. `lib/stdlib/gpu_shader.flow` builds vertex and
  fragment stages from typed expressions that emit WGSL and Metal together;
  `gpu_render.flow` describes buffers, textures, samplers, pipelines,
  passes and draws with the typed descriptors and checks them at run time;
  `gpu_render_host.flow` replays a job on Metal (`runtime/gpu_render_metal.m`)
  and WebGPU (`tools/gpu_render/webgpu_host.mjs` under Deno) and checks the
  frames. The vgpu instanced rendering, batch rendering, environment map,
  Earth, anti-aliasing, clipping and transmission examples are Flow
  programs under `examples/gpu/vgpu/` and `render-job` cases of
  `flow gpu test --suite vgpu`. `GpuTextureBinding` states how a stage
  reaches a texture.
- Audio: on macOS the device layer is written in Flow. `lib/runtime/audio_device_coreaudio.flow`
  opens the default output and input devices through CoreAudio and replaces `runtime/audio_miniaudio.c`
  in `flow audio`, `flow gfx` and `flow record` builds. `lib/runtime/audio_device_core.flow` holds the
  part every backend shares: the rings, the playback pull and the capture conversion. The
  `stdlib/audio/io.flow` API is unchanged. Capture at a rate below the input device's goes through a
  windowed-sinc low-pass filter, and capture at a higher rate is interpolated linearly. An open device
  follows a change of the system's default output or input device. Linux and Windows still use
  miniaudio, and `FLOW_AUDIO_DEVICE=miniaudio` selects it on macOS.
- C SIMD hints (#739): `#pragma omp simd` and `#pragma GCC ivdep` are emitted only for a loop body that is one reduction whose other operand does not read the accumulator, or one store (or select `if`) into `dst[i]` where the noalias analysis made `dst` restrict and every expression in the body reads `dst` only at `[i]`. Rotated while loops use the same rule for `ivdep`. Other elementwise loops keep only the clang vectorize request, because `dst[i] = src[i] + 1` may alias a shifted `src`.
- MLIR tuner: analytic cost model, genetic and Bayesian search over tile schedules, `unroll` transform strategy, and IPC / stalled-cycle PMU events (#668)
- `parity_mlir.flow` tests the compiler in `compiler/src`. When the bootstrap snapshot was behind it, the
  gate compared the snapshot with goldens recorded from newer source and reported failures that were not
  there.
- CI: the merge queue runs a short set of checks, and `main` runs all of them after the merge.
  `flow tool main_trace` lists the merges that can have caused a failure on `main`.
- Release qualification: `flow tool qualify_release` writes source archives, SHA-256 sums and an RC-promotion record for an exact commit without tagging or publishing. `--check-formula` validates the in-repo Homebrew formula; `--publish` is refused. Hosted dry-run is `.github/workflows/release-qualify.yml`; `release.yml` no longer publishes RC tags (`-rc`) or `qualify_only` dispatches. (#652)
- GPU: `flow gpu test --suite vgpu [--backend … | --all-backends]` is a real
  exact-pixel / tolerance / numerical conformance runner. It reads
  `examples/gpu/vgpu/manifest.json`, compiles each fill, compares against
  captured `rgba8unorm` or f32 references with the WebGPU host's `compareRgba`
  contract, records backend/dimensions/inputs/max error/verdict, and exits
  non-zero on unexpected `FAIL`. `--capture-reference` rewrites frozen refs
  independently of shader windows. The gradient case is byte-for-byte against
  the captured upstream image; MNIST/depth report `UNSUPPORTED` until tensor
  execution lands. (#813)
- Compiler (MLIR backend): an `extern` that takes or returns a struct by value follows the C convention
  of the target. The fields used to go in registers one by one, so C read other bytes from a struct
  such as `{ a: i32, b: f32 }` or one larger than 16 bytes, and from the arguments after it.
- Type checker: memory from `arena_alloc` / `frame_alloc_*` of a module-static
  arena carries that arena's declared `@lifetime(D)` (default `application`).
  Storing it in a longer-lived static is an LD1 domain escape even when the
  writing function is unannotated. A parameter or local arena keeps the
  writer-domain rule; `malloc` is unchanged. (#690)
- Cold start (#746): `flow compile` probe-links without optional Python/GPU/OpenSSL load commands when the program reaches none of their symbols (`FLOW_NO_LINK_TRIM=1` keeps the full link). `flow tool compile_bench --python-code` records `python_ms`, `run_vs_python_x100` and `bin_bytes` next to `run_ms`.
- License: version 2.0.0 and later are now under the PolyForm Perimeter License 1.0.0, with an added
  permission for compiled programs. You may use, change and share Flow for any purpose except
  providing a product that competes with it. See `LICENSE` and `CONTRIBUTOR_TERMS.md`.
- Effects (#564): handlers are the 1.0 tail-resumptive model. A capability
  method is an ordinary call that returns to the operation site; `resume` and
  `resume_multi` in a handler are rejected. Abort, retry, and multi-shot
  continuation capture stay reserved. Spec:
  [effects-continuations.md](../language/effects-continuations.md).
- Runtime primitives (#745): the #728 harness records native C twins beside Flow and CPython for every runtime workload (`flow_vs_python`, `flow_vs_native`, `python_vs_native`). Added hashmap / heapsort+search / reduction rows, matching native C, `--check-runtime-natives`, and `--eval-tax`. `hash_string` is djb2 (no longer a constant); `hash_i64` is an fmix-style mix; `hashmap_i64_i64_insert` doubles before load 1/2.
- C backend (#739): counted `while i < n { ...; i = i + k }` rotates to a C `for` so the same SIMD hints apply. Unit-stride span copies whose regions are proven disjoint use one `memcpy` through `.data`; other copies keep the ordered loop (#1417). Clip/min-max `if`/`else` stores to one index become a ternary select. Recognized f32/f64 fill/scale/axpy/add/sum/dot kernels emit GCC/clang `vector_size(16)` loops behind `FLOWC_HAS_V128` (SSE2/AVX/NEON/aarch64) with a scalar tail, when every source is the destination itself or proven disjoint from it and `FLOWC_CHECKS` is off. Vector sum and dot reassociate floating-point addition.
- Type checker: Axiom §7 `request` and `persistent` lifetime domains join the
  existing lattice as `callback < frame < request < session < application <
  persistent`. LD1–LD4 apply uniformly. `request` may allocate (it is not
  `@rt_safe`); `persistent` is longer than this process run, so an
  application-domain pointer may not be stored in a persistent static and an
  `@lifetime(application)` function may not call a persistent one. Compact
  summaries encode unannotated callables as domain rank 6. (#679)
- Type checker: lifetime domains propagate through struct fields and
  collections (#684). A shorter-lived reference stored in a field or
  element of a longer-lived static is an escape at any nesting depth,
  including through a struct or array literal. A struct field may declare
  `@lifetime(D)`; storing a shorter-lived reference into it is LD5,
  wherever the instance lives. The annotation is erased before codegen.
  See [domain-fields.md](../language/domain-fields.md).
- Type identity (#775, remaining slice): `@schema_revision(N)` on structs/enums/aliases feeds `type_schema_id` without changing `type_family_id`. `type_member_count` / `type_member_table` expose the public field description. `type_sizeof_*` / `type_alignof_*` / `type_layout_*` are native64 and wasm32 ABI certificates (pointer width 8 vs 4). See [type-identity.md](../language/type-identity.md).
- Type checker: function-pointer and closure values used from `@rt_safe` /
  `@lifetime(callback)` must carry a proven `with rt_safe` contract or are
  rejected conservatively. Binding a named function or a closure to that
  contract verifies the callee's RT summary; closures are also checked for
  unproven function-typed captures and escaping local pointer/span captures.
  Diagnostics name the indirect callable and the unsafe op it can reach.
  The contract is compile-time only and erased before codegen. A trait
  method declared `@rt_safe` in its `trait` block is a contract on every
  `impl` of it; a violating impl is named with the trait method (#766).
- flowc: remaining #732 copy elision. Single-module functions that return a named struct use a hidden `T* __flowc_sret` destination-passing ABI; bundles keep the C return type and construct into a callee-local sret slot. Same-storage record updates run overwrite-dependence certification (acyclic slot graphs write in topological order; cyclic cases such as a field swap keep a temporary). Compiler-emitted aggregate copies increment `copy_count` in the #740 profile, and the #728 harness records that metric. The MLIR emitter skips a second field-by-field materialize on record-update lets and returns.
- Strings / I/O (#747): mixed `"x=" + n + " y=" + m` chains lower to one `__flowc_str_concatn` (C) or one malloc plus per-part memcpy (MLIR). `std.string` has `str_parse_f64` / `str_utf8_valid`; `std.io` has `io_read_text` (fail-closed UTF-8). Encoding policy: `docs/library/strings.md`. Cross-harness rows print `allocations:` / `copies:`.
- Type checker (#765, remaining slice): `@rt_safe` / `@lifetime(callback)`
  reject `unknown` effect summaries except for a known-safe extern
  allow-list; uniquely resolved `impl` methods join the RT call graph;
  LD1 also rejects a reference stored through a local that holds a
  `malloc` / `alloc_*` result. The summary refinement relation is
  implemented and tested; no persistent cache uses it yet. See
  `docs/language/rt-summaries.md`. Closures stay with #766 / PR #1348.
- flowc: last use of a uniquely owned function-scoped `let` or by-value
  parameter is a move for record updates. `foo(Name { ..p, f: v })` and
  `return Name { ..p, f: v }` write the fields onto `p` when `p` is dead,
  eliding the `__flowc_sl` temporary. A later mention, a repeating loop,
  `&p`, a capture, a pending `defer`, or an update that reads `p` keeps
  the copy. No `move` keyword; no implicit COW or sharing. (#696)
- flowc: opt-in `FLOWC_PROFILE=1|json` writes per-phase compile timings (`[flow-profile]` JSON) for parse, import resolution, typecheck and codegen. `flow tool compile_bench` records cold/warm compile-to-result and names the top fixed vs scaling cost. (#735)
- flowc: opt-in `FLOWC_PROFILE=1|json` writes per-phase compile timings (`[flow-profile]` JSON) for parse, import resolution, typecheck, monomorphize, lowering, codegen and incremental AST-cache hits. `flow tool compile_bench` records cold/warm compile-to-result, a Tier-1 matrix row, and >10% bottleneck follow-ups. (#735)
- Strings / I/O (#747, first slice): a pure-string `+` chain of three or more parts lowers to one `__flowc_str_concatn` allocation instead of nested pairwise joins. `std.string` parses and formats integers on the caller's buffer with explicit overflow/junk errors; `std.io` reads and writes files with `fread`/`fwrite` of a known size. Cross-harness rows: `runtime_string_concat`, `runtime_parse_format`, `runtime_buffered_io`, and the existing `cold_file_transform` now uses the buffered path.
- Type checker: public functions emit a compact RT-safety / lifetime-domain
  summary (`$fname` in the module effect table) covering callback-safe /
  frame-safe, may allocate/free, may block/lock, may do device/file/network
  I/O, and the declared `@lifetime` domain. Importers consult the summary
  as a leaf during type checking and keep one provenance edge per newly
  introduced bit so cross-module diagnostics still name the call chain
  (#765). Summaries are erased before codegen. Unprovable externs carry an
  `unknown` bit and are rejected from `@rt_safe` / `callback` unless the
  name is on the known-safe allow-list.
- Runtime: opt-in memory profiler (`FLOW_MEM_PROFILE` / `FLOW_MEM_PROFILE_OUT`) reports heap count/bytes, peak live heap, peak RSS, compiler-temp bytes and copy volume. The #728 harness records those fields without workload source rewrites. (#740)
- flowc infers abstract storage regions inside a function body and proves a
  conservative set of non-aliasing facts with no annotations: distinct owned
  locals, and a fresh local versus any parameter. Pointer arithmetic inherits
  its base; two parameters, a reassignment, a call result, and two views of
  the same identity stay "may alias". Proven-disjoint unit-stride copies
  lower to `memcpy`; other copies keep the ordered loop. `FLOWC_REGION_CHECK=1` diagnoses
  overlapping pointer arguments; `FLOWC_REGION_REPORT=1` writes per-binding
  remarks (#694).
- flowc emits C `restrict` and MLIR `{llvm.noalias}` for pointer parameters and locals only when a fail-closed provenance certificate proves disjointness: distinct local arrays, non-overlapping constant slices, and internal functions whose every call site is proven. Overlapping views, a buffer passed twice, exported/`@flow_api` functions, and pointers copied from parameters stay aliasable (#731).
- FFI: Zero-copy contiguous buffer ABI (`FlowFfiBuffer` in `runtime/flow_ffi_buffer.h`, Flow `FFIBuffer`), borrowed vs owned lifetime, fail-closed layout checks that never silently copy, a pointer-identity lang test, and a microbenchmark identity row. (#737)
- FFI: C / Python / native-library boundary audit (`ffi_crossing_class`, PEP 3118 mapping, fail-closed dtype/stride), #728 harness rows (`runtime_ffi_scalar`, `runtime_ffi_batch`, `runtime_ffi_buffer`, `memory_ffi_handoff`, `memory_ffi_copy`), and live break-even measurements on real C crossings (`benchmarks/micro/ffi_breakeven.flow`). (#737)

### Type checker diagnostics

- flowc prints the checker's warnings as `FILE:LINE:COL: warning: ...`: non-exhaustive `match`, the address of a pointer, an unknown `handle` handler (#678). `FLOWC_WARNINGS=0` (`flowc_emit.sh --no-warnings`) silences them and `FLOWC_WERROR=1` (`--Werror`) makes them errors. Warnings inside `lib/stdlib` and `lib/runtime` show only with `FLOWC_WARNINGS=all`.
- A string import with a `..` component, an absolute path or a `~` path is refused: `Unsafe import path: ../x.flow`, as the Python host refused it.
- An escape in a string that C has no meaning for (`"\xZZ"`, `"\q"`) is refused: `Invalid escape sequence: \x`.
- `--strict` refuses a literal `step 0` in a `for` range.
- Record update `Name { ..base, f: v }` compiles on the C backend (#996). Flow-stage parameters `x |> Stage { k: v }` outside a flow `output` are refused with the Python host's message.

### C backend: flowc only

- flowc is the only C compiler. `flow run`, `compile`, `test`, `test-lang`, `test-runtime`, `gfx`, `record`, `window`, `audio`, `debug`, `patch` and `ml test` all build through it. On the corpus it matches the Python host on 1037 of 1053 programs with `main()` and builds 6 the Python host could not (`compiler/corpus_parity/report.txt`).
- The Python C backend is deleted: `src/flow/c_generator.py` and the modules only it used (`overload.py`, `ordering_plans.py`, `plan_selector.py`, `general_plans.py`, `constraints.py`). `FLOW_HOST=python` stops with a pointer to flowc, and `python3 -m flow.transpiler --c` exits with the same pointer. `compiler/scripts/flowc_emit.sh IN.flow OUT.c` is the C-only command for scripts and tools.
- `flow debug` keeps its source mapping: with `FLOWC_DEBUG_INFO=1` flowc writes a `#line` directive before every statement.
- flowc selects sort and find plans by cost, as the Python host did (`compiler/src/sort_plans.flow`, #1054), and `flow explain` prints the same report from flowc (#1055).
- The bootstrap C regenerates without Python. `compiler/scripts/bootstrap_from_c.sh --regen` self-emits from the previous bootstrap until the C reaches a fixed point, and `compiler/scripts/flowc_host.sh` builds a flowc from the current `compiler/src` for `roundtrip.sh` and `ensure_flowc.sh`.
- C output goldens live in `tests/cgen` (`tests/cgen/run.sh`). They replace the pytest tests that asserted on the Python backend's C.
- flowc lowers `@inline`, `@always_inline`, `@noinline` and `@target("...")` to the same C specifiers the Python host emitted, on the prototype and the definition (#1028). The type checker reports an unknown attribute, a malformed `@target` and `@noinline` with `@inline`.
- Inside `handle E with C { ... }` flowc emits an operation written in the block as a direct call `C_op(args)`, as the Python host did (#1056). Lambda bodies and functions called from the block keep the vtable dispatch `E_op(args)`. A lambda that performs an effect no longer captures the effect name (#1057).
- flowc applies `@only` / `@guard` build-mode guards: a function whose modes are all off is dropped, so two definitions under different guards compile to one (#1029). `FLOWC_MODE` replaces `--mode`.

### Language server

- `flow lsp` and `flow-lsp` run a language server written in Flow (`tools/lsp/main.flow`), built with the Stage-A compiler on first use. Diagnostics come from the flowc parser and Stage-A type checker in process. It serves hover, completion, definition, references, highlight, rename, document symbols, formatting and idiom quick fixes. The VS Code extension starts it by default.
- The Python server (`src/flow/lsp_server.py` and its `lsp_intel`, `lsp_syntax`, `lsp_dynamics` and `lsp_ordering` helpers) is deleted. `tests/tools/lsp/run.sh` replays recorded sessions against the native server and checks it differs from the Python server's recorded answers only in the ways listed in `tests/tools/lsp/ACCEPTED.md`.
- Documents with non-ASCII text are framed by bytes. The Python server lost the message after any such document.

### Formatter

- `flow fmt` runs flowc's formatter (`compiler/src/fmt.flow`) and no longer needs Python. It works on the token stream and changes whitespace only: indentation, spacing between tokens, trailing blanks and runs of blank lines. Comments, imports, extern blocks, parentheses, untyped `let`s and commas are kept as written. `flow fmt --check` lists files that would change.
- `compiler/scripts/fmt_check.sh` checks, for every tracked `.flow` file flowc parses, that the token and comment stream is unchanged, that formatting is idempotent, and that files which compile emit the same C after formatting.
- The language server formats with the same pass and no longer falls back to re-indenting.
- The Python formatter (`src/flow/formatter.py`) is deleted.

## [2.0.0] - 2026-09-27

Flow 2.0.0 changes the license and marks a new major version.

### License

- Version 2.0.0 and later are proprietary. All rights reserved. See `LICENSE`.
- Version 1.0.2 and all earlier versions remain available under the MIT License, preserved as `licenses/LICENSE-1.x-MIT`. Rights already granted under MIT for the 1.x line are unaffected.
- The repository stays public.

### Version

- Canonical version and every mirror bumped to 2.0.0. The `flow-driver` CLI banner now reports 2.0.0, and `scripts/sync_version.py` tracks it so the banner stays in sync with the canonical version.

### Documentation

- README license badge, facts table, and License section updated for the relicense. Self-hosting status condensed with a link to the full breakdown. Version-pinned framing removed from the intro.

## [1.0.2] - 2026-08-24

Flow 1.0.2 is a patch release over the Flow 1.x compatibility contract. It does not promote, remove, or incompatibly change any Stable 1.x syntax or API, and the runtime ABI remains version 1.

### Stable compiler hardening

- Continued self-hosted `flowc` convergence without widening the Stable surface: cross-module monomorphization naming policy and AST-aware overload candidate selection now have native Flow implementations and focused regression coverage.
- Kept the portable C backend as the Stable 1.x semantic baseline. The self-hosting work included here is implementation convergence, not a declaration that the larger Python-retirement programme is complete.

### Experimental backend correctness and GPU work

- Closed MLIR parity gaps exposed by the executable `flow-idiomatics` corpus and fixed exhaustive control-flow lowering so terminal matches, `llvm.unreachable`, and dead statements are handled consistently.
- Added an Experimental SPIR-V-to-Metal path using SPIR-V as the shared GPU artifact and lowering it to MSL / metallib where the host toolchain is available. This does not change the Stable portable-C contract.
- Added and surfaced a 64-example photoreal FSL shader gallery, increasing executable shader coverage and making the graphics surface easier to inspect without promoting that surface to Stable.

### Developer experience

- Flow 1.0.2 establishes the release workstream for compiler-aware idiom advice shared by `flow check`, editor tooling, and future pull-request review. Only implementation that is merged, regression-tested, opt-in, and compatible with the Stable 1.x contract may be included in the final tag; the release does not invent or standardize future syntax merely to provide style suggestions.

### Release discipline

- 1.0.2 is prepared through the reproducible patch-release workflow introduced for 1.0.1, which synchronizes version mirrors and changelog metadata from this release-notes file.
- The final tag must be cut from the exact reviewed tree that passes the Tier-1 qualification, strict corpus, executable-documentation, bootstrap/self-host, and release-artifact gates.
- User-facing Homebrew metadata must be synchronized from the exact published 1.0.2 artifact and SHA-256 rather than from a guessed or pre-publication digest.


## [1.0.1] - 2026-08-23

Flow 1.0.1 is a stabilization patch over the Flow 1.0 compatibility contract. It does not promote, remove, or incompatibly change any Stable 1.x syntax or API.

### Stable compiler hardening

- Continued self-hosted `flowc` convergence without widening the Stable surface: native overload matching primitives, a multi-signature overload table, a minimal expression-type classifier, and canonical AST type-name normalization now have dedicated Flow implementations and regression coverage.
- Made the repository changelog canonical and CI-enforced so the source version, root release index, and detailed release history cannot silently drift apart.
- Kept the portable C backend and the existing Stable 1.0 language and CLI contract unchanged. Pending MLIR parity work and incomplete self-hosting integration are intentionally excluded from this patch release.

### Experimental correctness fixes

- The legacy dynamics/`dsys` expander now rejects invalid dimensions and explicit A/B/C matrices whose element counts do not match `n*n`, `n*m`, and `p*n`, producing a DSL error instead of misleading downstream C failures.
- Generated dynamics setup now preserves an existing one-line `main` body instead of joining it to the generated expansion comment. Zero-input systems and schematic declarations retain their prior behavior.

### Release discipline

- 1.0.1 carries only changes merged to `main` and exercised by the repository CI and Tier-1 qualification path.
- Large unmerged MLIR parity work and draft overload integration remain post-release work rather than being rushed into a patch tag.


## [1.0.0] - 2026-08-22

Flow 1.0 establishes the first explicit compatibility contract for the language rather than freezing every feature currently present in the repository.

### Stable 1.0 core

- The self-hosted `flowc` compiler is the canonical production host for Stable Flow; the Python implementation remains a reference/bootstrap oracle.
- The portable C backend is the Stable production target for the declared Stable language core.
- Linux x86-64 and macOS arm64 are the initial Tier-1 platforms. Their compiler/package/install path is continuously qualified and release publication repeats qualification on the exact tag.
- Stable CLI and manifest behavior is defined in `STABILITY.md`; runtime ABI version `1` records the deliberately narrow C/FFI-visible binary-compatibility boundary.
- The permanent conformance corpus compares observable behavior between the Python reference path and self-hosted `flowc`.

### Explicitly Experimental

Algebraic effects, dynamics/`dsys`, verification syntax, advanced/partial language forms, specialised standard-library domains, MLIR/JIT, CUDA and other non-C targets continue to ship for real use but are outside the 1.x compatibility promise until separately promoted. Multi-shot continuation semantics remain Reserved/Future.

### Release engineering and documentation

- `v1.*` publication is blocked until the exact tag passes stability completeness, strict documentation verification, Stable conformance, strict corpus checks, bootstrap/self-host qualification, Tier-1 package rebuild/use and bounded release fuzzing.
- Official documentation now has zero ordinary `flow` debt: every executable Flow fence is compiler-verified, every deliberate rejection is an `expect-error` test, and illustrative/incomplete notation is explicitly marked `flow-pseudocode` rather than hidden behind `ignore=`.
- The C toolchain floor is capability-based and exercised as a strict C11 contract instead of being tied to an arbitrary Clang/GCC version number.
- The 1.x security-support lifecycle, coordinated-disclosure policy and release trust-boundary regression checks are documented and enforced.

## [0.12.0] - 2026-08-19

Range algebra is the new language feature. The rest of this release is seven
defects, five of them silent: the compiler accepted the program, emitted C
that built without error, and produced the wrong answer.

Six of the seven were found by compiling and running the code in the
documentation. `flow test --tier2` covers `tests/` and `examples/`, and
nothing in either returns a fixed-size array, concatenates a string with an
i64, or reads a value past a `defer`.

### Added: range algebra

Two ranges compose with `|` for union and `&` for intersection inside `sum`:

```flow
println(sum(0..1000 step 3 | 0..1000 step 5))   # 233168
println(sum(0..1000 step 3 & 0..1000 step 5))   # 33165
```

The intersection of two arithmetic progressions is itself an arithmetic
progression, found by CRT, so union reduces to `sum(A) + sum(B) - sum(A & B)`
and both land on the closed form. Literal bounds fold to one constant at
parse time at any depth; runtime bounds become a single helper call with each
bound evaluated exactly once. `&` binds tighter than `|`.

Limits are compile errors with a message rather than silent truncation: eight
ranges folded, one operator between two ranges at runtime. Ranges are still
not values. See [Ranges and range algebra](../language/ranges.md). (#476)

### Fixed: wrong answers

- **Returning `array<T, N>` returned garbage.** The C backend lowered it to
  `T*` over automatic storage, so the caller read a frame that no longer
  existed. All 25 stdlib functions returning a fixed-size array were
  affected, and `lib/stdlib/audio/scales.flow` was entirely non-functional.
  The value now travels in a wrapper struct. clang had been printing
  `-Wreturn-stack-address` on every build. (#573)
- **Nested `array<array<T, N>, M>` was an array of pointers**, each into the
  frame that built them. It is now a real 2D array behind a row typedef,
  which also makes `rows[0][0]` one load instead of two. (#575)
- **`defer` ran before the return value was read**, so `return data[3] - 40`
  after `defer free(data)` read freed memory: deterministically wrong rather than
  intermittently. A return inside a nested block skipped defers altogether.
  Both defects were in the C and the MLIR backend. (#594)
- **String concatenation inferred a numeric type.** `"i64=" + v` printed the
  concatenated pointer and `"f64=" + f` printed `0.000000`. There was no
  string case in the `+` inference at all; it worked only for operand types
  the numeric rules failed to recognise. (#577)
- **A cast had no type.** `x as T` fell through to the `i32` default, so
  `"sql" + (buf as string)` formatted the buffer pointer with `%d` into a
  64-byte stack buffer. (#577)

### Fixed: misleading diagnostics

- An undeclared type reported as a type failing to match itself: `Variable
  'p' initialized with Point but annotated as Point`. It now says the
  annotation names nothing in scope. What the checker accepts is unchanged.
  (#571)
- A capability used as a value reported `Undefined variable 'UnitCounter'`
  under strict checking, and under `--lenient` reached the backend and
  emitted C referencing a symbol nothing defines. Both now name the
  construct and point at `handle`. `--lenient` gained a class of error it
  does not downgrade, since compiling anyway would emit C that cannot build.
  (#561)

### Documentation

Every code block in `lib/stdlib/audio/README.md` failed to compile. Three
sections named functions that were never written, and the sequencers were
called with a voice argument that `livecode.flow`'s own comment shows was
planned and never added. (#574)

`from=` on a fenced block asserts it still appears in the `.flow` file it is
copied from. 42 blocks sit next to a link to a file and 34 no longer appear
in it; the eight that are still verbatim are now locked. (#582)

Unverified documentation examples: 235 to 221.


## [0.11.1] - 2026-08-14

Patch release. 0.11.0 shipped its headline feature broken on Linux: every
`@cImport` program emitted C that clang rejected against glibc headers. macOS
was unaffected and its own tests could not catch it, for the reason in the
last bullet below.

### Fixed: @cImport on Linux

`@cImport` emitted C that clang rejected on glibc, so every `@cImport` test
failed in CI while macOS stayed green. Four defects, each hiding the next:

- `monomorphize` rebuilt declarations without carrying `is_c_import` across
  (133 marks in, 12 out). The C generator uses that flag to suppress what the
  imported header's own `#include` already provides, so every imported
  prototype and type was re-emitted and collided with the real header. This
  also silently disabled the existing prototype skip.
- `resolve_c_imports` marked only `FunctionDecl`, leaving imported types
  unmarked. A header with an anonymous struct typedef (glibc's `lldiv_t`)
  produced a second `typedef struct lldiv_t lldiv_t;`.
- Types named only in an imported signature were assumed to be structs and
  forward-declared, so `devname(dev_t, mode_t)` emitted
  `typedef struct dev_t dev_t;` against a header where `dev_t` is an `int`.
- `_preprocess_header` fell back to another preprocessor only on
  `FileNotFoundError`. Where `cpp -P -` exists but fails (some macOS
  installs), it returned empty and `@cImport` imported nothing at all, which
  is why the feature looked fine locally while being broken in CI. Empty
  output now falls through to `clang -E`, then `gcc -E`.

Also strips `_Nonnull` / `_Nullable` / `_Null_unspecified` when parsing. Those
are qualifiers, not part of the type, and two distinct signatures were
mangling to the same C identifier.

Covered by `tests/unit/test_c_import_no_redeclare.py`, which uses a fixture
header rather than a system one so it asserts the same thing on every
platform, and compiles the generated C with clang.

## [0.11.0] - 2026-08-13

### Zero-bridge C interop

- `@cImport("header.h") as alias` parses a C header and makes its
  declarations available to Flow without a hand-written binding layer.
  Backed by `src/flow/c_header_parser.py`, covering typedefs, structs,
  enums, function signatures, and opaque types.
- `@cInclude("header.h")` emits an include with no Flow-side binding.
- `@cEmbed("raw C")` emits C verbatim after the standard includes and
  before the Flow runtime helpers, for static inline helpers and macro
  wrappers that cannot be expressed as extern declarations. Multiple
  directives accumulate.
- `extern type Name` declares an opaque C type usable behind `ptr<Name>`.
- `cfn(A) -> R` types a plain C function pointer, so callbacks such as
  `qsort` comparators and `pthread_create` entry points take Flow
  functions directly.
- The C header parser is ported to Flow as `compiler/src/c_parser.flow`,
  and `@cImport` / `@cEmbed` / `cfn` are implemented in the self-hosted
  compiler as well as the Python host.
- Tests cover `string.h`, `time.h`, `sys/stat.h`, stdlib, Python, and
  Julia headers.

### BLAS and LAPACK

- `lib/stdlib/blas.flow` bindings over Apple Accelerate on macOS and
  OpenBLAS on Linux: `gemm`, `solve`, `matmul`, `eye`, `ones`, and
  in-place variants for allocation-free use.
- `benchmarks/blas_vs_naive.flow` and [BLAS bindings](../blas-bindings.md).

### Self-hosted compiler (`flowc`)

Roughly thirty changes closing the gap between `flowc` and the Python
host on real language surface:

- Parser: semicolons and `elif`, `not`, keyword field names, keyword
  `let` names, trailing commas in array literals, scientific notation,
  hex literals, `DOTDOT` lexing, newline-separated struct fields,
  statement attributes, type aliases, generic structs, `&`/`[T]` types,
  `export type`, unit declarations, function pointer types, effect and
  capability blocks, postfix calls, extern functions and extern block
  signatures.
- Types and codegen: `println`/`print` intrinsics, `stdbool.h` emission
  for `bool`, wider integer types, bitwise `~ & | ^`, shift operators,
  compound assignment, top-level `let`, `array<T, N>` struct fields and
  top-level lets emitted as `T name[N]`, `c64`/`c128` complex
  constructors, self-referential struct pointer fields via struct tag,
  `return void` lowered to a bare `return`, string-typed identifier
  detection for `str_concat`, stdlib import resolution and `math.h`.
- Skips Flow-defined functions that shadow C standard library names, with
  an expanded libc skip list.
- Lenient bundle typecheck and `fir_analysis`.

### RF and units (W0)

- `c64` / `c128` complex types over C99 `_Complex`, with constructors and
  `creal`/`cimag`/`cabs`/`carg`/`conj`/`cexp`/`clog`/`csqrt`/`cpow`.
- `lib/stdlib/rf.flow`: `IQ` alias, distinct `IQSample`, and `Signal<R>`
  carrying its sample rate as a phantom type parameter, so mixing rates
  is a compile-time error.
- Quantity literal syntax (`3.14 Hertz`) and `lib/stdlib/units_si.flow`.
- `examples/rf/`: DFT, IQ mixer, SDR receiver.

### DSP pipelines (W1)

- `lib/stdlib/dsp.flow` with `map`, `filter`, `reduce`, `scan`,
  `zip_with`, `scale`, `offset`, `clip`, `sum`, `dot`, chained with `|>`.
- Compile-time fusion of adjacent `map` / `scale` / `offset` stages.

### Safety profiles

- MISRA 17.2 and 17.4 enforced at type-check time; `println` routed
  through `FLOW_LOG`.
- `@safe` / `@unsafe` annotations, `analyze`, and certification docs.
- `@max_iterations` required on `while` under the safety and flight
  profiles.
- `--profile flight` bans compiler-injected heap allocation, including
  the temporary arena.

### Analysis

- WCET and stack depth analysis.
- Cost-based multi-implementation selection generalised beyond `sort`.

### MLIR

- Large unsigned integer literals exceeding signed i32 range are
  converted to two's complement representation.
- `CastExpression` wrapping a `Literal` and `UnaryOperation` negation on
  a `Literal` are handled in module static constant emission.
- String interning and static LLVM array global emission for
  pointer/string element arrays.
- Constant static initialisation; the unsigned flag is dropped on a
  no-op cast to a signed type.

### Fixes

- Nested assignment expressions lower correctly in the C generator.
- Overload resolution treats `string` and `ptr<i8>` as compatible.
- `-O2` is the default optimisation level; pointer address type check.
- `strtod` fix, `--export` ABI, wasm32 data layout, Python runner.

### Removed

- Runtime overflow-checked arithmetic codegen (`FLOW_CHECKED_*` macros,
  `flow_overflow_handler`, `flow_div_by_zero_handler`,
  `flow_shift_ub_handler`). The `overflow_check` parameter on
  `flow_to_c` and `CGenerator` is gone. Literal div-by-zero and shift UB
  are still rejected at type-check time.
- `--emit-manifest` / `--manifest-format` CLI flags and the
  `safety_manifest` module. `--profile safety` still sets strict C
  compiler flags (`-Werror -pedantic`).

  Both were introduced during the 0.10.0 cycle and removed before this
  release, so the corresponding 0.10.0 notes below no longer describe
  shipped behaviour.

### Fixed

- `examples/morphogenesis/hexagonal_ca.flow` reseeded to a permanent dot. The
  crystal span and frozen count were only recomputed inside the growth step,
  and that step was itself gated on the span. Once the crystal filled the
  lattice the gate latched shut: every restart (auto, `R`, or a preset change)
  reseeded the lattice while the HUD kept reporting the stale pre-restart
  figures, and the crystal never grew again. Restarts now clear the span and
  frozen count, and the three duplicated restart paths are one branch.

### Documentation

- Repaired 16 broken relative links across README, ROADMAP, and the docs tree.
  Most were stale paths (`docs/project/ROADMAP.md` for a file at the repo root,
  proof directories still pointing at the retired `third-party/flow-verify/`
  tree). Two README entries pointed at documents that were never written
  (`docs/vision/physical-systems.md`, `docs/language/best-practices.md`) and now
  point at the material that exists.
- `scripts/check_doc_links.py` verifies relative links resolve in the tree, and
  runs as an ungated CI job. It skips the six basenames `build_wiki.py`
  generates into the published site, which are absent from the tree by design.

### Release engineering

- `scripts/sync_version.py` makes `src/flow/version.py` the single source of
  truth for the version and rewrites every mirror from it: `flow.toml`,
  `pyproject.toml`, `CITATION.cff`, the README table, the language spec
  header, the three strings in the `flow` driver, and the Homebrew formula.
  `--check` verifies without writing, `--set X.Y.Z` bumps.
- CI gains an ungated `Version consistency` job running `--check`. The
  drift-prone files sit outside every existing paths filter, so the job
  deliberately runs on every push.
- `.github/workflows/version-bump.yml` syncs the tree on a `v*` tag push (or
  manual dispatch) and opens a PR. The Homebrew formula is only touched once
  the release tarball is actually published, with a digest computed from it
  rather than guessed.

## [0.10.0] - 2026-08-08

### MLIR / WASM epic #221 (complete)

- **MLIR backend on par with C** for the affected surface: `uN`/`null`/
  memref coercions, bitwise and shift ops lowered to `arith`, per-function
  symbol-table restores, module globals in loops/if/vectorizer, variadic
  externs (`...`) with `llvm.call vararg`, fixed-size arrays as `llvm.array`
  struct fields, and static string-array globals.
- **WebAssembly gallery**: 118 Flow examples compiled to `site/wasm/`.
- **wasm crossings**: CPython embedding routed to Pyodide, browser file I/O
  (MEMFS + IDBFS), host-page-sized canvas.
- SPIR-V GPU emission advanced alongside the CPU backend.

### Compiler frontend

- `flowc` self-hosting: checked-in bootstrap, whole-compiler self-compile
  three generations deep, CI-gated; string concatenation and inferred C type
  for unannotated `let`.
- `flow explain` subcommand with the float total-order resolution.
- Cost-based plan selector for `sort`/`find` (merge/quick/gap/heap
  families), adaptive ordering benchmark with measured numbers.

### Language

- Lifetime domain annotations and their four checks; frame domain wired to
  the arena; LSP hover for `@lifetime`; an audio example split across all
  four domains.
- Float total order per the spec.

### Standard library

- `render3d`: software 3D renderer with pipeline documentation and measured
  rates.
- `psychstats` and `experiment`: the analysis and presentation halves of
  experiment support; `automata` cellular-automaton framework.
- Audio safety chain, WAV render target, and DSP fixes.

### Safety profiles

- `--profile safety` enables opt-in overflow-checked signed integer
  arithmetic (`__builtin_*_overflow`), division by zero guards, and shift
  undefined behaviour rejection at compile time (literals) and runtime.
- `-Werror` enforced on all C output under the safety profile.
- UBSan, ASan, and TSan available via `FLOW_UBSAN=1`, `FLOW_ASAN=1`,
  `FLOW_TSAN=1` environment variables.
- `--emit-manifest` produces a structured compliance report mapping each
  invariant to MISRA/CERT rules with PROVEN, REJECTED, or REQUIRES EVIDENCE
  status.

### Runtime

- `flow_rt_sysinfo` reduced to syscalls and compile-time facts; race
  detection relocated to `lib/runtime/race.flow`; zombie headers deleted.

### Examples and gallery

- Morphogenesis wave-2 (19 examples, gallery GIFs); genetics suites; planet
  pipeline (cubesphere, tectonics, elevation).
- Games: physics3d, raycast_shooter, Icy Tower, The Falling Sand Game,
  billboard particles; software-3D clips recorded offline.
- Numerical: Carrier-Greengard-Rokhlin adaptive FMM.

### Branding, editor, CI

- Flow logos replace text F glyphs; VS Code uses the logo as the `.flow`
  icon.
- CI/Discord: rich embeds via a single action, worded `#announcements`,
  PR notices, docs deploy pings, and a `#projects` forum for releases.

## [0.2.0] - 2026-01-08

### Added
- **Metal GPU Integration**: Native Apple Silicon GPU support
- **GPU Runtime**: Comprehensive GPU backend system with Metal, CUDA, and OpenCL support
- **Metal Runtime API**: Complete Metal framework integration for macOS
- **GPU Memory Management**: Unified memory architecture support
- **Shader Compilation**: Metal Shading Language (MSL) code generation
- **Performance Benchmarking**: GPU vs CPU performance comparison tools
- **Documentation Wiki**: MkDocs-based HTML documentation system
- **Project Organization**: Restructured documentation and cleaned up root directory

### Features
- **Metal GPU Backend**:
  - Automatic Metal detection on Apple Silicon
  - Metal shader compilation and execution
  - GPU memory allocation and management
  - Unified memory architecture optimizations
  - Real-time GPU information and statistics

- **GPU Programming**:
  - Cross-platform GPU backend detection
  - GPU kernel generation from FLOW functions
  - Memory transfer between host and device
  - Synchronization and error handling

- **Documentation System**:
  - HTML wiki with Material theme
  - Live preview and hot reload
  - Search functionality
  - Responsive design for mobile
  - Organized navigation structure

### Examples
- **Metal GPU Examples**: Metal FFT, audio processing, image filtering
- **Performance Benchmarks**: GPU vs CPU performance comparisons
- **GPU Integration**: Real-world GPU computing examples

### Documentation
- **Graphics Programming Guide**: Complete Metal GPU documentation
- **Core Library Reference**: GPU runtime API documentation
- **Metal Examples**: Comprehensive GPU programming examples
- **Project Documentation**: Organized project structure and changelog

### Architecture
- `src/flow/metal_runtime.py` - Metal GPU backend implementation
- `src/flow/gpu_integration.py` - Cross-platform GPU integration
- `src/flow/gpu_runtime.py` - Generic GPU runtime interface
- `docs/` - Complete MkDocs documentation system
- `mkdocs.yml` - Documentation configuration

## [0.1.0] - 2026-01-05

### Added
- Initial FLOW language implementation
- Recursive descent parser with full tokenizer
- C code generation backend for reliable execution
- MLIR generation backend (experimental)
- Struct support with field access
- OOP-style examples with method-like functions
- Composition examples with nested structs
- Classic algorithm examples (factorial, fibonacci, GCD, sorting)
- Modern Python package structure
- CLI tool with run/compile/test commands
- Comprehensive documentation

### Features
- **Language Features**:
  - Static typing with explicit annotations
  - Functions with parameters and return types
  - Control flow (if/else, while)
  - Struct definitions and literals
  - Field access (including chained access)
  - Variable declarations and assignments
  - Binary and unary operations
  - Function calls

- **Toolchain**:
  - `flow run <file>` - Compile and execute
  - `flow compile <file>` - Compile only
  - `flow mlir <file>` - Generate MLIR
  - `flow test` - Run all tests
  - `flow examples` - List available programs

- **Backends**:
  - C backend (production-ready)
  - MLIR backend (experimental)

### Examples
- **Standard Programs**: hello_world, factorial, fibonacci, GCD, power, palindrome, prime_numbers
- **Algorithms**: bubble_sort, simple_search
- **OOP**: oop_person, oop_counter
- **Composition**: composition_car_engine, composition_team_employee
- **Data Structures**: stack implementations

### Architecture
- `src/flow/parser.py` - Tokenizer and recursive descent parser
- `src/flow/c_generator.py` - C code generation with struct support
- `src/flow/mlir_generator.py` - MLIR dialect generation
- `src/flow/transpiler.py` - Main CLI interface
- `flow` - Shell script CLI wrapper
- `pyproject.toml` - Python packaging metadata

## [0.2.0] - 2025-01-05

### Added
- **String Support & I/O**
  - String literals with double quotes: `"Hello, FLOW!"`
  - `print()` intrinsic for strings, integers, and floats
  - LLVM global string constants and printf integration

- **Array Types**
  - `array<T>` - dynamic arrays: `array<f32>` → `memref<?xf32>`
  - `array<T, N>` - sized arrays: `array<f32, 100>` → `memref<100xf32>`
  - `T[]` shorthand syntax: `f32[]` → `memref<?xf32>`
  - `[T; N]` Rust-style syntax: `[f32; 100]` → `memref<100xf32>`
  - Array indexing with `arr[i]` syntax
  - `memref.load` and `memref.store` MLIR lowering

- **Pointer Types**
  - `ptr<T>` syntax: `ptr<f32>` → `!llvm.ptr`

- **For Loops**
  - Range-based loops: `for i in 0..n { ... }`
  - Step support: `for i in 0..n step 2 { ... }`
  - Proper `scf.for` MLIR lowering with index types

- **Parallel Constructs**
  - `parallel for i in 0..n { ... }` syntax
  - `scf.parallel` MLIR lowering for auto-parallelization

- **LLDB Debugger Integration**
  - `tools/flow_debug.py` for breakpoint debugging
  - C shim wrapper for meaningful LLDB breakpoints
  - Debug symbol generation with `-g` flag

- **SIMD Verification**
  - `tools/simd_check.py` for detecting SIMD instructions in assembly
  - LLVM vectorization remarks support
  - Assembly emission for manual inspection

### Fixed
- Mixed `index`/`i32` arithmetic with automatic `arith.index_cast`
- Duplicate `_main` symbol conflict in debugger builds
- MLIR pass pipeline nesting for LLVM 21 compatibility
- String length calculation for escape sequences

### Tests
- Added `test_print_string.flow` - string and print intrinsic
- Added `test_array_types.flow` - array and pointer type syntax
- Added `test_for_parallel.flow` - for loops and parallel constructs
- Added `test_simd_saxpy.flow` - SIMD vectorization regression test
- Added `test_array_index_read.flow`, `test_array_index_write.flow`
- Added `test_nested_array_access.flow`, `test_int_memref.flow`
- All 51 tests passing

## [0.3.0] - 2025-01-05

### Added
- **DWARF Debug Info**
  - `--debug-info` flag for transpiler to emit LLVM debug metadata
  - Source file tracking in MLIR module attributes
  - Compile unit debug info for source-level debugging

- **Loop-Carried Variables**
  - Automatic detection of variables assigned inside loops
  - `scf.for` with `iter_args` for proper SSA form
  - `scf.yield` for passing values between iterations
  - Correct handling of accumulator patterns (e.g., `sum = sum + i`)

- **IntelliSense / LSP Support**
  - `src/flow/lsp_server.py` - Full LSP server implementation
  - Code completion for keywords, types, functions, and symbols
  - Hover information for functions and structs
  - Go-to-definition support
  - Document symbol outline
  - VS Code extension in `third_party/integrations/vscode/flow-language/`
  - TextMate grammar for syntax highlighting

### Tests
- Added `test_loop_carried.flow` - loop-carried variable accumulator test
- All 52 tests passing

## [0.4.0] - 2025-01-05

### Added
- **Enhanced MLIR Optimization Passes**
  - `src/flow/mlir_optimizer.py` - Full optimization pipeline
  - Optimization levels: O0, O1, O2, O3
  - Available passes: canonicalize, CSE, SCCP, affine-loop-fusion
  - `--optimize`, `--opt-level`, `--no-vectorization`, `--no-loop-fusion` flags
  - `--opt-report` for detailed optimization statistics
  - `tools/flow_jit_opt.py` - JIT with optimizations enabled
  - Automatic memref casting for type compatibility
  - Fixed array literal generation to use memref instead of tensor

### Fixed
- Array literal generation from `tensor.from_elements` to memref allocation + stores
- Function call type mismatches with automatic memref casting
- MLIR optimizer pass pipeline to use only available passes

### Tests
- Added `test_optimization.flow` - optimization test with vectorizable loops
- All 53 tests passing

## [0.5.0] - 2026-01-08

### Major Release - Project Cleanup & Documentation Overhaul

### Added
- **Complete Documentation System**
  - Wiki-style documentation rivaling Rust/C++/Mojo quality
  - Comprehensive getting-started guide with installation instructions
  - Beginner/Intermediate/Advanced tutorials with progressive learning paths
  - Complete language reference with syntax, types, and features
  - Standard library documentation with API reference
  - Organized example gallery with 9 categories and detailed READMEs
  - Cross-references and navigation between all documentation sections

- **Enhanced Type System**
  - Full u8 integer type support in C generator
  - Complete integer type mapping: u8, u16, u32, u64, i8, i16, i32, i64
  - Floating point type support: f32, f64
  - Fixed stdio.h include for printf support
  - Proper C type generation for all FLOW types

- **Graphics Module Foundation**
  - Created `src/graphics.flow` with comprehensive graphics types
  - Color types: Color (u8 RGBA), RGB, RGBA with utility functions
  - Geometry types: Point, Point2D, Rectangle, Rect2D
  - Color creation functions: color_rgb(), color_rgba(), color_black(), etc.
  - Point and rectangle utilities: point(), rect2d(), clamp functions
  - Type-safe graphics operations ready for import system

- **Project Organization**
  - Moved 7 misplaced examples from tests/ to examples/
  - Removed temporary files (bench_log.txt, srir_demo.txt, debug_test.flow, etc.)
  - Organized tests into proper categories: core/, stdlib/, gpu/, experimental/, misc/
  - Created comprehensive project structure documentation
  - Professional folder organization with clear separation of concerns

- **Example Gallery Enhancement**
  - 27 working examples organized into 9 categories:
    - basic/ (3 examples): Hello World, Fibonacci, Loops
    - data-structures/ (3 examples): Stack, Composition, OOP
    - algorithms/ (3 examples): Bubble Sort, GCD, Power
    - graphics/ (3 examples): SRIR demos, PPM generation
    - performance/ (3 examples): SIMD, Matrix multiplication
    - effects/ (3 examples): Algebraic effects demonstrations
    - modules/ (3 examples): Module system examples
    - gpu/ (3 examples): GPU FFT and parallel computing
    - advanced/ (3 examples): JIT compilation, Turing machines
  - Comprehensive README files for each category with explanations
  - Cross-references to tutorials and reference documentation
  - Progressive difficulty from basic to advanced concepts

### Documentation Structure Created
```
docs/
├── README.md - Main documentation hub with navigation
├── getting-started.md - Installation and first program guide
├── language/ - Complete language reference
│   ├── README.md - Language overview and navigation
│   └── overview.md - Language philosophy and design
├── library/ - Standard library documentation
│   ├── README.md - Library overview and organization
│   └── overview.md - Library introduction
├── tutorials/ - Step-by-step learning guides
│   ├── README.md - Tutorial index and learning paths
│   ├── beginner.md - Basic concepts and syntax
│   ├── intermediate.md - Modules, patterns, error handling
│   └── advanced.md - Effects, graphics, performance
├── reference/ - Quick reference materials
│   ├── README.md - Reference index
│   └── api.md - Complete API documentation
└── examples/ - Organized example gallery
    ├── README.md - Examples overview and navigation
    ├── basic/README.md - Basic examples guide
    ├── data-structures/README.md - Data structure examples
    ├── algorithms/README.md - Algorithm implementations
    ├── graphics/README.md - Graphics programming examples
    ├── performance/README.md - Performance optimization examples
    ├── effects/README.md - Algebraic effects examples
    ├── modules/README.md - Module system examples
    ├── gpu/README.md - GPU computing examples
    └── advanced/README.md - Advanced programming examples
```

### Enhanced Language Features
- **Struct Memory Layout**: Complete struct support with proper field offsets
- **Field Access**: Nested field access with type resolution
- **Type Safety**: Compile-time checking for all operations
- **Memory Management**: Manual and automatic memory control
- **Effects System**: Algebraic effects and handlers
- **Module System**: Import/export functionality (ready for implementation)

### Standard Library Foundation
- **Core Types**: Enhanced integer and floating-point type support
- **Graphics Module**: Complete graphics type system with utilities
- **Math Functions**: Mathematical operations and constants
- **String Operations**: Text processing and manipulation
- **Array Operations**: Data structure utilities and algorithms
- **Testing Framework**: Unit testing and benchmarking tools

### Performance Improvements
- **C Generator Optimization**: Enhanced type mapping and code generation
- **Memory Efficiency**: Proper type sizes and alignment
- **Compilation Speed**: Improved parsing and code generation
- **Runtime Performance**: Optimized struct field access and memory layout

### Quality Assurance
- **Test Suite**: All 101 tests passing with comprehensive coverage
- **Documentation**: Complete, professional documentation with examples
- **Code Quality**: Clean, organized codebase with proper structure
- **Developer Experience**: Professional project organization and tools

### Statistics
- **110 files changed** in this release
- **13,615 insertions, 80 deletions**
- **27 working examples** across 9 categories
- **Complete documentation** rivaling major languages
- **Full type system** with proper integer support

## [0.6.0] - 2026-01-08

### Major Release - Import/Export System & GPU Integration

### Added
- **Complete Import/Export System**
  - Full module system with export declarations
  - Import statement resolution with circular import detection
  - Module symbol tracking and validation
  - Standard library integration with math module
  - Relative and absolute import paths
  - Export control for public vs private symbols

- **Multi-Backend GPU Integration**
  - CUDA backend for NVIDIA GPUs
  - OpenCL backend for cross-platform GPU support
  - Metal backend for Apple Silicon/Mac (optimized for M1/M2/M3)
  - Auto-detection of best available GPU backend
  - GPU runtime with memory management and data transfer
  - GPU shader compilation (CUDA PTX, OpenCL, Metal MSL)

- **Apple Silicon Metal Support**
  - Native Metal framework integration
  - Metal Shading Language (MSL) code generation
  - xcrun-based Metal shader compilation
  - Unified memory architecture optimizations
  - Apple Silicon-specific performance tuning

- **Enhanced Module System**
  - ModuleResolver with dependency tracking
  - Symbol collision detection and resolution
  - Circular import detection and reporting
  - Export validation and symbol management
  - Module information and analysis tools

- **GPU Runtime Library**
  - Cross-platform GPU backend abstraction
  - Memory allocation and management
  - Data transfer between host and device
  - Kernel launch and synchronization
  - Performance benchmarking tools

- **GPU Code Generation**
  - CUDA C kernel generation from FLOW functions
  - OpenCL kernel generation
  - Metal Shading Language generation
  - Type mapping between FLOW and GPU languages
  - Kernel parameter handling

### Enhanced Language Features
- **Print Function**: Added proper print() intrinsic support in C generator
- **Module Integration**: Enhanced transpiler with module resolution
- **GPU Compilation**: GPU backend selection and compilation
- **Performance Tools**: GPU vs CPU benchmarking capabilities

### New Examples
- **Import/Export Demo**: Complete module system demonstration
- **Metal GPU Demo**: Apple Silicon GPU integration example
- **GPU Integration Demo**: Multi-backend GPU computing example
- **Math Module**: Comprehensive standard library module

### Documentation
- **Module System**: Complete import/export documentation
- **GPU Integration**: Multi-backend GPU programming guide
- **Metal Support**: Apple Silicon optimization documentation
- **Standard Library**: Module development guidelines

### Statistics
- **3 New GPU Backends**: CUDA, OpenCL, Metal
- **Complete Module System**: Import/export with validation
- **Apple Silicon Optimized**: Metal backend for M-series chips
- **Cross-Platform GPU**: Automatic backend detection
- **Enhanced Toolchain**: GPU compilation and execution

### Platform Support
- **macOS**: Full Metal support with Apple Silicon optimization
- **Linux**: CUDA and OpenCL backend support
- **Windows**: CUDA backend support (OpenCL planned)
- **Cross-Platform**: Automatic GPU backend detection

## [0.9.0] - 2026-08-05

### Consolidation release

Every open branch, worktree, stash, and PR merged into `main`; the repository
now has a single branch tagged `v0.9.0`.

### Added
- **Go-style concurrency runtime**: fibers, channels (`Chan<T>` with monomorphization), select, work stealing, netpoll, multi-shot continuations, TLS/HTTPS accept loop, HTTP over fibers. C kernels under `runtime/`, Flow wrappers under `lib/runtime/`, 25 examples under `examples/concurrency/`.
- **Package registry**: `registry/` with 16 seed packages and ecosystem demo projects.
- **Pipeline `choose`**: state-driven stage selection: `x |> choose sel { A => f, B => g }`.
- **VS Code extension 0.3.0**: debug adapter, test explorer, snippets, file icon, published under the `quilio` Open VSX namespace; `flow-pack` and `flow-themes` companions.
- **Recorded demo gallery**: headless `flow record` backend and GIFs regenerated from the real programs.
- Runtime-in-Flow build wiring (`flow_runtime_flow_sources`), `FLOW_CFLAGS` / `FLOW_TSAN` overrides, OpenSSL and OpenMP probes.

### Changed
- **Stricter type checking**: `let` immutability enforced (use `let mut`), bool vs i32 distinction, overload arity checks; corpus updated.
- LANGUAGE_SPEC refreshed to match shipped surfaces; spec version now tracks the release.
- Version metadata aligned to **0.9.0** (`flow.toml`, `pyproject.toml`, wiki hero).

### Notes
- flowc self-hosting is through Phase D slice 1 (pip-free Stage-A compile in CI); Python remains the production compiler.
- Known strict-checker gaps carry `flow:lenient` pragmas with board cards (generic channel intrinsics, string vs byte-buffer coercions, capability parameters).

## [0.8.0] - 2026-08-05

### Official public release

First annotated git tags and GitHub Releases for Flow. Documentation ships from
[GitHub Pages](https://flooooooooooow.github.io/flow/). VPS wiki deploy is disabled.

### Added
- **Self-hosting bootstrap (`flowc`)**: Flow-written Stage-A compiler under `compiler/` (lexer, parser, AST, cgen, typecheck, resolve, roundtrip/self-emit). Plan: `docs/project/self-hosting.md`.
- **Declarative ordering**: `xs |> sort` / `sortBy` (Phase 1).
- **GPU / unified memory** + fill-shader surface language.
- **Dynamics namespaces**, connect composition, `always`/`never` constraints, units, RK4 solver path.
- **GitHub Pages** wiki deploy (`.github/workflows/wiki.yml`); community files (`CODE_OF_CONDUCT`, `SECURITY`, `CITATION.cff`).
- **Homebrew tap** packaging (when `packaging/homebrew` lands on `main`)
### Changed
- Docs homepage and badges point at `flooooooooooow/flow`.
- Version metadata aligned to **0.8.0** (`flow.toml`, `pyproject.toml`, wiki hero).

### Notes
- Production compiler remains Python (`src/flow/`) with `flowc` as the self-host ladder (Phases A-E on the roadmap).
- Prior unreleased notes below are folded into this cut.

## [0.7.0] - 2026-02-09

### Security Audit & Hardening

A comprehensive security and quality audit was performed across the entire codebase.
98 issues were filed and systematically triaged. As of Feb 10, 2026, all 98 have been resolved (100%).

### Fixed - Critical Security
- **CLI shell injection** (#83): Unquoted variable interpolation in the `flow` shell script allowed arbitrary command execution. Fixed by using argument arrays and avoiding shell interpolation.
- **Runtime command injection** (#72): `std::system()` in Vulkan shader compilation allowed command injection. Replaced with `execvp`-based `runCommand`.
- **Module resolver path traversal** (#44): Import statements could traverse outside the project directory. Added path validation.

### Fixed - Compiler
- **MLIR generator**: Fixed 7 bugs including undefined `total_size` crash (#31), incorrect `memref.load` syntax (#32), string literal crash (#33), invalid module-scope constants (#35), missed returns in if-else (#36), undefined `%c0` in unary minus (#37), SSA names in dense attributes (#38, #39).
- **Module resolver**: Fixed circular import silent drops (#45), symbol collision drops (#46), missing import warnings (#47), stub `_resolve_symbols` (#48).
- **Monomorphize**: Fixed `VarDecl` losing `is_mutable` flag (#52), ambiguous name mangling (#51), deepcopy performance (#53).
- **Parser**: Fixed fragile return-value heuristic (#3), `EffectCall` modeling for dotted methods (#4).
- **C generator**: Fixed `remove_outer_parens` (#24), for-loop always using `<` (#25), dead code behind `if False` (#30), `bool` mapped to `int32_t` (#29).
- **Transpiler**: `--strict` flag no longer a no-op (#43).

### Fixed - Standard Library
- **macOS POSIX constants** (#65): `O_CREAT`, `O_TRUNC`, etc. corrected for macOS (differ from Linux).
- **AF_INET6** (#68): Corrected for macOS.
- **format_hex_ptr** (#67): No longer truncates 64-bit pointers.
- **memory_pool_create** (#66): Now checks `malloc` return value.
- **Collection constructors** (#63): No longer initialize data to null.
- **Alignment functions** (#71): Now validate power-of-two.
- **pthread externs** (#70): Corrected from `ptr<i8>` to proper mutex types.
- **Atomic operations** (#69): Expanded beyond i32-only.

### Fixed - CLI & Tooling
- **Predictable temp directories** (#84): Now uses secure random temp paths.
- **Missing `set -euo pipefail`** (#85): Added to shell scripts.
- **No `.flow` extension validation** (#86): CLI now validates file extensions.
- **Hardcoded LLVM path** (#87): Now respects environment configuration.

### Fixed - Testing
- **Temp file leaks** (#94): `delete=False` temp files now cleaned on failure.
- **Bare `except: pass`** (#97): Replaced with specific exception handling.
- **Unused hypothesis dependency** (#96): Removed.
- **Duplicate test files** (#98): Consolidated.
- **Partial ERROR_CASES/EDGE_CASES** (#95): Now fully exercised.

### Fixed - Runtime
- **debugCallback null dereference** (#80): Added null check.
- **Vulkan resource leak on init failure** (#79): Resources now freed on error paths.

### Known Open Issues

**All critical issues are closed** and tracked on GitHub for history.

See the [GitHub Issues](https://github.com/flooooooooooow/flow/issues) page for full details.

### Statistics
- **98 audit issues** filed across compiler, stdlib, runtime, CI, and testing
- **98 issues resolved** (100% closure rate)
- **0 issues open**
- **All testing issues resolved** (5/5)
- **All CLI issues resolved** (5/5)
- **All runtime issues resolved** (6/6)
- **All CI issues resolved** (6/6)

## [Unreleased]

### Planned
- Self-hosting Phases B-E (`flowc` default host)
- Package registry beyond git deps
- Custom domain for docs
