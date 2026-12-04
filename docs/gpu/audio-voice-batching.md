# GPU voice-batch synthesis (experimental)

Flow can already lower a subset of `@gpu` functions to GPU code, but its
existing `stdlib/audio/gpu.flow` is not a polyphonic GPU synthesizer.
This experiment is a concrete first step: **one stateful resonator per GPU
thread**, an ordered time loop *inside* each voice, a separate mix pass,
and persistent state across consecutive blocks.

## Reproduce the executable parity case

```sh
./flow gpu-lower tests/gpu_lower/kernels/modal_bank.flow --target metal --run --ulp 0
./flow tool tests/gpu_lower/run.flow --only modal_bank
```

The Flow source is
[`tests/gpu_lower/kernels/modal_bank.flow`](../../tests/gpu_lower/kernels/modal_bank.flow).
The CPU reference and GPU version use the same `@gpu` kernels. The CPU
harness independently proves cross-block behaviour before any device
comparison:

- an unsplit 128-sample recurrence for voice 0 must match both the
  mid-block state (after 64 samples) and the final state (after 128);
- block 0 must mutate state away from the initial excitation, and block 1
  must mutate it further rather than replaying block 0;
- distinct coefficients must leave voice 0 and voice 1 in different final
  states;
- the first sample of block 1 must equal the recurrence step from the
  mid-block SoA state (continuity across the dispatch boundary).

The `gpu-lower` harness then checks the device's intermediate state and
both blocks of per-voice and mixed samples against that reference. In
environments without a GPU/toolchain, runnable targets are SKIP; PTX and
HSACO generation still exercise lowering. SKIP is not evidence of device
parity.

A voice is a second-order resonator with coefficients prepared on the CPU:

```text
y[n] = a[voice] * y[n-1] + b[voice] * y[n-2]
partial[frame, voice] = gain[voice] * y[n]
mix[frame] = sum_voice partial[frame, voice]
```

Two state arrays (`prev`, `older`) are **structures of arrays**: one
contiguous array per state variable, with no per-voice object allocated.
The coefficients and gains are separate arrays. The output partials are sample-major, so adjacent GPU threads
write adjacent float samples at a given instant. The independent
`mix_modes` dispatch reads those partials and returns only one sample
per frame to the host. This specific reduction is a correctness
reference, not a scalable production reduction for tens of thousands
of voices.

```text
CPU: configure modes        GPU: render block 0          GPU: mix block 0
                              state A -> B
CPU: reuse state B          GPU: render block 1          GPU: mix block 1
                              state B -> C
CPU: consume stereo mix / run single-instance DSP and I/O
```

The prototype uses two distinct state-buffer pairs so it also works
with GPU runners that forbid in-place output, including the MLX parity
runner. A production synthesizer should use persistent buffers and
double-buffer state across calls, not rebuild the runner or serialize
through the test fixture.

## Why batching is essential

A recursive oscillator or filter has a loop-carried dependency:
sample `n + 1` depends on sample `n`. Splitting a **single** voice
across many GPU threads is generally unhelpful. Splitting **many
independent voices** across GPU threads preserves the recurrence and
amortizes dispatch. This is the relevant insight from
[Faust's Mojo GPU synthesis study](https://github.com/grame-cncm/faust-rs/blob/main/docs/mojo-gpu-synthesis-en.md).

Faust's reported speedups and latency were measured on its implementation
and hardware. They are **not Flow benchmarks**. This prototype claims only
a portable lowering/parity target, pending verification on GPU hardware.

## Required production follow-ups

This test is deliberately **not** a real-time instrument yet.

The proposed ownership, lifetime, reset, state handoff, callback, queue, and
fallback contract is recorded in the [runtime ADR proposal](#runtime-adr-proposal).
It must receive review before a public runtime API is stabilized.

A production implementation needs a Flow-native, typed voice/parameter
description and a lowering path that specialises a single voice into
batched GPU kernels. The current GPU emitter subset has limited math
functions and no general automatic state promotion or arbitrary DSP
lowering. Delay-line state needs distinct treatment from register-suitable
scalar recurrence.

The runtime needs resident kernels and state buffers, control updates
without per-block compilation or allocation, multi-level GPU reductions
for very large voice counts, bounded command submissions, and deterministic
CPU fallback. The audio callback must **never** wait for a GPU fence:
a separate worker should render ahead into a bounded single-producer,
single-consumer block queue. Measure end-to-end latency, underruns,
p99.9 block time, GPU wake-up jitter, and power at 64/128/256/512 frames;
do not infer safety from average GPU execution time.

Compare against a **well-optimised CPU structure-of-voices** baseline. A
CPU interpreter of GPU-oriented storage is the weaker reference. Add offline modal
fitting and differentiable DSP only after the synthesis path is correct.

## Gate 1a: other voices, variable blocks, parameter updates

[`tests/gpu_lower/kernels/voice_osc_varblocks.flow`](../../tests/gpu_lower/kernels/voice_osc_varblocks.flow)
covers the next correctness slice after the modal bank:

```sh
./flow tool tests/gpu_lower/run.flow --only voice_osc_varblocks
```

- **Other voice program:** 64 independent phase-accumulator oscillators
  with SoA phase, frequency and gain. The modal bank's resonators are a
  separate program.
- **Variable block sizes:** block 0 is 48 frames; block 1 is 80 frames,
  with separate frame scalars and differently sized partial/mix buffers.
- **Mid-stream parameter updates:** block 1 binds new frequency and gain
  buffers while continuing from the mid-block phase.
- **Negative checks in `main()`:** returns nonzero if phase is reset to
  the initial excitation between dispatches, if block 1 is replayed with
  the old length and coefficients, or if the first sample of block 1
  matches a reset-from-init formula under the new parameters.

Phase wrap and delay-line topologies remain separate follow-ups (they need
`if`-assigned locals inside GPU loops). One-pole / biquad banks and
Karplus-Strong are covered by companion PRs under the same epic.

## Current constraints

The modal bank remains a fixed two-block, mono test with 128 modes and
64 frames/block. The oscillator case above varies block length and
parameters but still has no file I/O, allocations, transcendentals or
effects. Both compile through the existing `gpu-lower` harness; neither
is yet a dispatchable callback-based audio library. Native
`audio/gpu.flow` contains other experimental Metal routines and should
not be conflated with this execution model.

## Runtime ADR proposal

Status: **proposal for review**. This section defines the runtime contract
that must be accepted before a public GPU audio API is stabilized. It records
no shipped API or real-time guarantee.

### Context

The GPU voice examples prove compiler lowering and CPU parity for stateful
kernels. They allocate through the test runner and read results back for each
dispatch. They do not provide a resident audio engine.

An audio callback cannot wait for GPU work. A dispatch that finishes after its
audio deadline cannot be repaired by blocking the callback. The runtime needs
a separate producer that owns device work and supplies completed blocks
through bounded storage.

### Proposed decisions

#### Ownership and lifetime

- An engine handle owns its device context, queue, pipelines, GPU buffers,
  worker threads, event storage, CPU fallback state, and audio block queues.
- Creation and destruction happen on a control thread. The engine is fully
  prepared before an audio callback can access it.
- The callback borrows its output buffer only for that call. The engine does
  not retain caller-owned pointers. Control updates copy data into bounded,
  engine-owned storage before the update call returns.
- Destruction first detaches the callback, then stops and joins workers, then
  releases device resources. Destruction from the callback is invalid.
- No API may expose an owning GPU buffer whose lifetime depends on a callback
  invocation or a temporary host mapping.

#### Audio callback

The callback only reads a completed block from a bounded, lock-free
single-producer, single-consumer ring and copies samples to the supplied
output. It performs no GPU submission or wait, compilation, allocation, lock
acquisition, file or device I/O, logging, or host synchronization.

If the next block is unavailable, the callback writes silence and increments
an atomic underrun counter. It does not repeat an old block because stale
audio can conceal a scheduling failure and violate the frame timeline. The
callback never waits for a fallback block.

The callback consumes blocks in monotonically increasing frame order. Each
block carries a frame start, frame count, channel count, and reset generation.
Blocks with a stale generation or unexpected frame start are discarded and
counted as underruns. The consumer retains a cursor when a callback consumes
only part of a block. If a callback spans blocks, it copies each contiguous
part in order and writes silence for any missing frames.

#### Producer and queues

- One producer owns each engine's mutable synthesis state and writes the
  output ring. One audio callback consumes it.
- Ring capacity is fixed at engine creation. Audio processing allocates no
  memory. Queue-full behavior rejects or defers control updates; it never
  overwrites unread audio.
- Engine creation verifies that the callback's queue indices and counters use
  lock-free atomics on the target. A target without them cannot claim the
  real-time callback contract.
- The producer submits work far enough ahead to cover measured wake-up and
  device jitter. It bounds the amount of queued future audio so event changes
  do not acquire unbounded latency.
- Timestamped note and parameter events enter a bounded control queue. The
  producer applies them at their declared sample frame. Once a block is
  published, its samples and state transition are immutable.
- A queue overflow is reported to the control side. The engine does not
  silently drop, reorder, or partially apply a multi-event update.

#### State handoff and reset

The producer is the only writer of voice state. It associates every state
transition and rendered block with a frame interval and generation. GPU
state checkpoints copy through a preallocated readback ring. The producer
observes transfer completion asynchronously. It retains bounded input and
event history from the latest available checkpoint through the current frame.
The producer can wait for a GPU fence while collecting a checkpoint; the audio
callback cannot.

The CPU fallback starts from the latest completed checkpoint and replays the
same Flow DSP, input, and event stream to the next uncommitted frame. The
producer publishes fallback audio only at that frame. If it cannot meet that
frame, the callback emits silence until a correctly ordered block is ready.
It never splices stale or out-of-order audio into the stream.

A reset request enters the bounded control queue. The producer increments the
generation and schedules a defined initial state at a frame boundary. It
discards queued blocks from earlier generations and renders from the reset
state. The callback outputs silence while waiting for the first block of the
new generation.

#### Device failure and overload

Device errors, queue stalls, missed deadlines, fallback transitions, queue
depth, and underruns are observable counters or records read outside the
callback. A device failure disables submissions to that backend for the
engine instance. The producer attempts CPU rendering from the latest valid
checkpoint. Recovery requires device reinitialization on the control thread,
then resumes at a later frame boundary with an explicit state transfer and
generation change.

The runtime does not claim hard real-time safety from average kernel time or
from a host-side mock. If neither backend can supply a block on time, the
callback writes silence and records the miss.

### Alternatives rejected for this proposal

- Synchronous GPU work in the audio callback. Device wake-up and fence waits
  have unbounded callback latency.
- Per-block runner construction or device-buffer allocation. Both add
  unpredictable work and break resident execution.
- Repeating the previous audio block on underrun. This hides missed frames
  and changes the intended signal timeline.
- CPU fallback inside the callback. It makes callback cost depend on the
  entire synthesis graph and can allocate or block.
- A raw GPU buffer handle exposed to application code. Its device mapping and
  lifetime would outlive the synchronization contract.

### Required evidence before API stabilization

- Tests for callback silence, queue underrun and overflow, frame order,
  generation changes, reset, worker shutdown, device loss, and CPU fallback.
- A runtime audit showing the callback path performs only bounded ring reads,
  sample copies, and atomic counter updates.
- CPU and GPU output parity across supported voice programs, variable blocks,
  event updates, resets, and state handoff.
- At least 60 seconds of end-to-end runs for each claimed target. Record
  p50, p99 and p99.9 scheduling time, device latency, dropouts, queue depth,
  fallback count, power, and machine details at the issue's listed block and
  voice counts.
- Real-device evidence for each supported GPU backend. Generated PTX, SPIR-V,
  Metal source, or a host reference alone does not establish device execution.

Until these decisions receive human review and the evidence gates pass, the
existing voice batch programs remain compiler and parity tests only.
