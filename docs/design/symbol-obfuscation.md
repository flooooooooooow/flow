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
| `--symbol-map FILE` | Where the name map goes. Default: beside the emitted C or MLIR, as `*.symbols.map`. |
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

## What keeps its name

`extern` declarations, `main`, `@flow_api` functions, names starting `flow_`
or `__`, C library names, generic functions, names given to `--keep-symbol`,
and any function whose spelling also names something else, such as a local or
a field. `flow_export_NAME` aliases keep their spelling. The map lists each
preserved function and why.

Keep a function that C code in a package, `dlsym` or a string lookup calls by
name.

## The map

The map and the unstripped executable are private build records. Do not ship
them. The map turns an emitted name in a crash report back into the Flow
name. Source lines need the debug information too: build with
`FLOW_CFLAGS=-g` and keep `NAME.unstripped`. Keep the key if a later build
must give the same names.

## Limits

- Only function names are renamed. Types, fields, globals, locals and string
  data keep their spelling, so emitted C or MLIR still shows them. Error and
  trace messages can name functions.
- Routes: C programs and CPU MLIR. Wasm, BPF, JavaScript, shader, Rust
  binding, C header and `--library` builds refuse the key. Kernel names in
  GPU source strings are unchanged.
- Each compile renames one whole program. Objects built separately with
  different settings are not checked against each other.
- `--strip` runs the platform `strip`. Check signing and packaging after it.
