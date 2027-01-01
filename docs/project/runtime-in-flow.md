# Runtime-in-Flow

> Status: Phases 0–2 + follow-on (async, parallel, benches, tape, cont/http/tcp,
> sysinfo, crypto, audio stub, live stubs, threads/race wrappers, macOS audio
> device) landed.

Flow moves **logic** into always-linked modules under [`lib/runtime/`](../../lib/runtime/),
keeping **kernels** (asm, OS, Metal/Cocoa/SDL, the miniaudio device on Linux and
Windows, CPython) native.

## Boundary

| Stay native forever | Why |
|---|---|
| `flow_fctx_*.S`, `flow_fctx_init.c` | ns fiber swap ABI |
| Fiber `run_one` / worker loop / stacks / fchan (`flow_fiber.c`) | calls asm; TLS park/handoff |
| `flow_thread_*` kernels, atomics (`flow_concurrency.c`) | pthread + `__atomic_*` |
| Race TLS tables (`flow_race.c` hooks) | must stay off hot path |
| Cont park/shift/reset (`flow_cont.c`) | fiber + TLS frames |
| Channel/sum **hot loops** in `flow_rt_cchan.c` | Must stay tight C |
| Parallel-for **worker loop** in `flow_rt_parallel.c` | fn-pointer invoke |
| HTTP/TCP sockets + parse/snprintf | BSD sockets |
| `flow_netpoll*.c`, Metal/Cocoa/SDL, Python embed | platform |

| Flow runtime modules | Replaces / owns |
|---|---|
| `time.flow` | `jit_time` |
| `audio_simd.flow` / `audio_spsc.flow` | interleaved f32 + RT ring |
| `audio_device_stub.flow` | no-backend `flow_audio_*` (skipped when a device backend is linked) |
| `audio_device_core.flow` | device record, rings, playback pull, capture channel mapping, low-pass and resampling |
| `audio_device_coreaudio.flow` | macOS `flow_audio_*` device API over CoreAudio; replaces `audio_miniaudio.c` there |
| `audio_device_alsa.flow` | Linux `flow_audio_*` device API over ALSA, built when `FLOW_AUDIO_DEVICE=alsa` |
| `gpu_memory_stub.flow` | non-Darwin GPU ABI |
| `sysinfo_probes.flow` / `sysinfo_print.flow` | host probes + print |
| `concurrency_async.flow` / `fiber_async.flow` | ThreadedAsync / FiberAsync |
| `fiber_benches.flow` / `fiber_netpoll.flow` | fiber bench + netpoll demo |
| `concurrency_parallel.flow` / `concurrency_benches.flow` | parallel-for + chan benches |
| `netpoll_bench.flow` | netpoll sleep timing |
| `tcp.flow` / `http_routed.flow` / `http_bench.flow` | TCP API + HTTP harness |
| `tape.flow` / `cont.flow` | AD tape + cont probe/demo/arm |
| `crypto.flow` | `flow_sha256` / `flow_random_bytes` |
| `threads.flow` / `race.flow` | thread + race probe wrappers |
| `live_stubs.flow` | live host/plugin placeholders |
| `shader_host.flow` | shader CLI (not always-linked) |

Thin forever C: `flow_rt_support.c`, `flow_rt_task_store.c`, `flow_rt_fiber_async.c`,
`flow_rt_parallel.c`, `flow_rt_cchan.c`, `flow_rt_tape_store.c`, `flow_rt_sysinfo.c`,
`flow_rt_crypto.c`.

## Build

`flow` transpiles `lib/runtime/*.flow` with `--c --library --lenient` and links them
into every binary. `FLOW_SKIP_AUDIO_STUB=1` when `flow audio` links a device backend.

## Audio device

On macOS the device layer is Flow. `audio_device_coreaudio.flow` opens AUHAL units
through `extern` declarations of the CoreAudio and AudioToolbox functions and hands
CoreAudio two `@flow_api` functions as its callbacks. No C file sits in between.
A third `@flow_api` function listens for a change of default device and moves open
devices to the new one.
The audio, gfx and record builds link it in place of `runtime/audio_miniaudio.c`.
`FLOW_AUDIO_DEVICE=miniaudio` selects the miniaudio build again.

On Linux, `audio_device_alsa.flow` does the same over ALSA when
`FLOW_AUDIO_DEVICE=alsa` is set. It finds libasound's functions with `dlopen` and
runs one thread per direction. It has not been run on a sound card yet, so Linux
builds `runtime/audio_miniaudio.c` by default. Windows builds
`runtime/audio_miniaudio.c`. A backend for it needs its OS calls and a thread or
callback that runs `flow_adev_render` and `flow_adev_capture` from
`audio_device_core.flow`.

`FLOWC_NO_RUNTIME=1` explicitly omits the bundled runtime for both C and MLIR
links. Generated embedded C, package native inputs, `FLOW_CFLAGS` and
`FLOW_LDFLAGS` still apply. Programs that call runtime functions need to supply
those implementations or the link fails. This option can qualify standalone
programs on a new platform before its full runtime is available.

The native Windows C and MLIR links share a runtime archive with the thread,
fiber, continuation, netpoll and socket
kernels, the Win64 context switch, and the Flow
modules that sit on them. It builds through the native MinGW toolchain with
winpthreads and Winsock. Netpoll uses `WSAPoll` and watches sockets only. A
fiber that waits on a socket polls and yields. TLS, GPU, audio and
Python modules are excluded. TLS is outside the acceptance list of
[#2181](https://github.com/flooooooooooow/flow/issues/2181) and is not ported.
Netpoll does not take pipes on Windows; `fiber_netpoll` uses a loopback
socket pair there. Unresolved runtime calls fail at link time.

The `Windows compiler qualification` workflow runs the thread, channel, fiber,
netpoll, socket and archive link tests on a Windows runner, on C and MLIR.
Read its latest run for what passes natively. Full runtime qualification is
tracked in [#2181](https://github.com/flooooooooooow/flow/issues/2181).

## Phase 3: push the boundary (planned)

Rewrite order, respecting the stay-native table above. Each step keeps the
gates below green and preserves observable behavior.

| Wave | Move to Flow | How |
|---|---|---|
| 1 | `flow_rt_crypto.c` SHA-256 core | Pure computation; port transform/init/update/final to `crypto.flow`; keep `flow_rt_random_bytes` as a 10-line C shim over `getentropy`/`arc4random` |
| 1 | `gfx_record.c` recorder logic | PPM writing, env parsing, key script via `fopen`/`getenv` externs; C keeps nothing but the gfx ABI symbol table |
| 1 | `flow_http_bench.c` harness | Finish the port into `http_bench.flow` |
| 1 | `flow_rt_sysinfo.c` probes | `sysconf`/`sysctlbyname` via externs into `sysinfo_probes.flow` |
| 2 | `flow_tls.c` session logic | HTTP/2 framing, HPACK literals, read/write retry loops, and selftest orchestration in `tls.flow`; OpenSSL calls become guarded 3-line C shims |
| 3 | Thin-shim shrink | Reduce `flow_rt_support/task_store/tape_store` to the fn-pointer trampolines only; everything else in Flow |

Findings from wave 1 (2026-08-05): `flow_rt_sysinfo.c` is irreducible platform
glue (`#if` per-OS branches, per-OS `_SC_*` constants) and stays as-is.
`flow_tcp.c` socket setup stays native because `sockaddr_in` layout differs per
OS (`sin_len` on BSD/macOS). `flow_cont.c` demo bodies must run as C callbacks
on fiber stacks, so the demo surface is already at the boundary. Done in wave 1:
SHA-256 core (`crypto.flow`, bit-exact vs hashlib) and the HTTP bench serve +
client loops (`http_bench.flow`); C keeps the CSPRNG and the threaded
accept-loop server.

Progress (2026-08-05, evening): all planned waves have landed.
- TLS/HTTP2 protocol logic in `tls.flow` (576 lines Flow; `flow_tls.c` 702 to
  478, OpenSSL shims + cert machinery only). Selftest output byte-identical.
- HTTP response formatting and route parsing in `http_routed.flow` (pure Flow
  byte assembly; `flow_tcp.c` 338 to 275). Remaining C: middleware globals
  needing atomics, sockets, thread/fiber harnesses.
- Recorder logic in `gfx_record.flow` (env contract, key scripts, PPM writing;
  `gfx_record.c` 237 to 186, ABI table + framebuffer only). Frames
  byte-identical to the C recorder.
- Module statics landed as a language feature (LANGUAGE_SPEC 3.3.1), unlocking:
  tape store fully in Flow (`flow_rt_tape_store.c` deleted) and the task store
  shrunk to its pthread trampoline (109 to 68 lines). Shared mutable state
  stays mutex-guarded exactly as before; function-pointer tables and pthread_t
  arrays stay in C.

Stays native regardless: fctx asm + init, fiber worker loop, pthread/atomic
kernels, race TLS tables, cchan and parallel-for hot loops, netpoll kqueue/epoll,
Metal/Cocoa/SDL, the miniaudio device on Linux and Windows, CPython embed.

## Gates

```bash
flow test-runtime tests/runtime/test_{threaded_async,fiber_async,parallel_for,concurrent_channels}.flow
flow run examples/concurrency/{cont_demo,http_routed,fiber_netpoll,http_hello}.flow
flow run examples/crypto/runtime_sha256.flow
flow run examples/ml/tape_mul.flow
FLOW_CFLAGS='-O2' flow run benchmarks/concurrency/chan_pingpong_fiber.flow
```
