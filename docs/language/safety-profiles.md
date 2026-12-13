# Safety profiles

Flow supports build profiles that tighten the C backend and clang flags for
MISRA/CERT-oriented work (ROADMAP W6, issues #273 / #285).

## Profiles

| Profile | How to enable | Behavior |
|---------|---------------|----------|
| **default** | (none) | Full language. Application TUs get runtime div0/shift/bounds guards. Overflow checks off. |
| **safety** | `FLOW_PROFILE=safety` or `--profile=safety` | `-Werror` (with known-noise waivers); signed overflow guards (`FLOW_OVERFLOW_CHECK`); **rejects recursive functions** (MISRA 17.2); **requires `@max_iterations(N)` on while** (MISRA 17.4). |
| **flight** | `FLOW_PROFILE=flight` or `--profile=flight` | Inherits safety guards. Statically verifies zero heap allocations across the call graph and bans recursion. |
| **embedded** | *(planned)* | Prefer static allocation; no GC assumptions. |

## Declaring the profile in the manifest

A package declares its certified profile in `flow.toml`, next to the `host`
key `flow init` already writes:

```toml
[build]
host = "flowc"
profile = "flight"
```

`./flow run` and `./flow compile` read the nearest manifest above the program
and set `FLOW_PROFILE` from it, so a build from a fresh clone keeps the
certified checks that a flag or a CI job would otherwise have to carry. The
accepted values are `default`, `safety` and `flight`; any other value stops
the build.

An explicit `--profile` or `FLOW_PROFILE` that disagrees with the manifest is
an error. A quiet override drops the certified checks, which is the failure
the key exists to prevent. A matching value is accepted.

The key is a default for the whole package. It reaches builds that go through
`./flow`, and a direct `flowc` or `./flow tool` run still needs its own flag.

## Flight profile verification

Under `flight` (`FLOW_PROFILE=flight` or `--profile=flight`), the compiler statically verifies that no function directly or transitively allocates or frees heap memory. Calls to `malloc`, `free`, `realloc`, or functions that touch dynamic memory produce compile-time errors. Recursion is prohibited. Loops require static iteration bounds via `@max_iterations(N)`.

## Temp arena (strcat / closures)

String `+` and escaping closure envs allocate through `flow_temp_alloc` and are
released by `flow_temp_free_all` at process exit (`atexit`). This closes the
strcat/closure leaks for short-lived programs (#267 / #268). Long-running
servers should prefer arenas or avoid heap concat.

## Loop bounds (#272)

Under `safety` / `flight`, every `while` must carry `@max_iterations(N)`:

```flow-pseudocode
@max_iterations(1000)
while cond {
    # ...
}
```

Counted `for i in 0 to N` loops are already bounded and need no attribute.
The C backend emits a runtime counter that aborts if the bound is exceeded.

## Inspect flags / scan generated C

```bash
./flow show-flags
./flow show-flags --profile=safety --sanitize=ub,asan
./flow analyze --standard=misra-c-2024 build/prog.c
```

## Still open (epic #285)

- WCET (#282), printf in generated code (#281)
