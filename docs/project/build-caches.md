# Build caches

Every cache that `flow` and flowc keep between builds (#2593). `build/` is the
checkout's `build` folder. A read-only install uses
`$XDG_CACHE_HOME/flow` instead, else `~/.cache/flow`.

| Cache | Where | Key | Hit | Miss | Seen with | Bound |
|---|---|---|---|---|---|---|
| `flow` command | `build/cli/flow` | times of `tools/flow_cli`, the sources it imports and the bootstrap C | the binary runs | flowc and then the command are built | `flow: building ...` on stderr | one binary |
| Bootstrap compiler | `compiler/build/flowc_bootstrap` | time of `flowc_stage_a.c` | used | `cc` builds it | `flow: building flowc` | one binary |
| Host compiler | `compiler/build/flowc_host/KEY/flowc` | checksum of the bootstrap C and every file of `compiler/src` | used when the snapshot lags the sources | flowc is built from the sources | a new `KEY` folder | pruned on build |
| Parsed files | `~/.cache/flow/ast/*.ast` | the file's bytes, flowc version, node layout, parse mode, `FLOW_CACHE_SALT` | the module is not parsed | parsed and stored | `FLOWC_PROFILE`: `cache.hits`, `misses`, `stores`, `bypassed` | swept at 1 GB |
| Check records | `~/.cache/flow/ast/*.check` | the entry path; each record also holds the build id and the function's body | the function is not checked | checked and recorded | `FLOWC_CHECK_REUSE_STATS=1` | swept at 1 GB |
| Emitted C | `~/.cache/flow/ast/*.cunit` | build id, module path and bytes, the signature table, every setting the emitter reads | the module is not emitted | emitted and stored | `FLOWC_EMIT_REUSE_STATS=1` | swept at 1 GB |
| Runtime C | `build/flowc_runtime/c` | module bytes, compiler bytes, settings | flowc does not run | emitted and kept | count of files | 512 MB |
| Runtime objects | `build/flowc_runtime/obj` | source bytes, compiler, flags, every `runtime/` header | not compiled | compiled and kept | count of files | 512 MB |
| Runtime archive | `build/flowc_runtime/KEY` | all of the above together | linked as it is | built from the two caches above | a new `KEY` folder | 512 MB |
| C compiler identity | `build/flowc_cc` | path, size and time of the compiler binary | its bytes are not hashed again | hashed | count of files | one small file per compiler |
| Split build objects | `build/flowc_split` | each group's IR, the C compiler and its flags | not compiled | compiled | `FLOW_SPLIT_BUILD=1` only | 512 MB |
| Split build ThinLTO | `build/flowc_split/lto` | kept by the linker | not optimised again | optimised at link | an edit has invalidated every entry in trials so far | pruned by the linker |
| Split build executable | `<exe>.flowstamp` | the preprocessed C, the compilers, the flags | nothing is linked | linked | `split build: unchanged, executable reused` | one per executable |
| Tools | `build/tools`, `build/flow-tools` | times of the program, its imports and the compiler | the binary runs | rebuilt | the build's own output | one per tool |
| JIT objects | `~/.cache/flow/jit` | program path, backend, compiler and settings, with a dependency stamp | not compiled again | compiled | rebuild time | not bounded |
| JIT support library | `build/jit_support` | times of the runtime inputs | used | compiled | count of files | not bounded |
| Library probes | `build/.ossl_prefix`, `build/.omp_flags` | the library's files, the C compiler and its search paths | no probe compile | probed again | none | two small files |

The link of a program built without `FLOW_SPLIT_BUILD` is not cached: the C
compiler runs on the whole generated file each time.

`./flow tool tools/build_trials/main.flow` records the counts above for every
timed build.
