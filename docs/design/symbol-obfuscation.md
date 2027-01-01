# Opaque symbol names and release stripping

Issue [#1980](https://github.com/flooooooooooow/flow/issues/1980).

This hides names. It does not stop reverse engineering. A person or a tool
with the binary can still decompile it, watch it run, patch it and copy what
it does. Never treat it as licence protection or as secrecy.

## Use

```bash
head -c 32 /dev/urandom > release.key      # keep it private
flow compile --symbol-key release.key --strip app.flow
```

| Flag | Meaning |
|---|---|
| `--symbol-key FILE` | Key of at least 32 bytes. Missing or short keys are errors. |
| `--symbol-map FILE` | Where the name map goes. Default: `build/NAME.symbols.map`. |
| `--keep-symbol NAME` | Keep this name. Repeatable. |
| `--strip` | Strip the executable. The unstripped copy stays as `NAME.unstripped`. |

The compiler reads `FLOWC_SYMBOL_KEY`, `FLOWC_SYMBOL_MAP` and
`FLOWC_SYMBOL_KEEP` when it is run directly. Without a key the output is
unchanged.

## Names

An emitted name is `fz_` and the first 128 bits of
HMAC-SHA-256(key, `flow-symbol-v1\nfn\nIDENTITY`). IDENTITY is the module
prefix the bundler adds, the function name and, for an overload, its
parameter types. The same sources and key give the same names on C and MLIR,
in any directory. Two declarations that would get one name stop the build.

The renaming is the last step of the compiler. It works from the
declarations in the parsed sources, and changes identifiers in C (not
strings, comments, `#include` lines or member names) and `@symbol`
references in MLIR.

Module statics and constants are renamed the same way, and lifted lambdas
too, though their names only ever carried a number.

## Build ids and crash reports

`flow compile --symbol-key` writes the map to `build/NAME.symbols.map` and
records the checksum of the executable in it, stripped and unstripped. With
`--strip` the build also writes `#line` directives and debug information, so
the unstripped copy knows the `.flow` lines and the shipped file does not.

```bash
./flow tool symbolicate build/app.symbols.map build/app crash.txt
```

For each `app(+0x...)` frame in the report, the form glibc's
`backtrace_symbols` prints, the tool adds the function and line from
`app.unstripped`, inlined callers included, and puts the Flow names back. It
uses `addr2line` on Linux and `atos` on macOS. A map or an unstripped file
from another build is refused. The build id is a checksum of the file, so
signing the executable afterwards changes it.

The MLIR backend writes no debug information. Its frames resolve to a
function name without a Flow line.

## Separate objects

Objects built with one key give one declaration one name. Two `--library`
units link next to each other when `--export` names their entry points. Two
units that define the same private function give it the same symbol, and the
link fails, as it does without a key.

## What keeps its name

`extern` declarations, `main`, `@flow_api` functions, names starting `flow_`
or `__`, C library names, names written in `@cEmbed` C, names given to
`--keep-symbol`, and any function whose spelling also names something else,
such as a local or a field. Each specialization of a generic function gets
its own opaque name. `flow_export_NAME` aliases keep their spelling. The map lists each
preserved function and why.

Keep a function that C code in a package, `dlsym` or a string lookup calls by
name.

## The map

The map and the unstripped executable are private build records. Do not ship
them. The map turns an emitted name in a crash report back into the Flow
name. Keep `NAME.unstripped` for source lines. Keep the key if a later build
must give the same names.

## Routes

| Route | With a key |
|---|---|
| C program, C `--library` unit | renamed |
| CPU MLIR | renamed |
| Wasm, `--mlir-gpu`, `@gpu` kernels, BPF, JavaScript, shader, Rust binding, C header | refused |
| `--tune` with `--symbol-key` | refused |

## Limits

- Types, fields and locals keep their spelling in emitted C or MLIR. Struct
  and field names exist in source-level forms and debug data. A stripped
  binary does not carry them unless the program stores them as strings, so
  they are not renamed. Error and trace messages can name functions.
- A function or static whose name is also a member name anywhere in the
  emitted C keeps it.
- Objects built with different keys are not checked against each other.
- `--strip` runs the platform `strip`. Check signing and packaging after it.
