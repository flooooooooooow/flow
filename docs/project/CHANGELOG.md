# Changelog

All notable changes to FLOW will be documented in this file.

## Unreleased

- Compiler: a named array put in a table as a row is converted to the number type and the length of the
  rows. The MLIR backend read past its end. Covered by `tests/lang/test_array_row_convert.flow`.
- Language: `Door_Shut`, the older spelling of `Door.Shut`, is still a `Door` where one is wanted. Covered
  by `tests/lang/test_enum_old_spelling.flow`.
- Language: a function `area` in `impl Rect { ... }` is the function `Rect_area`. It is called as `r.area()`,
  `Rect.area(r)` or `Rect_area(r)`, and another file can import it by that name. An `impl` of a name that is no
  struct or enum is an error, and so is a header of another shape. Covered by `tests/lang/test_impl_type.flow`
  and `test_impl_type_imported.flow`.
- MLIR backend: a C function that only an `@cImport` header declares has the result and parameter types C
  gives it. It was taken to return an `i32`, so `strchr` lost half its pointer and the program crashed.
  Covered by `compiler/fixtures/mlir/c_header_signature.flow`.
- Language: `Vec2.new(3, 4)` calls the function `Vec2_new`, for a struct or an enum `Vec2`. Covered by
  `tests/lang/test_type_fn_path.flow` and `test_type_fn_path_imported.flow`.
- Compiler: a program can give 16 MiB of C, up from 4 MiB, and a larger one is an error that says so.
- Language: `Kind.B`, of an enum whose variants carry nothing, is a value of type `Kind`, and the
  number of the variant where an integer goes. Covered by `tests/cgen/enum_as_number.flow`.
- Language: a `List`, or any type with `items()`, can be given to a parameter `&[T]`, and `s.len` is
  the length of a string. `(*xs)[i]` with `xs` a pointer to a list is an item of it. Covered by
  `tests/cgen/list_as_span.flow`.
- Compiler: `xs[a..b]` stops the program when it does not lie inside `xs`, as `xs[i]` does. Covered
  by `tests/cgen/slice_bounds.flow` and `slice_out_of_bounds.flow`.
- Compiler: a `List<&[T]>` works on both backends. Covered by `tests/cgen/list_of_spans.flow`.
- Compiler: `return s`, with `s` a struct that holds a span of a local array, is an error. So is a
  call of what a call gives when that is no function. `-x` of an `i8` or an `i16` has the type of `x`
  on the C backend too. Covered by `tests/cgen/span_struct_escape.flow`, `call_of_value.flow` and
  `narrow_negate.flow`.
- Compiler: an error about an unknown variable, function, method, field or type names the one that
  is a letter or two away. Covered by `tests/cgen/did_you_mean.flow`.
- Editor: `flow lsp` shows what the compiler finds, with the findings of `flow lint`, for the text as
  it stands in the editor. It ran an older checker that did not know enums, methods or the newer
  library, and marked correct code. `FLOWC_TEXT` names a file to read in place of `FLOWC_IN`.
- Tools: `flow gpu-report` runs kernels with `while`, `break` and `continue`.
- Tools: `flow lint` treats effects as a build does.
- Compiler: an error gives the column of the file as written. A loop over items, a match or a
  generic call earlier on the line moved it. Covered by `tests/cgen/error_columns.flow`.
- Compiler: a program may use the names that the compiler and the headers of C have taken: a function `sort`,
  `round` or `write`, a constant `stat`, a field or a local `EOF` or `DOMAIN`. The built-in ran instead, or the
  C compiler refused the program. A call that fits only the built-in still reaches it. The names are in
  `compiler/src/c_names.flow`. Covered by `tests/cgen/names_c_has.flow`, `tests/cgen/names_c_has_too.flow`,
  `tests/cgen/names_c_has_error.flow` and `tests/cgen/names_c_macros.flow`.
- C backend: arguments, the parts of a string join and the indexes of an assignment target run from left to
  right with GCC on x86 too, and an assignment works out its value first. `[[f(); 2]; 3]` builds with GCC.
  Covered by `tests/cgen/evaluation_order_more.flow`.
- Compiler: a program that stops on a fault keeps what it printed when its output goes to a file or a pipe.
- C backend: a struct may reach itself through a generic one, `struct Node { kids: Map<string, Node> }` or a
  `Json` enum with a `Map<string, Json>`. Covered by `tests/cgen/recursive_generic_structs.flow`.
- MLIR backend: a match arm `Kind_B` tests a variant of an enum from another module, as on the C backend.
  Covered by `tests/lang/test_enum_match_imported.flow`.
- Tools: `doc_links` skips fenced code, where brackets before parentheses are a call.
- Compiler: an import of a name that its module does not have suggests one that it has, and the uses of the
  name give no more errors. Covered by `tests/cgen/import_near_name.flow`.
- Compiler: an undefined name or type that the standard library has says which import to add, and an error is
  printed once. Covered by `tests/cgen/std_import_hint.flow`.
- C backend: `write` in an `extern` block has the types of `unistd.h`, so a C block may include that header.
- Compiler: a match whose patterns name an enum that is not imported says which import to add.
  Covered by `tests/cgen/enum_not_imported.flow`.
- Compiler: an import that no search path finds is reported with its line and column on both
  backends, and `import src.a` says to use the package name. `flow lint` shows it too.
- Tools: the cache of parsed files under `~/.cache/flow/ast` stays under 1 GB. It had no limit.
  Covered by `tests/scripts/cache_sweep.flow`.
- Tools: the compiler cache keeps the 16 newest builds and those of the last two hours. It kept one
  of 4 MB for every change to the compiler. `parity_mlir` removes its 0.9 GB of output when it passes.
- Compiler: `(self.on)(1)` calls the function that the field `on` holds, as `self.on(1)` does.
  Covered by `tests/cgen/stored_call_brackets.flow`.
- Compiler: a call of a method that does not exist names the type, `i32 has no method 'half'`.
  A field asked of an item of a pointer to a list, and an `impl Stack<T>` without `impl<T>`, say what
  to write. Covered by `tests/cgen/method_mistakes.flow`.
- Compiler: a function that gives a value and can end without a `return` is an error. The C backend
  warned and the MLIR backend said nothing. A struct with two fields of one name, an enum with two
  variants of one name and a struct that holds itself are errors too. `&T` as a parameter type was
  read as `T`, so what the function wrote was lost. It is an error that names `ptr<T>`. Covered by
  `tests/cgen/missing_return.flow`, `declaration_mistakes.flow` and `reference_type.flow`.
- Compiler: `let big: i64 = 3000000 * 3000000` is 9000000000000. It wrapped as an `i32` first, and a
  constant had a different value on each backend. Covered by `tests/cgen/wide_literals.flow`.
- Compiler: a `(` that starts a line starts a statement, so `(*p).x = 1` is no call of the line
  before it. Covered by `tests/cgen/line_opens_paren.flow`.
- Compiler: three reads outside the syntax tree are gone. One crashed on `let i = gpu_thread_id_x()`
  in an `@gpu` kernel, depending on where memory lay. The whole corpus now runs clean under
  AddressSanitizer on both backends.
- Command line: `flow program.flow` runs the program, and a command that does not exist is an error
  with exit code 2. It printed the help and exited with 0.
- Compiler: a comment may follow a match arm without braces. Covered by
  `tests/cgen/arm_comments.flow`.
- Compiler: a number, a bool, a string or a pointer declared without a value starts at zero. Covered
  by `tests/cgen/unset_locals.flow`.
- Compiler: a call in the target of `+=`, `-=`, `*=`, `/=` or `%=` runs once. `h[next()] += 1`
  called `next` twice, so it read one item and wrote another. Covered by
  `tests/cgen/compound_target_once.flow`.
- Compiler: `for p in [[0, 1], [1, 2]]` and an item of such a list are arrays without a written
  type. Covered by `tests/cgen/rows_untyped.flow`.
- Compiler: `v in xs` works over spans, slices, lists of strings and `List` on both backends, and
  `part in text` looks for the whole string. The C backend compared strings by address, looked for
  the first letter only, and called `v` again for each item. Anything else on the right is an error.
  Covered by `tests/cgen/in_items.flow`, `in_lists_strings.flow` and `in_rejects.flow`.
- Compiler: calls run once and in the order they are written. `xs[f()..g()]` called `f` twice on the
  C backend, `[f(); 3]` did not build there, and the fields of a struct literal ran in the order of
  the struct. Covered by `tests/cgen/calls_run_once.flow`, `evaluation_order.flow` and
  `fill_with_call.flow`.
- Compiler: a struct may be called `K`, `V` or `T` in a program that uses `Map` or `List`. Covered by
  `tests/cgen/struct_named_as_parameter.flow`.
- Language: `&=`, `|=`, `^=`, `<<=` and `>>=`. `%` works on reals on the C backend. Covered by
  `tests/cgen/bit_assignments.flow`.
- Compiler: a closure held by a `let` can go in a list or an `if` value. The C backend called a wrong
  address. Covered by `tests/cgen/closures_as_values.flow`.
- Compiler: a field a struct does not have, `break` outside a loop, a list with items of two types,
  and a loop over a number or an index into one are errors with a message. The first two stopped the
  build without one, and the others reached the C compiler. A call that does not match its function
  shows what the function takes. Covered by `tests/cgen/common_mistakes.flow`.
- Compiler: an array constant works in each place an array does, from its own module and from another
  one: as a span, sliced, in a field, copied by a `let`, and with `len`. Constant arrays of arrays
  build on both backends. Covered by `tests/cgen/shared_constants.flow` and `const_tables.flow`.
- Compiler: on the MLIR backend a table of strings or structs is one block. Its rows were stored
  elsewhere, so a span of it read other memory and a copy shared its rows. Covered by
  `tests/cgen/string_tables.flow`.
- Compiler: a list literal can fill a field that is a span. The C backend took its first two items for
  the address and the length. Returning such a span, or a struct that holds one, is an error. Covered
  by `tests/cgen/span_field_literal.flow`, `span_field_generic.flow` and `span_field_escape.flow`.
- Language: `xs[..b]` and `xs[..]`, and `xs[a..]` on the MLIR backend. Covered by
  `tests/cgen/slice_open_ends.flow`.
- Compiler: `const X = 5` says that a constant needs its type.
- Compiler: a constant as a type parameter, and a slice of a string, say what is wrong.
- `std.strings`: `to_int` and `to_float` read a number from text as an `Option`.
- Compiler: a name for an array, a span, a function type or a generic type is the type itself,
  `type Vec = array<f64, 3>`, in a field, a parameter and a type argument, and across modules.
  Covered by `tests/cgen/type_alias_parts.flow`.
- Compiler: an array can be a type argument: `List<array<f64, 3>>`, `Map<string, Vec>`,
  `Option<Vec>`. The C backend kept the address of the array, so a list of them could change or
  dangle. `&[array<f64, 3>]` and `ptr<array<f64, 3>>` step over whole arrays on both backends.
  Covered by `tests/cgen/array_type_args.flow`, `list_of_arrays.flow`, `span_of_arrays.flow` and
  `rows_as_spans.flow`.
- Compiler: an array can be given to a closure that takes a span. Covered by
  `tests/cgen/span_to_closure.flow`.
- Compiler: `let mut j = i` with `i` a loop variable builds on the MLIR backend. Covered by
  `tests/cgen/sort_in_place.flow`.
- `std.list`: `items_mut()` gives the items as a span that can be changed.
- Compiler: a match can be part of a larger expression, `println("got", match e { ... })`. It runs
  before the rest of its statement, so it cannot follow a call, a `?`, an `and` or an `or` there.
  Covered by `tests/cgen/match_inside.flow`.
- Compiler: `|| -> void { ... }` is a closure without parameters. It needed a space, `| |`. Covered
  by `tests/cgen/closure_no_params.flow`.
- Compiler: a trait method can be called on the item of a loop, `for x in xs { x.area() }`, and a
  trait can be implemented for `List<T>` and `Option<T>` at once. Covered by
  `tests/cgen/trait_on_items.flow` and `tests/cgen/trait_on_generic.flow`.
- Compiler: a function type can be a type argument: `List<(i32) -> i32>`, `Map<string, () -> void>`,
  a field of type `T`. A closure can return a closure. Covered by
  `tests/cgen/function_type_args.flow`.
- Compiler: a pointer becomes a `dyn Trait` where one is wanted, `show([&a, &b])`, with no cast.
  Covered by `tests/cgen/dyn_given.flow`.
- Compiler: a number may end a statement when the next one on the line starts with a capital
  letter, `n += 1 Point { x: n }`. It was read as a number with a unit. Covered by
  `tests/cgen/number_then_name.flow`.
- Compiler: `[1.5, -9.25]` can go where a span of `f64` is wanted. A negative number made it `f32`.
- Compiler: a program gives the same MLIR and C names wherever its folder is. They used to be made
  from the full path of each module. `parity_mlir` compares a program with a copy in another folder.
- `flow test --timeout` limits the test. Compiling a case has its own limit of at least 60 seconds,
  so a busy machine no longer fails a test with a short timeout.
- Compiler: a function kept in a field, a list or an array can be called where it is, `x.run(1)` and
  `ops[0](1, 2)`. Covered by `tests/cgen/stored_functions.flow`.
- Compiler: `for x in xs`, `len(xs)` and `xs[i]` work on a `List`, and `xs[i]` can be written to.
  `for` works on every type with a method `items()` that gives a span. Covered by
  `tests/cgen/list_walk.flow` and `tests/cgen/list_index_place.flow`.
- Compiler: numbers can be written `1_000_000` and `0b1010`, and characters `'a'` and `'\n'`. A
  number that starts with a zero is decimal on both backends: the C backend read `010` as 8.
  Covered by `tests/cgen/char_literals.flow` and `tests/cgen/leading_zeros.flow`.
- Compiler: an array has `.len`. An array that is a field, a row or a result can go where a span is
  wanted. Covered by `tests/cgen/array_places.flow` and `tests/cgen/array_span_args.flow`.
- Compiler: `let q = &b` and `let q = if a { b } else { c }` get the type of the value. Covered by
  `tests/cgen/let_pointer.flow`.
- Compiler: private functions of one name in two modules may return different types. Covered by
  `tests/cgen/private_results.flow`.
- Compiler: a trait or an `impl` may have several methods on one line. Covered by
  `tests/cgen/bound_on_result.flow`.
- Compiler: an unknown type is an error in a parameter, a field and inside `ptr<T>` or `array<T, N>`,
  at its own line. So are a number that its type cannot hold, `null` for a type that is no pointer,
  `==` between two structs, and a variant that an enum does not have. They used to reach the C
  compiler or wrap. Covered by `tests/cgen/unknown_types.flow`, `tests/cgen/literal_range.flow`,
  `tests/cgen/struct_equality.flow` and `tests/cgen/enum_no_variant.flow`.
- Compiler: messages name a method as `List.push` and a trait value as `dyn Shape`.
- Compiler (C backend): a field read through the pointer that a generic call returns,
  `xs.ref(0)[0].name`, and a trait method on such a result. Covered by
  `tests/cgen/generic_result_type.flow` and `tests/cgen/generic_pointer_step.flow`.
- Compiler (MLIR backend): writing to a field of a span item, a method that changes a struct behind
  a pointer in a list (it changed a copy), and `\u` and `\U` in strings. Covered by
  `tests/cgen/list_walk.flow`, `tests/cgen/generic_result_type.flow` and
  `tests/cgen/mixed_statics.flow`.
- Compiler: `match` works as a value in `let x = match e { ... }`, `x = match e { ... }` and
  `return match e { ... }`. See `docs/language/enums.md`. Covered by `tests/cgen/match_value.flow` and
  `tests/cgen/match_value_types.flow`.
- Compiler (C backend): `let x = x + 1` in an inner block reads the outer `x`. It used to read the
  new one, which had no value yet, and the program ran with a wrong number. A local may have the
  name of a parameter. Covered by `tests/cgen/shadowed_names.flow`.
- Compiler: a name declared in an `if` block ends with it. An outer name of another type used to
  keep the inner type after the block. Covered by `tests/cgen/shadowed_types.flow` and
  `tests/cgen/block_scope_ends.flow`.
- Compiler: a name used as a statement has to exist. Covered by `tests/cgen/bare_name.flow`.
- Compiler: a function can be assigned to a variable or a field of a function type, and an array to
  a `let` of span type. Covered by `tests/cgen/shadowed_names.flow` and
  `tests/cgen/shadowed_arrays.flow`.
- Compiler (MLIR backend): assigning an array copies it, also in a branch. Covered by
  `tests/cgen/shadowed_names.flow`.
- Compiler: `?` works in a function that returns a result with another value type, as long as the
  error type is the same, and `f()?.field` reads a field of the value. A different error type is an
  error at the `?`. Covered by `tests/cgen/try_types.flow` and `tests/cgen/try_other_error.flow`.
- Compiler: `List.new()` and `Option.None` take their type arguments from a struct field, an
  argument, an assignment, a `return` or an `if` value. When
  nothing says, the error asks for them. Covered by `tests/cgen/infer_wanted.flow` and
  `tests/cgen/infer_open.flow`.
- Compiler: pointers are type arguments, `List<ptr<Node>>` and `Map<string, ptr<Node>>`.
- Compiler: a file of a package may import a sibling by the package's own name, `import app.lexer`.
- Compiler: `<`, `<=`, `>` and `>=` order strings by their bytes, as `sort` does. They used to
  compare addresses. The C backend also compared addresses with `==` when a string came out of a
  generic call, as in `xs.at(0).name == "a"`. Covered by `tests/cgen/open_compare.flow`.
- Compiler: a module static can have any integer type. It was limited to `i32`, `i64`, `u8` and
  `u32`. Covered by `tests/cgen/static_widths.flow`.
- Compiler: a struct named like a type parameter, `struct T` in a `List<T>`, no longer crashes the
  C backend.
- Compiler: the cache of parsed files belongs to one build of the compiler. A new build used to read
  the trees of an old one.
- Compiler: `using xs = List.new()` declares a local that is freed when its block ends. Returning a
  local that `using` or `defer` frees is an error. See `docs/library/memory.md`. Covered by
  `tests/cgen/using_value.flow` and `tests/cgen/using_returned.flow`.
- CLI: `flow lint` type-checks files and reports values that are never freed, unused locals, imports
  and functions, `let mut` on a local that never changes, and statements that are never reached.
  `# lint: allow` on a line accepts it. Covered by `tests/cgen/lint_findings.flow`.
- CLI: `./flow` shows the compiler's messages when the command itself does not build.
- Compiler: arrays of arrays with named sizes work as struct fields.
- Library: `std.strings` has slices, searches, `split`, `join`, `trim` and `Text`, a string builder.
  See `docs/library/collections.md`. Covered by `tests/cgen/std_strings.flow`.
- Compiler: modules can declare the same name. Two files may each have a `const LIMIT`, a
  `struct Node` or an `enum Kind`, exported or private. A name means the module's own declaration,
  then the one an import lists in braces, then the nearest along the imports. A name that two imports
  list is an error. Covered by `tests/cgen/shared_names.flow`.
- Compiler: the first value of a module static may name constants, `let mut left: i32 = WIDTH - 1`.
  Covered by `tests/cgen/static_consts.flow`.
- Compiler: an untyped `let` takes the type of a list of values: `let names = ["a", "b"]`, and so
  `for x in [2, 3, 5]`. The C backend did not compile these, and the MLIR backend printed the strings
  as numbers. An untyped `let` of an array is a copy, as a typed one is. Covered by
  `tests/cgen/array_infer.flow` and `tests/cgen/array_copy.flow`.
- Compiler: `{ ... }` is a statement. Its names, `using` and `defer` end with it. Covered by
  `tests/cgen/array_infer.flow`.
- Compiler: words with a meaning in one place, such as `test`, `type`, `default` and `to`, are names
  everywhere else, and any keyword is a field name after a dot. C keywords are names too. Covered by
  `tests/cgen/keyword_names.flow`.
- Compiler: `&x as dyn Trait` works in a generic function whose type parameter has the trait. Covered
  by `tests/cgen/dyn_generic.flow`.
- Compiler: a comment that ends in a dot no longer breaks a method call on the next line. Covered by
  `tests/cgen/comment_before_call.flow`.
- Compiler: large programs compile faster. The compiler's own 143,000 lines take 11 s in place of
  31 s to turn into C.
- Debugger: a breakpoint works in modules that import each other and in generic functions of an
  imported module. Their lines used to name another file. `flow debug --break lexer.flow:42` breaks
  in an imported file. Covered by `tests/cgen/debug_info_modules.flow`.
- Packages: a dependency with a `path` or `git` address, or one the registry has, is installed from
  there also when the standard library has a module of that name.
- CLI: `--backend mlir` finds the standard library from any directory.
- CLI: warnings of the C compiler about generated code are not shown.
- Examples: `examples/database` is an SQL database of 6,600 lines. Its tests compare it with
  `sqlite3`, and kill it in the middle of transactions.
- Compiler: `if a { x } elif b { y } else { z }` works as a value. Covered by
  `tests/cgen/if_value_elif.flow`.
- Compiler: a program may have 256 modules, from 128, and paths of 1023 bytes, from 255.
- Compiler (C backend): a field of an untyped local joined to a string is converted by its type. A
  number used to be read as a string pointer. Covered by `tests/cgen/concat_untyped.flow`.
- Compiler (MLIR backend): a `bool` constant is valid MLIR.
- CLI: inside a project, `flow run`, `flow compile`, `flow debug`, `flow gfx` and `flow window` take
  the program from `flow.toml` when none is named. Build files go to the project's own `build/`, and
  `flow build` takes the options of `flow compile`, such as `--backend mlir` and `--sanitize`, and
  `--release`. It names the program after the package and shows the compiler's messages when it fails.
  `flow init name` makes the directory `name` and adds a first test.
- CLI: `flow run` and `flow compile` take `-O0` to `-O3`, `--lenient` and `--strict`.
- CLI: the generated C is compiled once per build. Before, a program that needs the GPU, OpenSSL or
  Python libraries was compiled a second time for its second link. The object is kept and used again
  while the C, the flags and the headers are the same. A build of the 16,000 line `flow` command that
  took 4.1 s takes 1.2 s when nothing changed. `FLOW_NO_OBJECT_CACHE=1` turns this off.
- Compiler (C backend): modules can import each other, as on the MLIR backend. Covered by
  `tests/cgen/import_cycle.flow`.
- Compiler: an array size may be a constant, `array<u8, WIDTH * 2>` and `[0; WIDTH * 2]`, also one
  from an imported module. The C backend used to declare a pointer for it. Covered by
  `tests/cgen/array_size_names.flow`.
- Compiler: a loop over `span.len` could send the compiler into endless recursion. Covered by
  `tests/lang/test_vs_bool_source.flow`.
- Standard library: `List<T>` in `std.list`, `Map<K, V>` and `Set<K>` in `std.map`, `Option<T>` in
  `std.option` and `Result<T, E>` in `std.result`. The functions for single types, as `some_i32`,
  work on the generic types. See `docs/library/collections.md`. Covered by
  `tests/cgen/std_list.flow`, `tests/cgen/std_map.flow` and `tests/cgen/std_list_range.flow`.
- Compiler: `for x in xs` and `for i, x in xs` go over the items of an array or a span. Covered by
  `tests/cgen/for_each.flow`.
- Compiler: an untyped `let` takes the type of a span, a pointer or a struct, also one that comes out
  of a generic function. Covered by `tests/cgen/generic_span_items.flow`.
- Compiler (C backend): the last generic function of an imported module was left out of the program.
  An integer literal above the largest `i64` is written as unsigned.
- Compiler (MLIR backend): programs with imports go through the same type checker as on the C
  backend. A store through a pointer that a generic function returns works, and so do generic
  functions with several type parameters that call each other. Covered by
  `tests/cgen/store_through_call.flow` and `tests/cgen/std_map.flow`.
- CLI: a type error stops the build. `flow run`, `flow build`, `flow compile` and `flow test` used to
  print it as a warning and hand the program to clang. `--lenient` or `FLOWC_LENIENT=1` brings the
  warnings back, for a program that is being ported. An effect that no caller handles is a warning,
  and an error with `--strict`. Covered by `tests/cgen/strict_default.flow`.
- Compiler: `import m { name }` is an error at that name when `m` does not have it. Covered by
  `tests/cgen/import_missing_name.flow`.
- Type checker: accepts nested generic types, methods of a `T: Trait` parameter, `-z` on a complex
  number, the f32 forms of the math functions, casts to a type from a C header, and macros with
  arguments from one. It reports a method that the bound's trait does not have. Covered by
  `tests/cgen/bound_missing_method.flow`.
- `flow` blocks: states of a unit type get values of that unit, so the generated code type checks.
- Compiler: a match on an integer can name an enum's variants by number, as `Shape_Line`. Covered by
  `tests/cgen/enum_number_match.flow`.
- Compiler (C and MLIR backends): `impl Type` gives a type methods, `impl<T> Type<T>` and
  `impl<T> Trait for Type<T>` do so for a generic one, and `&self` takes the receiver by pointer.
  A method without `self` is called as `Type.new()`. A method call works on any expression, and on a
  type that only an import of an import declares. See `docs/language/traits.md`. Covered by
  `tests/cgen/methods.flow`, `tests/cgen/methods_modules.flow` and `tests/cgen/methods_far.flow`.
- Compiler (C and MLIR backends): `dyn Trait` holds a value of any type with the trait, and
  `export trait` gives it to other modules. Covered by `tests/cgen/dyn_trait.flow`,
  `tests/cgen/dyn_missing_impl.flow` and `tests/cgen/dyn_needs_self.flow`.
- Compiler: a method call on a `T: Trait` parameter calls the method of each instance's type. The C
  backend left the bare name, and the MLIR backend gave every instance the first one's method.
  Covered by `tests/cgen/trait_bounds.flow`.
- Compiler (C backend): structs are defined in the order their fields need, so a struct can hold a
  generic one by value and the other way round. Covered by `tests/cgen/struct_order.flow` and
  `tests/cgen/fn_field_order.flow`.
- Compiler (C and MLIR backends): enums that carry values have constructors and patterns.
  `Load.Bad("boom")` builds one, `Load.Bad(s) => ...` names its value, and a match that leaves out a
  variant is an error. Enums can have type parameters, and `?` works on one with an `Ok` or `Some`
  variant. See `docs/language/enums.md`. Covered by `tests/cgen/enum_values.flow`.
- Compiler: a match arm can be one statement without braces. Covered by
  `tests/cgen/match_arm_statement.flow`.
- Compiler (MLIR backend): `match` works on a `for` variable. Covered by
  `tests/cgen/match_loop_variable.flow`.
- Compiler (C backend): an untyped `let` of a generic struct's field has the type of the field. It was
  always an `i32`, so a string printed as a number. Covered by `tests/cgen/let_generic_field.flow`.
- Compiler (C backend): indexing a string gives a `u8`, as the type checker and the MLIR backend have
  it. The C read a plain `char`, so on most targets a byte above 127 came out negative.
- C backend: signed integers wrap on overflow, as they do on the MLIR backend. C leaves signed
  overflow undefined, so at `-O2` clang could decide that `x + 1 > x` always holds. The `flow`
  commands now pass `-fwrapv`. `FLOW_SANITIZE=ub` leaves the flag out and still reports overflow.
  Pass `-fwrapv` when you compile emitted C yourself.
- Compiler: a generic call can leave out its type arguments. `wrap(7)` means `wrap<i32>(7)`, for a
  function of the module or an imported one. When the arguments do not give a type parameter, the
  checker says which one and how to write the call. Covered by
  `tests/cgen/generic_inferred_calls.flow`.
- Compiler (C and MLIR backends): function types and spans that name a type parameter work as
  parameters, fields and arguments, and a lambda inside a generic function is emitted once per
  instantiation. Covered by `tests/cgen/generic_function_types.flow` and
  `tests/cgen/generic_lambda.flow`.
- Compiler (C and MLIR backends): `?` works in any if expression with an else and in a match guard. In
  a defer it is refused with a message. Covered by `tests/cgen/try_branches.flow` and
  `tests/cgen/try_in_defer.flow`.
- Compiler (C and MLIR backends): a negative index into a span or a sized array stops the program,
  like one past the end. An `i64` index is checked in full. Covered by
  `tests/cgen/negative_index_span.flow` and `tests/cgen/negative_index_array.flow`.
- Compiler (C and MLIR backends): a math function called with `f32` arguments uses the float function,
  and `f64` arguments keep their precision when `std.math` is imported. Covered by
  `tests/cgen/math_f32_precision.flow` and `tests/cgen/math_f64_precision.flow`.
- Compiler (C backend): the ends of a `for` range are read once, before the loop, as on the MLIR
  backend. Covered by `tests/cgen/loop_bounds_once.flow`.
- Compiler (C backend): an untyped `let` of `e?` or of an if expression has the type of its value. It
  was always an `i32`. Covered by `tests/cgen/untyped_try.flow` and
  `tests/cgen/untyped_branches.flow`.
- Compiler (C backend): a sort after `sort unique` runs. It was skipped, which left `1 2 3 2 3`.
  Covered by `tests/cgen/sort_after_unique.flow`.
- Compiler (C backend): a program that names `tensor_f32` is refused with a message that points to the
  MLIR backend. It used to reach the C compiler.
- Compiler (MLIR backend): a returned array of structs keeps every byte, pointers step by the type they
  are declared with, and a `tensor_matmul` result keeps all four dimensions. Covered by
  `tests/cgen/struct_array_storage.flow`, `tests/cgen/pointer_views.flow` and
  `tests/cgen/tensor_result_shape.flow`.
- Compiler (MLIR backend): functions a C header defines `static inline` link, an index into an array
  literal has the type of its row, and an `@gpu` function called only from another kept `@gpu`
  function stays in the CPU build. Covered by `tests/cgen/gpu_helper_on_cpu.flow`.
- Compiler (MLIR backend): an array given to a span field of a struct literal or a record update is
  borrowed, as on C. Covered by `tests/lang/test_span_struct_array_init.flow`.
- Compiler (MLIR backend): emission no longer slows down with the square of the program size. The
  compiler emits its own MLIR in 13 s. It took more than 280 s.
- Compiler (C backend): a `for` loop whose step is a variable compiles. It carried an OpenMP hint that
  clang rejects.
- CLI: `flow run --backend=mlir` links the cached runtime archive in place of compiling the runtime on
  each run. The OpenSSL and OpenMP checks are cached too (`FLOW_PROBE_CACHE=0` checks afresh). Links
  no longer warn about a duplicate `-lomp`.
- CLI: a plain `flow run` or `flow compile` links programs that use windows, SDL2, GPU audio or BLAS, on
  both backends.
- Packages: `flow add`, `install`, `info` and the project commands exit 1 when they report an error.
- Dynamics: `spectral` and `stable` work for a system of any size. Covered by
  `tests/stdlib/test_spectral_radius.flow`.
- Examples: the packages under `examples/demos` find their native sources, and
  `scripts/check_native_sources.flow` checks that they do. `vulkan_layout_flow` wrote past its
  instance array and crashed.
- Compiler (C backend): a local or parameter that holds a function wins over a builtin of the same
  name. With `let print: (i32) -> i32 = f`, the call `print(1)` printed 1 and returned printf's
  count. `find`, `sort` and `len` gave C that did not compile.
- Compiler (C backend): `ptr<cfn(A) -> B>` gives valid C.
- Compiler: `make()(5)` calls the function that `make()` gives. It used to compile as `make(5)`. When
  the result is no function it is an error. Covered by `tests/scripts/call_of_a_result.flow`.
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
- Compiler (C and MLIR backends): a generic struct can be the type argument of another, as in
  `Box<Box<f64>>`, in a declaration, a field, a literal, a call or the body of a generic function.
  Neither backend compiled it. On C, two such types that differ only in the inner argument shared one
  name.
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
