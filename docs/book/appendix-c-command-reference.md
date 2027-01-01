# Appendix C. Command reference

Commands are shown from the repository root, with `flow` on your PATH. See
[Install and run Flow](../getting-started.md#put-flow-on-your-path).

## Compile and run

| Command | Purpose |
|---|---|
| `flow run FILE` | compile and run through C by default |
| `flow run FILE --backend=mlir` | compile and run through MLIR |
| `flow compile FILE` | build an executable without running it |
| `flow build [--release]` | build the project here to `build/<name>` |
| `flow transpile FILE ARGS...` | invoke advanced transpiler options |
| `flow mlir FILE` | emit MLIR; accepts `--affine`, `--tile-size N`, `--tile-l2-size N`, and optimisation flags |
| `flow mlir-run FILE` | compile and run through MLIR |
| `flow jit FILE` | JIT through MLIR/LLVM |
| `flow python FILE` | generate a CPython wheel |
| `flow wasm FILE` | generate a runnable WebAssembly page/module |

Common run/compile options include `--backend=c|mlir`,
`--sanitize=ub,asan,tsan`, `--profile=safety`, and `--show-flags` where
applicable.

## Tuned builds

```bash
flow compile --tune program.flow -- input.txt
```

This builds the program up to six ways, runs each with the arguments after
`--`, and remembers the fastest. The candidates are `-O2` (the default), `-O3`,
`-O3` for the native processor, a `-O2` build guided by a profile of one run,
and the MLIR backend without and with loop tiling (`mlir`, `mlir-tile`, tile
size 32). The profile-guided build needs clang and `llvm-profdata`, and the
MLIR builds need the MLIR tools. A candidate that does not build is skipped.
`--tune` starts from the C backend.

A candidate whose stdout or exit status differs from the default build's is
refused. The candidates run in turn over five rounds. The default stays unless
another is at least 3% faster by median and faster in four rounds, by at least
3 ms or a million cycles. Cycles are counted with `/usr/bin/time -l` on macOS
and `perf stat` on Linux; a host with neither is timed in milliseconds.
The program runs many times, so it must be safe to run again.

The choice is written to `build/tune`, keyed by the generated C and by the
machine and C compiler. A later `flow compile` of the same sources on the same
machine follows it and says so. A record is ignored when the C flags or the
`[native]` objects have changed, or when the record or its profile is damaged.
`FLOW_TUNE=0` ignores every record, and so does setting `FLOW_OPT_LEVEL`.
Without a record the build is the same as it was before. `flow run` does not
read records.

## Domain runners

| Command | Purpose |
|---|---|
| `flow audio FILE [--mlir]` | compile and run with audio runtime |
| `flow compile-audio FILE [--mlir]` | compile an audio program |
| `flow window FILE` | run with SDL2 window backend |
| `flow gfx FILE` | run with native Flow graphics backend |
| `flow record FILE OPTIONS` | headless frames or GIF |
| `flow shader FILE` | compile and run a fill shader |
| `flow gpu FILE` | generate Metal sources from `@gpu` functions |
| `flow gpu test --suite vgpu` | vgpu exact-pixel / numerical conformance (`--backend`, `--all-backends`) |
| <code>flow ml run&#124;jit&#124;bench&#124;test [FILE]</code> | MLIR-first ML operations |

Recording options include `--frames`, `--skip`, `--out`, `--gif`, `--keys`,
`--fps`, `--stride`, and `--width`.

## Demonstrations

```bash
flow demo vulkan basic
flow demo vulkan advanced
flow demo vulkan-flow basic
flow demo vulkan-flow advanced
flow demo vulkan-flow 2048
flow demo vulkan-flow tetris
flow demo vulkan-flow snake
flow demo vulkan-flow pong
flow demo vulkan-flow breakout
flow demo vulkan-flow layout
flow demo vulkan-flow layout-dsl
flow demo ui-layout
flow demo ui-layout-window
```

Historical Vulkan and UI command aliases remain accepted.

## Inspection and debugging

| Command | Purpose |
|---|---|
| `flow fmt FILES...` | format source |
| `flow lint [FILE or DIR]` | type-check and report dead code |
| `flow repl` | interactive core-language session |
| `flow lsp` | language server on stdio, for editors |
| `flow debug FILE` | debug build and LLDB/GDB launch |
| `flow dap FILE` | Debug Adapter Protocol server |
| `flow explain FILE` | unavailable: flowc has no plan selector yet |
| `flow fir-g FILE` | dump FIR-G and analyses |
| `flow show-flags` | print C flags for profile/sanitizer settings |
| `flow analyze FILE.c` | scan C for MISRA or CERT patterns |
| `flow examples` | list example programs |
| `flow playground` | start the local compile API and open the playground |
| `flow version` | print compiler version |
| `flow help` | print command help |

`debug` accepts `--break N`, `--break main`, and `--no-launch`.
`analyze` accepts `--standard=misra-c-2024|cert-c` and
`--fail-on-violation`. `fir-g` accepts calibration and optimisation options.

## Tests

For normal Flow projects, `flow test` discovers and executes named tests under
`tests/` (or `[test].paths` in `flow.toml`):

```flow
test "answer" {
    expect 6 * 7 == 42
}
```

| Command | Purpose |
|---|---|
| `flow test` | discover, compile and run the current project's tests |
| `flow test PATHS...` | test selected files/directories |
| `flow test --list` | list discovered tests and their kinds without compiling |
| `flow test --filter TEXT` | run matching file/test names |
| `flow test --kind example\|some\|every\|reach` | run the test blocks of one kind |
| `flow test --backend=c` | qualify the portable C backend |
| `flow test --backend=mlir` | qualify MLIR/LLVM |
| `flow test --backend=all` | run every case through C and MLIR |
| `flow test --sanitize=ub,asan` | compile tests with sanitizers |
| `flow test --profile=safety` | compile tests with the safety profile |
| `flow test --compiler` | Flow-repository compiler tier sweep |
| `flow test --project ...` | force project semantics from the Flow repo root |
| `flow test-runtime` | legacy compiler-repository runtime corpus |
| `flow test-lang` | legacy strict language regression programs |
| `flow test-mlir` | compiler-repository MLIR verification |
| `flow test-scripts` | shell tests that drive `flow` and the repository scripts |
| `flow test-interop` | compiler interoperation runtime tests |
| `flow test-gpu` | compiler GPU feature/code-generation tests |
| `flow test-matmul` | matrix optimisation and assembly demonstration |
| `flow test-all` | compiler Flow and Python suites |

Project testing also supports `--jobs`, `--shard`, `--skipped`, `--timeout`,
`--fail-fast`, `--host`, `--keep` and `-v/--verbose`. Existing standalone test programs whose `main()` returns
zero remain valid. Exact output/expected-failure tests can use sibling
`.expected`, `.expected-stderr`, and `.exitcode` files.

A test block has one of four kinds: an example `test "name" { ... }`,
`(some x: T)`, `(every x: T)` or `(reach s: State from INIT, by a: Action ->
EXPR)`. A block that takes a tape, `(random: ptr<Tape>)`, is of kind `some`.
It is a property. `flow test` runs it on 1,000 random tapes and shrinks a failing
one. `--seed` and `--cases` set the seed and the count, as do
`FLOW_TEST_SEED` and `FLOW_TEST_CASES`.

See [`../language/testing.md`](../language/testing.md) for the complete project
testing contract.

## Repository tools

| Command | Purpose |
|---|---|
| `flow tool NAME [args...]` | build and run `scripts/tools/NAME/main.flow` or `tools/NAME/main.flow` |
| `flow tool PATH.flow [args...]` | build and run any Flow program in the repository |
| `flow tool --path NAME` | build only and print the cached binary's path |

The program is compiled with the Stage-A flowc built from the checked-in
bootstrap C, cached in `build/flow-tools`, and run in the current directory
with `FLOW_REPO_ROOT` set to the repository root. The repository's checks,
gates and generators are Flow programs run this way; for example
`flow tool shell_ratchet` and `flow tool python_ratchet`.

## MLIR toolchain steps

`flow mlir`, `mlir-run`, `jit` and `--backend=mlir` are built from these
steps. Each one is also a command, for CI, benchmarks and scripts that need
a single step.

| Command | Purpose |
|---|---|
| `flow flow-to-mlir [--gpu] [--wasm32 [--simd128]] [--affine] [--tile-size N] [--tile-l2-size N] [--jit] [--lenient] IN.flow OUT.mlir` | emit MLIR with flowc (`FLOWC_EMIT=mlir`); @cEmbed C goes to `OUT.mlir.c` |
| `flow flow-to-llvm [--wasm32 [--simd128]] [--optimize OLEVEL] IN.flow OUT.ll` | `flow-to-mlir`, then `mlir-lower` |
| `flow mlir-lower IN.mlir OUT.ll` | lower to LLVM IR with mlir-opt and mlir-translate; `--tools` prints their paths |
| `flow mlir-optimize [FLAGS] [--opt-report] IN.mlir OUT.mlir` | run the `--optimize` pass pipeline; `--print-pass-pipeline` prints it |
| `flow mlir-spirv spirv\|msl\|metallib\|mlir-msl\|mlir-metallib IN OUT` | lower a GPU module to SPIR-V, Metal Shading Language or a .metallib |
| `flow gpu-lower PROGRAM.flow --target spirv\|msl\|metal\|mlx\|ptx\|cubin\|hsaco\|all [-o OUT] [--run]` | lower `@gpu` kernels through the gpu dialect to each GPU target; `--run` compares the GPU results with the CPU build ([GPU lowering pipeline](../gpu/lowering-pipeline.md)) |
| `flow gpu-report PROGRAM.flow [--chip NAME \| --chip-file F] [--sample N] [--measure] [-o DIR]` | soft-run the `@gpu` dispatches warp by warp, model their time on a chip, and with `--measure` time them through Metal; writes JSON, a Chrome trace and an HTML report ([GPU report](../gpu/gpu-report.md)) |
| `flow gpu-tune SPEC [--chip NAME] [--measure] [--top K] [--fresh] [-o DIR]` | try every combination of a `.flow.in` template's parameters, keep the variants whose soft run matches their CPU build, and rank them by the model or, with `--measure`, by Metal time ([GPU tuner](../gpu/gpu-tune.md)) |

The tools are found through `MLIR_OPT`, `MLIR_TRANSLATE`, `SPIRV_CROSS` and
`XCRUN`, then `LLVM_PATH`, `PATH` and Homebrew. `FLOWC_BIN` picks the flowc.

## Projects and packages

| Command | Purpose |
|---|---|
| `flow init [NAME]` | create a project and manifest |
| `flow add SPEC` | add registry, Git, or path dependency |
| `flow pkg install` | install dependencies into `flow_packages` |
| `flow search [QUERY]` | search package index |
| `flow info PACKAGE` | show versions and source |
| `flow publish` | update selected package index |
| `flow build` | build manifest entry |
| `flow build-native` | build with manifest native sources |
| `flow run-native` | build and execute with native sources |
| `flow clean` | remove project build artifacts |
| `flow install` | install project deps, or tools outside a project |
| `flow install --path` | link `flow` and `flow-lsp` into `~/.local/bin` or `$FLOW_INSTALL_BIN` |
| `flow setup` | install LLVM/compiler tooling |

## WebAssembly options

```bash
flow wasm FILE \
  --backend=c|mlir \
  --preload LOCAL@/MOUNT \
  --link PATH \
  --threads \
  --fs memfs|idbfs \
  --out DIRECTORY
```

## Environment variables

| Variable | Meaning |
|---|---|
| `FLOW_HOST=flowc` | the only compiler host; `python` is retired and stops with an error, `auto` means flowc |
| `FLOWC_BIN=PATH` | use this flowc binary |
| <code>FLOW_CPU_BACKEND=c&#124;mlir</code> | choose CPU backend |
| `FLOWC_PERMISSIVE_EFFECTS=1` | compile with legacy zero defaults |
| `FLOW_PERMISSIVE_EFFECTS=1` | run with legacy zero/no-op defaults |
| `FLOW_PROFILE=safety` | select safety C flags |
| `FLOW_SANITIZE=ub,asan,tsan` | combined sanitizer selection |
| `FLOW_UBSAN=1` | undefined-behaviour sanitizer |
| `FLOW_ASAN=1` | address sanitizer |
| `FLOW_TSAN=1` | thread sanitizer |
| `FLOW_MAXPROCS=N` | fiber scheduler worker count |
| `FLOW_REGISTRY_PATH=FILE` | local registry index override |
| `FLOW_REGISTRY_URL=URL` | remote JSON registry override |
| `FLOW_HOME=DIR` | Flow package/cache home override |
| `FLOW_SPLIT_BUILD=1` | development builds: compile the generated C in cached groups, and keep an executable whose inputs did not change; needs `clang`, `llvm-split` and `opt`; the link uses ThinLTO to inline across groups, on macOS with the LLVM tree's `libLTO` and on Linux with its `ld.lld`, and without either the program can run slower |
| `FLOW_SPLIT_LTO=0` | split build: link plain objects, which links sooner and runs slower |
| `FLOW_SPLIT_GROUPS=N` | groups of a split build, 32 by default |
| `FLOW_SPLIT_JOBS=N` | groups compiled at a time, 8 by default, never more than the cores or one per 256 MB free |
| `FLOW_RUNTIME_JOBS=N` | jobs that build the runtime archive, 4 by default, at most 32, with the same core and memory limit |
| `FLOWC_EMIT_JOBS=N` | modules whose C is written at a time, up to 8 by default, never more than the cores or one per 256 MB free; 1 turns it off (Linux and macOS) |
| `FLOWC_EMIT_REUSE=0` | write the C of every module again; `verify` compares the stored C with fresh C |
| `FLOWC_CHECK_REUSE=0` | check every function again; `verify` runs both |
