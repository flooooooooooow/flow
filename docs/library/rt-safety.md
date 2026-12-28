# Real-Time Safety Policy (Audio)

Contract for code that runs on the **audio / callback thread** (or any path that must meet a hard deadline).

> [!important] No heap on the audio thread
> Allocate, free, open devices, and load assets **before** `audio_device_start` (or outside the process callback). The realtime path may only touch pre-allocated memory.

## Compile-time enforcement: `@rt_safe`

Mark a function with the `@rt_safe` attribute to have the type checker reject
any call (direct or transitive) from that function into a heap-touching
API:

```flow
struct FilterState {
    z: f32
}

@rt_safe
function process_block(state: ptr<FilterState>, block_size: i32) -> void {
    let mut i: i32 = 0
    while i < block_size {
        # filter math over pre-allocated state only
        i = i + 1
    }
}
```

`@rt_safe` uses Flow's existing decorator syntax (like `@gpu`, `@inline`,
`@only(...)`) rather than a comment pragma, since the parser already
supports attributes on `function` declarations.

**What's checked today** (flowc, `compiler/src/sem_check.flow` / `rt_summary.flow`):

- Direct calls to `malloc`, `calloc`, `realloc`, `free` (and the generic
  `alloc`/`dealloc` builtins) from an `@rt_safe` function are a type error.
- Direct calls to `lib/stdlib/memory.flow` helpers that wrap those primitives
  (`alloc_bytes`, `alloc_zeroed`, `alloc_i32`, `alloc_f32`, `alloc_f64`,
  `arena_create`, `arena_destroy`) are a type error.
- **Transitive** calls are also caught: if an `@rt_safe` function calls a
  helper that (however indirectly) calls one of the names above, that's a
  type error too. The checker builds a call graph and reports the first
  heap-touching call in the chain. Across modules it consults a compact
  effect/lifetime summary for each public function (callback-safe /
  frame-safe, may allocate/free, may block/lock, may do device/file/network
  I/O, declared lifetime domain) and keeps one provenance edge per newly
  introduced bit so the diagnostic still names the call chain (#765).
- **Indirect callables** used from `@rt_safe` / `@lifetime(callback)` must
  carry a proven `with rt_safe` contract, or they are rejected as an
  unresolved dynamic call. Binding a named function or a closure to
  `(T) -> R with rt_safe` verifies that callable's call graph. Closures are
  also checked for unproven function-typed captures and for pointer/span
  captures of locals that would escape the creating frame. Diagnostics name
  the indirect callable and the unsafe operation it can reach. The contract
  is compile-time metadata and is erased before codegen (#766).
- **Trait methods** carry the same contract when the trait declares them
  `@rt_safe`. Every `impl` of that method is then checked as if it were
  marked `@rt_safe`, whether or not any caller is RT-safe yet, so a new
  impl cannot break callers that dispatch through the trait. The
  diagnostic names the impl function and the trait method:

  ```flow
  trait Processor {
      @rt_safe
      function process(self, x: f32) -> f32
  }
  ```

  `recv.process(x)` resolves to the impl for the receiver's type
  (`Gain_Processor_process`), which is a direct call in the RT call graph.
  The contract is compile-time only (#766).
- Bump allocation from an *already-created* arena is allowed: `arena_alloc`,
  `arena_alloc_i32`, `arena_alloc_f32`, `arena_reset`, `arena_used`, and
  `arena_remaining` never call `malloc`/`free` themselves, so they stay
  RT-safe. Only creating or destroying the arena's backing storage
  (`arena_create` / `arena_destroy`) is forbidden. Do that in prep/teardown
  and pass the live `Arena` into the `@rt_safe` path.
- This runs in both `--strict` (error, exit 1) and `--lenient` (printed
  warning, compiles anyway) modes, matching every other type-checker
  diagnostic.

**Known gaps** (not yet enforced; still a coding policy for these):

- Closures and higher-order `with rt_safe` callables are the #766 slice
  (PR #1348). Function-pointer contracts (`with rt_safe`) are checked
  (#1310). A uniquely resolved `impl` method is in the `@rt_safe` call
  graph; method calls that resolve to no `impl` for the receiver's type and
  are not a proven `with rt_safe` function value are treated as unresolved
  dynamic calls and rejected on an RT-safe path.
- `extern` C calls that are not a known may-effect and not on the
  known-safe allow-list (math, atomics, bounded copies, numeric
  conversions, print) carry `unknown` and are rejected from `@rt_safe` /
  `callback`. See [rt-summaries.md](../language/rt-summaries.md).
- Device/file/network calls on the known-name list (`audio_device_open`,
  `fopen`, GPU submit, …) are recorded as I/O on the summary and rejected
  from `@rt_safe` / `callback`.
- No enforcement for unbounded loops or unbounded `printf`: those remain a
  review-time concern.
- **Locks are compile-time checked:** `pthread_mutex_lock` /
  `pthread_cond_wait` / `pthread_rwlock_rdlock` / `pthread_rwlock_wrlock` /
  Flow `mutex_lock` / `condvar_wait` / `rwlock_rdlock` / `rwlock_wrlock` /
  `semaphore_wait` / `sem_wait` (and transitive wrappers) are rejected inside
  `@rt_safe` with a "may block / priority inversion" diagnostic. Blocking
  channel ops (`channel_i32_send` / `recv` / `select2`) are not yet name-checked.

## Lifetime domains

`@rt_safe` answers one question: does this call chain touch the heap or block.
[Lifetime domains](../language/lifetime-domains.md) answer the other one: how
long does this memory live, and who is allowed to keep a reference to it.

```flow
struct LifetimeFilterState {
    z: f32
}

@lifetime(callback)
function process_lifetime_block(state: ptr<LifetimeFilterState>, n: i32) -> void { }
```

`@lifetime(callback)` **is** `@rt_safe`: it runs the same whole-program call
graph and rejects the same names, with a diagnostic that says
"is in the `callback` lifetime domain, which forbids allocation" instead of
"is marked '@rt_safe'". Writing both attributes is allowed and changes
nothing. On top of that a domain-annotated function is checked for escapes:
storing a reference to one of its locals in a longer-lived module static, or
returning one, is an error naming both domains.

`@lifetime(frame)` is the weaker sibling for a render or block loop. It
forbids heap create/destroy so bumping a pre-made arena is the way to
allocate, and it permits a lock, which `callback` does not.

`@lifetime(session)` and `@lifetime(application)` place no allocation
restriction; they exist so the escape and call-ordering rules have a
longer-lived end to point at. Prep and teardown belong there.

## Thread model

| Phase | Thread | Role |
|-------|--------|------|
| Setup / teardown | Main (or worker) | Open device, size buffers, init graphs, allocate delay lines / arenas |
| Process | Audio callback | Read/write samples, run filters/graphs, pull control values |
| Control | Main / UI / MIDI | Mutate parameters via atomics, lock-free queues, or double-buffered state |

The I/O layer (`stdlib/audio/io.flow` over `lib/runtime/audio_device_coreaudio.flow`
on macOS and `runtime/audio_miniaudio.c` elsewhere) uses an SPSC
ring whose hot path is Flow (`lib/runtime/audio_spsc.flow` over `flow_atomic_*`) so
user code does not register a C function pointer; the same deadline rules still
apply to anything that fills or drains those buffers under load. No heap, locks,
or blocking waits inside the ring ops.

## Allowed on the audio thread

- Arithmetic, branches, fixed-bound loops over a known block size
- Stack locals and pre-sized `array<T, N>` / caller-provided buffers
- In-place DSP: filters, oscillators, delay lines with storage allocated at init
- Fixed-size graphs (`graph_scheduler`, `graph_bus`) once nodes/buffers exist
- SIMD helpers that do not allocate (`stdlib/audio/simd.flow`)
- Lock-free / atomic parameter reads (or one-writer control smoothing)
- `printf`-style logging only in **debug** builds: never in shipping realtime paths

## Forbidden on the audio thread

| Forbidden | Why |
|-----------|-----|
| `malloc` / `calloc` / `realloc` / `free` / `alloc_*` | Unbounded latency, fragmentation, locks: **compile-time checked** in `@rt_safe` functions |
| `arena_create` / growing arenas | Same as heap; prefer `arena_reset` of a prep-allocated arena **off** the callback if used at all: **compile-time checked** in `@rt_safe` functions |
| `audio_buffer_alloc_*`, delay-line create/resize | Setup-only |
| `audio_device_open` / `start` / `stop` / `close` | Syscalls and driver work |
| File, network, GPU submit, Metal/CUDA allocate | Blocking / jitter |
| Unbounded locks, `mutex`, `cond_wait`, waiting on UI | Priority inversion, glitches: **compile-time checked** for known lock/wait names in `@rt_safe` |
| Dynamic string formatting / unbounded `printf` in release | Allocation and I/O |
| Resizing graphs, hot-loading plugins mid-callback without a prep stage | Hidden allocation and races |

## Prep vs process checklist

1. **Prep (non-RT):** open device → allocate buffers / delay storage → `audio_graph_init` (or equivalent) → start device.
2. **Process (RT):** for each block, process into existing buffers; read control values; never grow structures.
3. **Teardown (non-RT):** stop device → free everything.

## Stdlib guidance

| Module | RT notes |
|--------|----------|
| `audio/filters.flow`, `oscillators.flow`, `control.flow` | Process-safe once state exists |
| `audio/delay_line.flow` | Create/resize off-thread; `process` on-thread |
| `audio/graph*.flow` | Fixed capacity; init before start |
| `audio/io.flow` | Open/start/stop off-thread; read/write under deadline |
| `audio/gpu.flow` | Not RT-safe for allocate/submit unless a dedicated non-blocking design is used |
| `stdlib/memory.flow` | Heap APIs are **setup-only** on audio paths |

## Related

- [Audio DSP](audio.md): modules and I/O backends
- [Memory](memory.md): heap and arenas (use only in prep/teardown for RT apps)
- [Lifetime domains](../language/lifetime-domains.md): `callback` / `frame` /
  `session` / `application`, and the escape rule between them
- Examples: `examples/audio/loopback_effects.flow`, `examples/audio/bus_graph_demo.flow`
- Tests: `tests/lang/test_rt_safe_indirect.flow`,
  `tests/lang/test_rt_safe_known_safe.flow`,
  `compiler/fixtures/typecheck_rules/rt_safe_*.flow`
