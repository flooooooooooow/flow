# Standard Library API (generated)

> Auto-generated from `lib/stdlib/` by `flow tool gen_stdlib_docs`. Per-function docs come from `#` comments immediately above each `export function`.

## Modules

### `ai.flow`

Flow stdlib: game-AI trainers.  Three small trainer families for game agents, all storage in module statics

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `ai_seed` | `(seed: u32) -> void` | - |
| `ai_rand_range` | `(n: i32) -> i32` | Uniform integer in [0, n). n <= 0 returns 0. |
| `ai_rand_f32` | `() -> f32` | Uniform f32 in [0, 1). |
| `ai_rand_signed` | `() -> f32` | Uniform f32 in [-1, 1). |
| `ai_rand_gauss` | `() -> f32` | Approximately normal (sum of three uniforms, rescaled to std ~1). |
| `ai_hash_mix` | `(x: i32) -> i32` | 32-bit integer mixing hash (fmix-style). Always returns a non-negative i32. Use it to fold game-state features into a Q-table state id. |
| `q_init` | `(seed: u32) -> void` | Zero the table and seed the shared RNG. |
| `q_value` | `(state: i32, action: i32) -> f32` | - |
| `q_best` | `(state: i32, n_actions: i32) -> i32` | Greedy action (ties break toward the lowest index). |
| `q_select` | `(state: i32, n_actions: i32, epsilon: f32) -> i32` | Epsilon-greedy action selection. |
| `q_update` | `(s: i32, a: i32, r: f32, s_next: i32, n_actions: i32, alpha: f32, gamma: f32) -> void` | One Q-learning update: Q(s,a) += alpha * (r + gamma * max_a' Q(s',a') - Q(s,a)) |
| `q_update_terminal` | `(s: i32, a: i32, r: f32, alpha: f32) -> void` | Terminal update: the target is just the reward (no bootstrap). |
| `q_epsilon` | `(step: i32, total: i32, eps_start: f32, eps_end: f32) -> f32` | Linear epsilon decay: eps_start at step 0, eps_end at step >= total. |
| `ga_init` | `(pop: i32, dim: i32, seed: u32) -> void` | Random population of `pop` genomes with `dim` genes each, in [-1, 1). |
| `ga_pop_size` | `() -> i32` | - |
| `ga_genome_dim` | `() -> i32` | - |
| `ga_get` | `(i: i32, j: i32) -> f32` | - |
| `ga_set` | `(i: i32, j: i32, v: f32) -> void` | - |
| `ga_fitness_set` | `(i: i32, f: f32) -> void` | - |
| `ga_best_index` | `() -> i32` | - |
| `ga_best_fitness` | `() -> f32` | - |
| `ga_evolve` | `(elite_frac: f32, mutate_sigma: f32) -> void` | One generation: keep the top elite_frac unchanged, refill the rest with tournament-selected parents, uniform crossover and gaussian mutation. Fitness values are reset to 0 afterwards; re-evaluate before the next evolve. |
| `mlp_init` | `(n_in: i32, n_hid: i32, n_out: i32, seed: u32) -> void` | Configure sizes (clamped to the static budget) and randomize weights. |
| `mlp_forward` | `(x: ptr<f32>) -> void` | Forward pass: caches input, hidden tanh activations and output logits. |
| `mlp_output` | `(j: i32) -> f32` | Output logit j from the last forward pass. |
| `mlp_argmax` | `() -> i32` | Greedy action from the last forward pass. |
| `mlp_prob` | `(j: i32) -> f32` | Softmax probability of action j (valid after mlp_sample or mlp_reinforce). |
| `mlp_sample` | `() -> i32` | Sample an action from the softmax over the last forward pass's logits. |
| `mlp_reinforce` | `(x: ptr<f32>, action: i32, advantage: f32, lr: f32) -> void` | REINFORCE step: one gradient-ascent update on advantage * log pi(action \| x). Runs its own forward pass, so it can replay stored (x, action) pairs. |
| `mlp_train_mse` | `(x: ptr<f32>, target: ptr<f32>, lr: f32) -> f32` | Supervised step: squared-error loss on the linear outputs, SGD update. Returns the loss before the update. |

### `array.flow`

Sum the first `size` elements of an f32 array.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `sum` | `(arr: array<f32>, size: i32) -> f32` | Sum the first `size` elements of an f32 array. |

### `async.flow`

Async primitives via algebraic effects  Call sites perform `Async` / `AsyncIO` operations; a capability supplies the

**Effects:** `Async`, `AsyncIO`, `TcpEffect`, `Cont`

**Capabilities:** `BlockingTcp`, `SimulatedAsync`, `ThreadedAsync`, `FiberAsync`, `BlockingAsyncIO`, `NetpollAsyncIO`, `FiberCont`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `tcp_listen` | `(port: i32) -> i32` | Convenience (not effect ops): listen/accept/close for echo demos. |
| `tcp_accept` | `(listen_fd: i32) -> i32` | - |
| `tcp_close` | `(fd: i32) -> i32` | - |
| `async_set_maxprocs` | `(n: i32) -> void` | - |
| `async_maxprocs` | `() -> i32` | - |
| `cont_scaffold_available` | `() -> i32` | - |
| `cont_demo_shift` | `() -> i32` | - |
| `cont_demo_reset` | `() -> i32` | - |
| `cont_arm_resume` | `(value: i32) -> void` | - |
| `cont_resume` | `(value: i32) -> i32` | - |
| `cont_has_pending` | `() -> i32` | - |
| `async_delay` | `(ms: i32) -> void with Async` | Thin helpers (same ops; clearer call sites) |
| `async_spawn` | `(task_id: i32) -> void with Async` | - |
| `async_join` | `(task_id: i32) -> i32 with Async` | - |
| `async_sleep_ms` | `(ms: i32) -> void with AsyncIO` | - |
| `async_poll_read` | `(fd: i32, timeout_ms: i32) -> i32 with AsyncIO` | - |

### `audio/clock.flow`

Audio Clock Module - BPM, Tempo, and Timing  Makes rhythm and timing incredibly easy with BPM-based scheduling.

**Structs:** `Clock`, `TimeSignature`, `SwingClock`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `clock_new` | `(bpm: f64, rate: SampleRate) -> Clock` | Create a clock at given BPM and sample rate |
| `clock_new_with_sig` | `(bpm: f64, rate: SampleRate, sig: TimeSignature) -> Clock` | Create a clock with custom time signature |
| `clock_slow` | `(rate: SampleRate) -> Clock` | Common BPM presets |
| `clock_medium` | `(rate: SampleRate) -> Clock` | - |
| `clock_fast` | `(rate: SampleRate) -> Clock` | - |
| `clock_house` | `(rate: SampleRate) -> Clock` | - |
| `clock_dnb` | `(rate: SampleRate) -> Clock` | - |
| `clock_techno` | `(rate: SampleRate) -> Clock` | - |
| `time_sig_4_4` | `() -> TimeSignature` | Time Signature Presets |
| `time_sig_3_4` | `() -> TimeSignature` | - |
| `time_sig_6_8` | `() -> TimeSignature` | - |
| `time_sig_5_4` | `() -> TimeSignature` | - |
| `time_sig_7_8` | `() -> TimeSignature` | - |
| `samples_per_beat` | `(clock: Clock) -> i64` | Get samples per beat |
| `samples_per_bar` | `(clock: Clock) -> i64` | Get samples per bar |
| `samples_per_measure` | `(clock: Clock) -> i64` | Get samples per measure (alias for bar) |
| `samples_per_whole` | `(clock: Clock) -> i64` | Get samples per whole note (4 beats in 4/4) |
| `samples_per_half` | `(clock: Clock) -> i64` | Get samples per half note (2 beats) |
| `samples_per_quarter` | `(clock: Clock) -> i64` | Get samples per quarter note (1 beat in 4/4) |
| `samples_per_eighth` | `(clock: Clock) -> i64` | Get samples per eighth note (half beat) |
| `samples_per_sixteenth` | `(clock: Clock) -> i64` | Get samples per sixteenth note |
| `samples_per_thirtysecond` | `(clock: Clock) -> i64` | Get samples per thirty-second note |
| `samples_per_quarter_dotted` | `(clock: Clock) -> i64` | Get samples per dotted quarter (1.5 beats) |
| `samples_per_quarter_triplet` | `(clock: Clock) -> i64` | Get samples per triplet quarter (2/3 beat) |
| `clock_on_beat` | `(clock: Clock, sample_pos: i64) -> bool` | Check if we're on a beat boundary (within tolerance) |
| `clock_on_bar` | `(clock: Clock, sample_pos: i64) -> bool` | Check if we're on a bar boundary |
| `clock_on_sixteenth` | `(clock: Clock, sample_pos: i64) -> bool` | Check if we're on a sixteenth note |
| `clock_current_beat` | `(clock: Clock, sample_pos: i64) -> i64` | Get current beat number (0-indexed) |
| `clock_current_bar` | `(clock: Clock, sample_pos: i64) -> i64` | Get current bar number (0-indexed) |
| `clock_beat_in_bar` | `(clock: Clock, sample_pos: i64) -> i32` | Get beat within current bar (0-3 for 4/4) |
| `clock_sixteenth_in_beat` | `(clock: Clock, sample_pos: i64) -> i32` | Get sixteenth note number within current beat (0-3) |
| `clock_set_bpm` | `(clock: Clock, new_bpm: f64) -> Clock` | Change BPM (returns new clock) |
| `clock_scale_tempo` | `(clock: Clock, factor: f64) -> Clock` | Multiply BPM by factor (for tempo changes) |
| `clock_double_tempo` | `(clock: Clock) -> Clock` | Double tempo (half-time -> normal) |
| `clock_half_tempo` | `(clock: Clock) -> Clock` | Half tempo (normal -> half-time) |
| `swing_clock_new` | `(bpm: f64, rate: SampleRate, swing: f64) -> SwingClock` | - |
| `swing_position` | `(sclock: SwingClock, sixteenth: i32) -> f64` | Get swung position for a sixteenth note (0-3 within beat) Even sixteenths (0, 2) play early, odd (1, 3) play late |
| `bpm_to_hz` | `(bpm: f64) -> f64` | Convert BPM to Hz (frequency of quarter notes) |
| `hz_to_bpm` | `(hz: f64) -> f64` | Convert Hz to BPM |
| `ms_per_beat` | `(clock: Clock) -> f64` | Get milliseconds per beat |
| `beats_per_second` | `(clock: Clock) -> f64` | Get beats per second |
| `delay_time_samples` | `(clock: Clock, note_value: f64) -> i64` | Calculate delay time in samples for a note value note_value: 1.0 = whole, 0.5 = half, 0.25 = quarter, etc. |
| `dotted` | `(note_value: f64) -> f64` | Dotted note value (multiply by 1.5) |
| `triplet` | `(note_value: f64) -> f64` | Triplet note value (multiply by 2/3) |

### `audio/control.flow`

Audio Control Utilities  Control-rate smoothing and parameter utilities.

**Structs:** `ParamSmoother`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `param_smoother_new` | `(initial: f32, time_ms: f32, rate: SampleRate) -> ParamSmoother` | - |
| `param_smoother_set_target` | `(p: ParamSmoother, target: f32) -> ParamSmoother` | - |
| `param_smoother_tick` | `(p: ParamSmoother) -> ParamSmoother` | - |
| `param_smoother_value` | `(p: ParamSmoother) -> f32` | - |

### `audio/delay.flow`

Audio Delay Module  Delay lines and time-based effects.

**Structs:** `DelayState`, `PingPongState`, `AllpassDelay`, `CombFilter`, `ModDelay`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `delay_new` | `(max_time: Seconds, rate: SampleRate) -> DelayState` | Create a delay with given time |
| `delay_set_time` | `(d: DelayState, time: Seconds, rate: SampleRate) -> DelayState` | Set delay time |
| `delay_set_feedback` | `(d: DelayState, fb: f32) -> DelayState` | Set feedback amount |
| `delay_set_mix` | `(d: DelayState, mix: f32) -> DelayState` | Set wet/dry mix |
| `delay_advance` | `(d: DelayState) -> DelayState` | Advance write position (call after writing sample) |
| `delay_read_pos` | `(d: DelayState) -> i64` | Calculate read position |
| `pingpong_new` | `(time: Seconds, rate: SampleRate) -> PingPongState` | Create ping-pong delay |
| `pingpong_set_feedback` | `(pp: PingPongState, fb: f32) -> PingPongState` | Set cross-feedback |
| `lerp` | `(a: f32, b: f32, t: f32) -> f32` | Linear interpolation between two samples |
| `cubic_interp` | `(y0: f32, y1: f32, y2: f32, y3: f32, t: f32) -> f32` | Cubic interpolation (Hermite) for smoother modulated delays |
| `allpass_delay_new` | `(time_ms: f32, coeff: f32, rate: SampleRate) -> AllpassDelay` | Create allpass delay |
| `allpass_delay_advance` | `(a: AllpassDelay) -> AllpassDelay` | Advance position |
| `comb_new` | `(time_ms: f32, feedback: f32, damping: f32, rate: SampleRate) -> CombFilter` | Create comb filter |
| `comb_advance` | `(c: CombFilter) -> CombFilter` | Advance position |
| `mod_delay_new` | `(base_time: Seconds, mod_depth_ms: f32, mod_rate: f32, rate: SampleRate) -> ModDelay` | Create modulated delay (chorus-like) |
| `mod_delay_tick` | `(m: ModDelay) -> ModDelay` | Advance modulation phase |
| `mod_delay_current_samples` | `(m: ModDelay) -> f32` | Get current delay time in samples (modulated) |
| `mod_delay_set_rate` | `(m: ModDelay, rate_hz: f32, sample_rate: SampleRate) -> ModDelay` | Set modulation rate |
| `mod_delay_set_depth` | `(m: ModDelay, depth_ms: f32, rate: SampleRate) -> ModDelay` | Set modulation depth |

### `audio/delay_line.flow`

Delay Line (F32) with Real Buffer Storage  Uses AudioBufferF32 for a real ring buffer implementation.

**Structs:** `DelayLineF32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `delay_line_empty` | `() -> DelayLineF32` | - |
| `delay_line_new` | `(max_ms: f32, rate: SampleRate) -> DelayLineF32` | - |
| `delay_line_set_time` | `(d: DelayLineF32, time_ms: f32, rate: SampleRate) -> DelayLineF32` | - |
| `delay_line_set_feedback` | `(d: DelayLineF32, fb: f32) -> DelayLineF32` | - |
| `delay_line_set_mix` | `(d: DelayLineF32, mix: f32) -> DelayLineF32` | - |
| `delay_line_tick` | `(d: DelayLineF32, input: f32) -> DelayLineF32` | - |
| `delay_line_output` | `(d: DelayLineF32) -> f32` | - |
| `delay_line_reset` | `(d: DelayLineF32) -> DelayLineF32` | - |

### `audio/effects.flow`

Audio Effects Module - Common Effects Processors  Ready-to-use effects: reverb, delay, distortion, chorus, etc.

**Structs:** `Delay`, `Distortion`, `Chorus`, `Compressor`, `Bitcrusher`, `CombFilter`, `AllpassFilter`, `Reverb`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `delay_new` | `(time_samples: i32, feedback: f32, mix: f32) -> Delay` | Create a delay with time in samples (assumes 44.1kHz; use delay_new_at_rate for other sample rates) |
| `delay_new_at_rate` | `(time_samples: i32, feedback: f32, mix: f32, rate: SampleRate) -> Delay` | Create a delay with time in samples at a specific sample rate |
| `delay_quarter_note` | `(clock: Clock) -> Delay` | Create a delay synced to clock (quarter note) |
| `delay_eighth_note` | `(clock: Clock) -> Delay` | Create a delay synced to clock (eighth note) |
| `delay_dotted_eighth` | `(clock: Clock) -> Delay` | Create a delay synced to clock (dotted eighth - classic dub delay) |
| `delay_process` | `(delay: Delay, input: f32) -> f32` | Process one sample through delay Note: this returns only the output sample (matching the historical API); use delay_tick if you need the updated Delay state for the next call. |
| `delay_tick` | `(delay: Delay, input: f32) -> Delay` | Process one sample through delay, returning the updated Delay state (threading this back in on the next call gives a real running delay line). |
| `delay_output` | `(delay: Delay) -> f32` | Get the last output sample from a Delay (after delay_tick) |
| `distortion_new` | `(drive: f32, tone: f32, mix: f32) -> Distortion` | - |
| `distortion_light` | `() -> Distortion` | Presets |
| `distortion_medium` | `() -> Distortion` | - |
| `distortion_heavy` | `() -> Distortion` | - |
| `distortion_fuzz` | `() -> Distortion` | - |
| `distortion_process` | `(dist: Distortion, input: f32) -> f32` | Process one sample |
| `chorus_new` | `(rate: f32, depth: f32, mix: f32) -> Chorus` | - |
| `chorus_subtle` | `() -> Chorus` | Presets |
| `chorus_medium` | `() -> Chorus` | - |
| `chorus_wide` | `() -> Chorus` | - |
| `chorus_process` | `(chorus: Chorus, input: f32) -> f32` | Process one sample (simplified - would need LFO from oscillators) Note: this returns only the output sample (matching the historical API); use chorus_tick if you need the updated Chorus state for the next call. |
| `chorus_tick` | `(chorus: Chorus, input: f32) -> Chorus` | Process one sample through the chorus, returning the updated Chorus state |
| `compressor_new` | `(threshold: f32, ratio: f32, attack: f32, release: f32) -> Compressor` | - |
| `compressor_gentle` | `() -> Compressor` | Presets |
| `compressor_medium` | `() -> Compressor` | - |
| `compressor_hard` | `() -> Compressor` | - |
| `limiter` | `() -> Compressor` | - |
| `compressor_process` | `(comp: Compressor, input: f32) -> f32` | Process one sample (simplified envelope follower) |
| `bitcrusher_new` | `(bits: i32, sample_rate_div: i32) -> Bitcrusher` | - |
| `bitcrusher_lofi` | `() -> Bitcrusher` | Presets |
| `bitcrusher_telephone` | `() -> Bitcrusher` | - |
| `bitcrusher_crushed` | `() -> Bitcrusher` | - |
| `bitcrusher_process` | `(crusher: Bitcrusher, input: f32) -> f32` | Process one sample |
| `comb_new` | `(delay_ms: f32, sr: SampleRate) -> CombFilter` | - |
| `comb_tick` | `(comb: CombFilter, input: f32) -> CombFilter` | - |
| `allpass_new` | `(delay_ms: f32, sr: SampleRate) -> AllpassFilter` | - |
| `allpass_tick` | `(allpass: AllpassFilter, input: f32) -> AllpassFilter` | - |
| `reverb_new` | `(room_size: f32, damping: f32, mix: f32) -> Reverb` | - |
| `reverb_small_room` | `() -> Reverb` | Presets |
| `reverb_medium_hall` | `() -> Reverb` | - |
| `reverb_large_hall` | `() -> Reverb` | - |
| `reverb_plate` | `() -> Reverb` | - |
| `reverb_tick` | `(rev: Reverb, input: f32) -> Reverb` | Process one sample, updating the Reverb state and returning the updated Reverb struct |
| `reverb_process` | `(rev: Reverb, input: f32) -> f32` | Process one sample (simplified - full reverb needs comb filters) Note: To use the true stateful comb/allpass reverb, use reverb_tick instead. |

### `audio/envelopes.flow`

Audio Envelopes Module  Envelope generators for amplitude, filter, and modulation control.

**Structs:** `EnvStage`, `ADSR`, `AR`, `Ramp`, `ExpDecay`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `stage_idle` | `() -> EnvStage` | - |
| `stage_attack` | `() -> EnvStage` | - |
| `stage_decay` | `() -> EnvStage` | - |
| `stage_sustain` | `() -> EnvStage` | - |
| `stage_release` | `() -> EnvStage` | - |
| `adsr_new` | `(attack: Seconds, decay: Seconds, sustain: f32, release: Seconds, rate: SampleRate) -> ADSR` | Create ADSR from time values |
| `adsr_new_ms` | `(attack_ms: f32, decay_ms: f32, sustain: f32, release_ms: f32, rate: SampleRate) -> ADSR` | Create ADSR with millisecond times (convenience) |
| `adsr_gate_on` | `(e: ADSR) -> ADSR` | Trigger envelope (gate on) |
| `adsr_gate_off` | `(e: ADSR) -> ADSR` | Release envelope (gate off) |
| `adsr_tick` | `(e: ADSR) -> ADSR` | Advance envelope by one sample |
| `adsr_value` | `(e: ADSR) -> f32` | Get current envelope value |
| `adsr_is_active` | `(e: ADSR) -> bool` | Check if envelope is active (not idle) |
| `adsr_is_idle` | `(e: ADSR) -> bool` | Check if envelope has finished |
| `adsr_reset` | `(e: ADSR) -> ADSR` | Reset envelope to idle state |
| `ar_new` | `(attack: Seconds, release: Seconds, rate: SampleRate) -> AR` | Create AR envelope |
| `ar_trigger` | `(e: AR) -> AR` | Trigger the envelope |
| `ar_tick` | `(e: AR) -> AR` | Advance by one sample |
| `ar_value` | `(e: AR) -> f32` | Get current value |
| `ar_is_active` | `(e: AR) -> bool` | Check if active |
| `ramp_new` | `(start_val: f32, end_val: f32, duration: Seconds, rate: SampleRate) -> Ramp` | Create a ramp |
| `ramp_start` | `(r: Ramp) -> Ramp` | Start the ramp |
| `ramp_set_target` | `(r: Ramp, target: f32, duration: Seconds, rate: SampleRate) -> Ramp` | Set new target (for smooth parameter changes) |
| `ramp_tick` | `(r: Ramp) -> Ramp` | Advance by one sample |
| `ramp_value` | `(r: Ramp) -> f32` | Get current value |
| `exp_decay_new` | `(time_constant_ms: f32, rate: SampleRate) -> ExpDecay` | Create exponential decay from time constant |
| `exp_decay_trigger` | `(e: ExpDecay) -> ExpDecay` | Trigger decay (start from 1.0) |
| `exp_decay_tick` | `(e: ExpDecay) -> ExpDecay` | Advance by one sample |
| `exp_decay_value` | `(e: ExpDecay) -> f32` | Get current value |

### `audio/filters.flow`

Audio Filters Module  Digital filters for audio processing.

**Structs:** `OnePole`, `DCBlocker`, `Biquad`, `SVF`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `onepole_lowpass` | `(cutoff_hz: f32, rate: SampleRate) -> OnePole` | Create a one-pole lowpass from cutoff frequency |
| `onepole_smooth` | `(time_ms: f32, rate: SampleRate) -> OnePole` | Create a one-pole from smoothing time in milliseconds |
| `onepole_tick` | `(f: OnePole, input: f32) -> OnePole` | Process one sample through the filter |
| `onepole_output` | `(f: OnePole) -> f32` | Get the current output value |
| `onepole_reset` | `(f: OnePole) -> OnePole` | Reset filter state to zero |
| `onepole_set_state` | `(f: OnePole, value: f32) -> OnePole` | Set filter state directly (for initialization) |
| `dcblocker_new` | `(rate: SampleRate) -> DCBlocker` | Create DC blocker (default: ~10Hz cutoff at 44.1kHz) |
| `dcblocker_tick` | `(dc: DCBlocker, input: f32) -> DCBlocker` | Process one sample |
| `dcblocker_output` | `(dc: DCBlocker) -> f32` | Get output |
| `biquad_bypass` | `() -> Biquad` | Create a bypass biquad (passes signal unchanged) |
| `biquad_lowpass` | `(cutoff: f32, q: f32, rate: SampleRate) -> Biquad` | Lowpass filter cutoff: frequency in Hz q: resonance (0.707 = Butterworth, no resonance) |
| `biquad_highpass` | `(cutoff: f32, q: f32, rate: SampleRate) -> Biquad` | Highpass filter |
| `biquad_bandpass` | `(center: f32, q: f32, rate: SampleRate) -> Biquad` | Bandpass filter (constant 0dB peak gain) |
| `biquad_notch` | `(center: f32, q: f32, rate: SampleRate) -> Biquad` | Notch filter (band-reject) |
| `biquad_allpass` | `(center: f32, q: f32, rate: SampleRate) -> Biquad` | All-pass filter (phase shift, no amplitude change) |
| `biquad_tick` | `(f: Biquad, input: f32) -> Biquad` | Process one sample through biquad (Direct Form II Transposed) |
| `biquad_output` | `(f: Biquad) -> f32` | Get the output from last tick (stored in z1 calculation) Note: The actual output should be stored; this is a simplified version |
| `biquad_process` | `(f: Biquad, input: f32) -> f32` | Process and return output in one call (convenience) |
| `biquad_reset` | `(f: Biquad) -> Biquad` | Reset filter state |
| `biquad_set_cutoff` | `(f: Biquad, cutoff: f32, q: f32, rate: SampleRate) -> Biquad` | Update cutoff frequency (recalculates coefficients for lowpass) |
| `svf_new` | `(cutoff: f32, q: f32, rate: SampleRate) -> SVF` | Create SVF from cutoff and Q |
| `svf_tick_lowpass` | `(f: SVF, input: f32) -> SVF` | Process one sample, returns lowpass output |
| `svf_lowpass` | `(f: SVF) -> f32` | Get lowpass output |
| `svf_highpass` | `(f: SVF, input: f32) -> f32` | Get highpass output |
| `svf_bandpass` | `(f: SVF) -> f32` | Get bandpass output |
| `svf_reset` | `(f: SVF) -> SVF` | Reset SVF state |

### `audio/gpu.flow`

Audio GPU Acceleration (Scaffold)  This module defines a simple backend switch to allow CPU/GPU paths.

**Structs:** `AudioComputeBackend`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `audio_backend_cpu` | `() -> AudioComputeBackend` | - |
| `audio_backend_gpu` | `() -> AudioComputeBackend` | - |
| `audio_backend_is_gpu` | `(b: AudioComputeBackend) -> bool` | - |
| `audio_backend_gpu_available` | `() -> bool` | - |
| `audio_gain_block` | `(b: AudioComputeBackend, buf: AudioBufferF32, gain: f32) -> void` | Gain processing on interleaved buffer |
| `audio_convolution_block` | `(b: AudioComputeBackend, input: AudioBufferF32, impulse: AudioBufferF32) -> void` | Convolution stub (CPU fallback) |
| `audio_fft_block` | `(b: AudioComputeBackend, buf: AudioBufferF32) -> void` | FFT stub (CPU fallback) |

### `audio/graph.flow`

Audio Graph Helpers (High-Level)  Simple, pragmatic effect chains for real-time routing.

**Structs:** `EffectChain`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `effect_chain_new` | `(rate: SampleRate) -> EffectChain` | - |
| `effect_chain_set_gain_db` | `(c: EffectChain, db: f32) -> EffectChain` | - |
| `effect_chain_set_pan` | `(c: EffectChain, pan: f32) -> EffectChain` | - |
| `effect_chain_enable_lowpass` | `(c: EffectChain, cutoff: f32, q: f32, rate: SampleRate) -> EffectChain` | - |
| `effect_chain_enable_delay` | `(c: EffectChain, time_ms: f32, feedback: f32, mix: f32, rate: SampleRate) -> EffectChain` | - |
| `effect_chain_update` | `(c: EffectChain, gain_db: f32, pan: f32, enable_lowpass: bool, cutoff: f32, enable_delay: bool, delay_ms: f32, feedback: f32, mix: f32) -> EffectChain` | - |
| `effect_chain_tick` | `(c: EffectChain, input: Frame) -> EffectChain` | - |
| `effect_chain_output` | `(c: EffectChain) -> Frame` | - |
| `effect_chain_process_interleaved` | `(c: EffectChain, buf: AudioBufferF32) -> EffectChain` | - |
| `effect_chain_process_interleaved_frames` | `(c: EffectChain, buf: AudioBufferF32, frames: i32) -> EffectChain` | - |

### `audio/graph_bus.flow`

Audio Graph with Buses (Parallel Routing)  Fixed-size buses and nodes for predictable real-time performance.

**Structs:** `AudioBus`, `BusNode`, `BusGraph`

**Constants:**

- `BUS_NODE_NONE: i32`
- `BUS_NODE_GAIN: i32`
- `BUS_NODE_LOWPASS: i32`
- `BUS_NODE_DELAY: i32`
- `BUS_NODE_PAN: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `bus_node_default` | `() -> BusNode` | - |
| `bus_graph_init` | `(rate: SampleRate, buses: array<AudioBus, 8>, nodes: array<BusNode, 64>, scratch: AudioBufferF32) -> BusGraph` | - |
| `bus_graph_free` | `(g: BusGraph) -> void` | - |
| `bus_graph_add_gain` | `(g: BusGraph, input_bus: i32, output_bus: i32, gain_db: f32) -> BusGraph` | - |
| `bus_graph_add_lowpass` | `(g: BusGraph, input_bus: i32, output_bus: i32, cutoff: f32, q: f32) -> BusGraph` | - |
| `bus_graph_add_delay` | `(g: BusGraph, input_bus: i32, output_bus: i32, delay_ms: f32, feedback: f32, mix: f32) -> BusGraph` | - |
| `bus_graph_add_pan` | `(g: BusGraph, input_bus: i32, output_bus: i32, pan: f32) -> BusGraph` | - |
| `bus_graph_clear_buses` | `(g: BusGraph) -> void` | - |
| `bus_graph_process` | `(g: BusGraph, frames: i32) -> BusGraph` | - |

### `audio/graph_scheduler.flow`

Audio Graph Scheduler  Fixed-size node graph with per-node state and block processing.

**Structs:** `AudioNode`, `AudioGraph`

**Constants:**

- `AUDIO_NODE_NONE: i32`
- `AUDIO_NODE_GAIN: i32`
- `AUDIO_NODE_LOWPASS: i32`
- `AUDIO_NODE_DELAY: i32`
- `AUDIO_NODE_PAN: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `audio_node_default` | `() -> AudioNode` | - |
| `audio_graph_init` | `(rate: SampleRate, nodes: array<AudioNode, 32>) -> AudioGraph` | - |
| `audio_graph_add_gain` | `(g: AudioGraph, gain_db: f32) -> AudioGraph` | - |
| `audio_graph_add_lowpass` | `(g: AudioGraph, cutoff: f32, q: f32) -> AudioGraph` | - |
| `audio_graph_add_delay` | `(g: AudioGraph, delay_ms: f32, feedback: f32, mix: f32) -> AudioGraph` | - |
| `audio_graph_add_pan` | `(g: AudioGraph, pan: f32) -> AudioGraph` | - |
| `audio_graph_process_interleaved` | `(g: AudioGraph, buf: AudioBufferF32, frames: i32) -> AudioGraph` | - |

### `audio/io.flow`

Audio I/O Module (Real-Time)  Cross-platform audio I/O facade. The backend is Flow on macOS

**Structs:** `AudioDeviceConfig`, `AudioDevice`

**Constants:**

- `AUDIO_OK: i32`
- `AUDIO_ERR: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `audio_device_config` | `(sample_rate: i32, channels: i32, frames_per_buffer: i32, enable_input: bool, enable_output: bool) -> AudioDeviceConfig` | - |
| `audio_device_ok` | `(dev: AudioDevice) -> bool` | - |
| `audio_device_open` | `(config: AudioDeviceConfig) -> AudioDevice` | - |
| `audio_device_start` | `(dev: AudioDevice) -> i32` | - |
| `audio_device_stop` | `(dev: AudioDevice) -> i32` | - |
| `audio_device_close` | `(dev: AudioDevice) -> void` | - |
| `audio_read_f32` | `(dev: AudioDevice, out: ptr<f32>, frames: i32) -> i32` | Read interleaved f32 frames into out buffer. Returns frames read. |
| `audio_write_f32` | `(dev: AudioDevice, input: ptr<f32>, frames: i32) -> i32` | Write interleaved f32 frames from input buffer. Returns frames written. |
| `audio_available_read` | `(dev: AudioDevice) -> i32` | - |
| `audio_available_write` | `(dev: AudioDevice) -> i32` | - |
| `audio_last_error` | `(dev: AudioDevice) -> string` | - |
| `audio_probe_devices` | `() -> string` | - |
| `audio_device_has_input` | `(dev: AudioDevice) -> bool` | - |
| `audio_device_has_output` | `(dev: AudioDevice) -> bool` | - |

### `audio/lattice_allpass.flow`

Many-pole lattice all-pass: Schur reflections, fast per-sample modulation Import: import "stdlib/audio/lattice_allpass.flow"

**Structs:** `LatticeAllpass`, `LatticeAllpassDesign`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `lattice_allpass_design_from_poles` | `( poles: ptr<f64>, pole_count: i32, a_buf: ptr<f64>, ctrl_buf: ptr<f64>, apow_buf: ptr<f64>, blk_buf: ptr<f64>, na_buf: ptr<f64> ) -> LatticeAllpassDesign` | - |
| `lattice_allpass_new` | `( design: LatticeAllpassDesign, mod_depth: f32, mod_rate_hz: f32 ) -> LatticeAllpass` | - |
| `lattice_allpass_modulate` | `(ap: LatticeAllpass, rate: SampleRate) -> LatticeAllpass` | Retune reflections from GA/WFC-style modulation signal (per-pole phase offsets). |
| `lattice_allpass_tick` | `(ap: LatticeAllpass, input: f32) -> LatticeAllpass` | Cascade all-pass sections H_i(z)=(k_i+z^{-1})/(1+k_i z^{-1}); g[2i]=x_prev, g[2i+1]=y_prev. |
| `lattice_allpass_output` | `(ap: LatticeAllpass) -> f32` | - |
| `lattice_allpass_reset` | `(ap: LatticeAllpass) -> LatticeAllpass` | - |
| `lattice_allpass_block_energy` | `(samples: ptr<f32>, count: i32) -> f32` | Energy metric for all-pass verification (should stay near input RMS). |

### `audio/livecode.flow`

Livecode Module - Ultra-Easy Audio Programming  THE EASIEST WAY TO MAKE SOUND IN ANY PROGRAMMING LANGUAGE.

**Structs:** `LiveContext`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `live_context_new` | `() -> LiveContext` | - |
| `live_context_44k_120bpm` | `() -> LiveContext` | - |
| `bass` | `(note: i32) -> f32` | Play a bass note |
| `lead` | `(note: i32) -> f32` | Play a lead note |
| `pad` | `(note: i32) -> f32` | Play a pad note |
| `pluck` | `(note: i32) -> f32` | Play a pluck note |
| `organ` | `(note: i32) -> f32` | Play an organ note |
| `kick` | `() -> f32` | Kick drum (808-style) |
| `snare` | `() -> f32` | Snare drum |
| `hat` | `() -> f32` | Hi-hat (closed) |
| `hat_open` | `() -> f32` | Hi-hat (open) |
| `clap` | `() -> f32` | Clap |
| `kick_on_beat` | `(clock: Clock, pos: i64) -> bool` | Is kick happening on this beat? |
| `snare_on_backbeat` | `(clock: Clock, pos: i64) -> bool` | Is snare happening on backbeat? (beats 2 and 4 in 4/4) |
| `hat_on_eighth` | `(clock: Clock, pos: i64) -> bool` | Is hi-hat happening on eighth notes? |
| `hat_on_sixteenth` | `(clock: Clock, pos: i64) -> bool` | Is hi-hat happening on sixteenth notes? |
| `pattern_4` | `(notes: array<i32, 4>, clock: Clock, pos: i64) -> f32` | Play a repeating pattern of notes |
| `pattern_8` | `(notes: array<i32, 8>, clock: Clock, pos: i64) -> f32` | Play a repeating 8-step pattern |
| `chord_progression` | `(chords: array<array<i32, 3>, 4>, clock: Clock, pos: i64) -> f32` | Play a chord progression (changes every bar) |
| `euclidean_hit` | `(k: i32, n: i32, step_val: i32) -> bool` | Generate a euclidean rhythm pattern (k hits in n steps) Example: euclidean_hit(3, 8, step) gives [x . . x . . x .] |
| `euclidean_pattern` | `(k: i32, n: i32, clock: Clock, pos: i64) -> f32` | Play euclidean rhythm with instrument |
| `scale_note` | `(root: i32, scale_type: i32, degree: i32) -> i32` | Play a note from a scale by degree (0-6) |
| `with_delay` | `(input: f32, clock: Clock) -> f32` | Add delay to a signal |
| `with_distortion` | `(input: f32, amount: f32) -> f32` | Add distortion to a signal |
| `with_reverb` | `(input: f32, size: f32) -> f32` | Add reverb to a signal |
| `with_bitcrush` | `(input: f32, bits: i32) -> f32` | Add bitcrushing to a signal |
| `house_beat` | `(clock: Clock, pos: i64) -> f32` | 4-on-the-floor house beat |
| `bass_pattern_simple` | `(root: i32, clock: Clock, pos: i64) -> f32` | Basic bassline (root note pattern) |
| `arpeggio` | `(chord: array<i32, 3>, clock: Clock, pos: i64) -> f32` | Arpeggio pattern |
| `master_out` | `(input: f32) -> f32` | Clip and normalize output |
| `master_out_stereo` | `(left: f32, right: f32) -> Frame` | Stereo output |

### `audio/notation.flow`

Musical Notation Module - Load Music from Files  Simple text-based notation for livecoding:

**Effects:** `Notation`

**Structs:** `MusicNote`, `NotationReader`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `parse_note_name` | `(name: string) -> i32` | Parse note name to MIDI number (e.g., "C4" -> 60) Returns -1 for rests or invalid input |
| `parse_note_simple` | `(note_str: string, duration: i32) -> MusicNote` | Helper: Parse a single note/duration pair Format: "C4/4" means C4 for 4 sixteenth notes (quarter note) |
| `notation_reader_new` | `() -> NotationReader` | - |
| `notation_add` | `(reader: ptr<NotationReader>, midi: i32, duration: i32) -> bool` | Append one note. Returns false when the reader is full. This is how you build a sequence today. The text-file parser below is not implemented; it returns a fixed tune whatever path you give it, and the comment there says so. |
| `notation_add_rest` | `(reader: ptr<NotationReader>, duration: i32) -> bool` | Append a rest. A MIDI number below 0 means silence; players are expected to check for it. |
| `note_is_rest` | `(n: MusicNote) -> bool` | - |
| `notation_clear` | `(reader: ptr<NotationReader>) -> void` | - |
| `notation_total_sixteenths` | `(reader: ptr<NotationReader>) -> i32` | Total length of the sequence in sixteenth notes. |
| `notation_load_file` | `(reader: ptr<NotationReader>, path: string) -> bool` | NOT A PARSER. This ignores `path` entirely and loads a fixed tune, so that the players in examples/audio have something to read while the text format above is still unimplemented. Use notation_add to build a real sequence. |
| `load_file` | `(reader: ptr<NotationReader>, path: string) -> bool` | - |
| `get_note_count` | `(reader: ptr<NotationReader>) -> i32` | - |
| `get_note` | `(reader: ptr<NotationReader>, idx: i32) -> MusicNote` | - |
| `parse_line` | `(reader: ptr<NotationReader>, line: string) -> bool` | - |
| `load_notation` | `(path: string) -> NotationReader` | Create a notation reader and load a file |
| `note_name_to_midi` | `(note: i32, octave: i32) -> i32` | Convert note name to MIDI (manual mapping for now) |
| `note_from_name` | `(name: i32, octave: i32, duration: i32) -> MusicNote` | Quick note constructors |

### `audio/oscillators.flow`

Audio Oscillators Module  Phase-based oscillators and waveshaping functions.

**Structs:** `Phasor`, `NoiseState`, `LFO`

**Constants:**

- `TWO_PI: f64`
- `PI: f64`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `phasor_new` | `(freq: f64, rate: SampleRate) -> Phasor` | Create a phasor for a given frequency and sample rate |
| `phasor_new_with_phase` | `(freq: f64, rate: SampleRate, initial_phase: f64) -> Phasor` | Create a phasor with initial phase |
| `phasor_tick` | `(p: Phasor) -> Phasor` | Advance the phasor by one sample (returns new state) |
| `phasor_value` | `(p: Phasor) -> f64` | Get current phase value [0.0, 1.0) |
| `phasor_set_freq` | `(p: Phasor, freq: f64, rate: SampleRate) -> Phasor` | Set frequency (returns new phasor with updated increment) |
| `phasor_reset` | `(p: Phasor) -> Phasor` | Reset phase to zero |
| `phasor_sync` | `(p: Phasor, target_phase: f64) -> Phasor` | Sync to another phasor's phase |
| `sine` | `(phase: f64) -> f32` | Sine wave: sin(2π * phase) Uses libm sinf. The previous 7th-order Taylor series was off by 7.5% at the ends of the cycle (sin(π) came out as -0.075 instead of 0), which is roughly -25 dB of harmonic distortion on every sine in the library. |
| `saw` | `(phase: f64) -> f32` | Saw wave: 2 * phase - 1 (naive, has aliasing at high frequencies) |
| `saw_reverse` | `(phase: f64) -> f32` | Reverse saw (ramp down) |
| `square` | `(phase: f64) -> f32` | Square wave: phase < 0.5 ? 1.0 : -1.0 (naive, has aliasing) |
| `pulse` | `(phase: f64, width: f64) -> f32` | Pulse wave with variable width [0.0, 1.0] |
| `triangle` | `(phase: f64) -> f32` | Triangle wave: 4 * \|phase - 0.5\| - 1 |
| `saw_blep` | `(phase: f64, increment: f64) -> f32` | Band-limited saw using PolyBLEP |
| `square_blep` | `(phase: f64, increment: f64) -> f32` | Band-limited square using PolyBLEP |
| `noise_new` | `(seed: i64) -> NoiseState` | Create noise generator with seed |
| `noise_tick` | `(n: NoiseState) -> NoiseState` | Generate next random sample and update state. The modulus is a mask rather than a sign flip. Without it the seed grows without bound (the state is i64, so the multiply just keeps getting bigger) and noise_value returns numbers in the billions rather than in [-1, 1). Any |
| `noise_value` | `(n: NoiseState) -> f32` | Current noise value in [-1.0, 1.0). |
| `white_noise` | `(n: NoiseState) -> f32` | The value of the current state. This does not advance the generator: the state is a value, so the caller has to hold the result of noise_tick. n = noise_tick(n) let x: f32 = white_noise(n) |
| `lfo_new` | `(rate_hz: f64, sample_rate: SampleRate, depth: f32) -> LFO` | Create an LFO |
| `lfo_tick` | `(l: LFO) -> LFO` | Tick the LFO |
| `lfo_sine` | `(l: LFO) -> f32` | Get sine LFO value (bipolar: -depth to +depth) |
| `lfo_triangle` | `(l: LFO) -> f32` | Get triangle LFO value |
| `lfo_unipolar` | `(l: LFO) -> f32` | Get unipolar LFO value [0, depth] |

### `audio/processor.flow`

Audio Processor Module  Trait-based interface for audio processing components.

**Structs:** `GainProcessor`, `HardClipper`, `SoftClipper`, `DCOffset`, `StereoWidth`, `StereoPan`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gain_processor_new` | `(gain_db: f32) -> GainProcessor` | - |
| `gain_processor_set_db` | `(g: GainProcessor, db: f32) -> GainProcessor` | Set gain in dB |
| `gain_processor_set_linear` | `(g: GainProcessor, linear: f32) -> GainProcessor` | Set gain as linear multiplier |
| `hard_clipper_new` | `(threshold: f32) -> HardClipper` | - |
| `soft_clipper_new` | `(drive: f32) -> SoftClipper` | - |
| `dc_offset_new` | `(offset: f32) -> DCOffset` | - |
| `stereo_width_new` | `(width: f32) -> StereoWidth` | - |
| `stereo_pan_new` | `(pan: f32) -> StereoPan` | - |
| `process_with_gain_clip` | `(sample: f32, gain: f32, threshold: f32) -> f32` | Process a mono sample through gain and clip |
| `crossfade` | `(a: f32, b: f32, mix: f32) -> f32` | Mix two signals with crossfade (0.0 = all A, 1.0 = all B) |
| `crossfade_equal_power` | `(a: f32, b: f32, mix: f32) -> f32` | Equal power crossfade (smoother for audio) |

### `audio/safety.flow`

Audio Safety Module  The master chain every Flow audio example runs through before a sample

**Structs:** `TruePeak`, `Limiter`, `SafetyConfig`, `SafetyChain`

**Constants:**

- `SAFETY_LOOKAHEAD_MAX: i32`
- `SAFETY_DEFAULT_CEILING_DB: f32`
- `SAFETY_DEFAULT_LOOKAHEAD_MS: f32`
- `SAFETY_DEFAULT_FADE_MS: f32`
- `SAFETY_DEFAULT_RELEASE_FAST_MS: f32`
- `SAFETY_DEFAULT_RELEASE_SLOW_MS: f32`
- `SAFETY_DEFAULT_HOLD_MS: f32`
- `SAFETY_MAX_SECONDS: f32`
- `SAFETY_DENORMAL: f32`
- `SAFETY_INF: f32`
- `FEEDBACK_HARD_LIMIT: f32`
- `FEEDBACK_SOFT_MAX: f32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `sample_is_bad` | `(x: f32) -> bool` | - |
| `flush_denormal` | `(x: f32) -> f32` | - |
| `true_peak_new` | `() -> TruePeak` | - |
| `true_peak_push` | `(d: ptr<TruePeak>, l: f32, r: f32) -> f32` | - |
| `true_peak_reset` | `(d: ptr<TruePeak>) -> void` | - |
| `limiter_new` | `(ceiling_db: f32, lookahead_ms: f32, release_fast_ms: f32, release_slow_ms: f32, hold_ms: f32, rate: SampleRate) -> Limiter` | - |
| `limiter_reset` | `(l: ptr<Limiter>) -> void` | - |
| `limiter_set_ceiling_db` | `(l: ptr<Limiter>, ceiling_db: f32) -> void` | - |
| `limiter_step` | `(l: ptr<Limiter>, in_l: f32, in_r: f32, out_l: ptr<f32>, out_r: ptr<f32>) -> f32` | - |
| `limiter_gain` | `(l: ptr<Limiter>) -> f32` | - |
| `limiter_gain_reduction_db` | `(l: ptr<Limiter>) -> f32` | - |
| `limiter_max_gain_reduction_db` | `(l: ptr<Limiter>) -> f32` | - |
| `limiter_latency_samples` | `(l: ptr<Limiter>) -> i32` | - |
| `feedback_is_safe` | `(k: f32) -> bool` | A delay or reverb whose feedback coefficient reaches 1.0 never decays; past 1.0 it grows without bound. This is the single most common way a synth patch turns into a hazard, so it gets a guard rather than a comment. |
| `feedback_guard` | `(k: f32) -> f32` | Returns a coefficient that is safe to use. A magnitude at or above 1.0 is refused outright and becomes 0.0, because there is no sensible substitute for "make this louder forever". Between FEEDBACK_SOFT_MAX and 1.0 the value is clamped and the caller told. |
| `rt60_to_feedback` | `(rt60_seconds: f32, delay_seconds: f32) -> f32` | Feedback coefficient that decays 60 dB in `rt60_seconds`, for a loop whose round trip is `delay_seconds`. This is how you should ask for a tail: in time, rather than as a number between 0 and 1 that you guessed. |
| `feedback_to_rt60` | `(k: f32, delay_seconds: f32) -> f32` | The inverse: how long a given coefficient rings for. |
| `safety_config_default` | `() -> SafetyConfig` | - |
| `safety_config_ceiling` | `(cfg: SafetyConfig, ceiling_db: f32) -> SafetyConfig` | Deliberate ceiling override, for work that is going somewhere other than a stranger's headphones. Everything else stays default. |
| `safety_config_fades` | `(cfg: SafetyConfig, fade_in_ms: f32, fade_out_ms: f32) -> SafetyConfig` | - |
| `safety_new` | `(rate: SampleRate, seconds: f32) -> SafetyChain` | - |
| `safety_new_with` | `(rate: SampleRate, seconds: f32, cfg: SafetyConfig) -> SafetyChain` | - |
| `fade_gain` | `(t: f32) -> f32` | - |
| `safety_process_frame` | `(c: ptr<SafetyChain>, in_l: f32, in_r: f32) -> Frame` | - |
| `safety_process_block` | `(c: ptr<SafetyChain>, data: ptr<f32>, frames: i32) -> i32` | - |
| `safety_next_block` | `(c: ptr<SafetyChain>, max_block: i32) -> i32` | Frames left in the watchdog window, capped at `max_block`. Loop on this and the render is exactly as long as it said it would be. |
| `safety_reset` | `(c: ptr<SafetyChain>) -> void` | - |
| `safety_finished` | `(c: ptr<SafetyChain>) -> bool` | Chain readouts |
| `safety_total_frames` | `(c: ptr<SafetyChain>) -> i64` | - |
| `safety_frames_done` | `(c: ptr<SafetyChain>) -> i64` | - |
| `safety_duration_seconds` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_watchdog_hit` | `(c: ptr<SafetyChain>) -> bool` | - |
| `safety_ceiling_db` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_ceiling_linear` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_latency_samples` | `(c: ptr<SafetyChain>) -> i32` | - |
| `safety_peak_in` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_peak_in_db` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_true_peak_in` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_true_peak_in_db` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_peak_out` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_peak_out_db` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_true_peak_out` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_true_peak_out_db` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_rms_in` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_rms_in_db` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_rms_out` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_rms_out_db` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_gain_reduction_db` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_max_gain_reduction_db` | `(c: ptr<SafetyChain>) -> f32` | - |
| `safety_clamp_count` | `(c: ptr<SafetyChain>) -> i64` | - |
| `safety_nan_count` | `(c: ptr<SafetyChain>) -> i64` | - |
| `safety_muted` | `(c: ptr<SafetyChain>) -> bool` | - |
| `safety_ok` | `(c: ptr<SafetyChain>) -> bool` | True when the render came out clean: nothing over the ceiling, no NaN, and the hard clamp never had to save us. |
| `safety_report` | `(c: ptr<SafetyChain>) -> void` | - |

### `audio/scales.flow`

Music Theory Module - Scales, Chords, and Note Helpers  Makes music theory incredibly easy - easier than any other language.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `note_to_midi` | `(note_name: string) -> i32` | Convert note name to MIDI number "C4" = 60 (middle C), "A4" = 69 (concert A = 440Hz) Supports: C, C#, Db, D, D#, Eb, E, F, F#, Gb, G, G#, Ab, A, A#, Bb, B |
| `note_C` | `(octave: i32) -> i32` | Quick note constructors for common notes |
| `note_Cs` | `(octave: i32) -> i32` | - |
| `note_Db` | `(octave: i32) -> i32` | - |
| `note_D` | `(octave: i32) -> i32` | - |
| `note_Ds` | `(octave: i32) -> i32` | - |
| `note_Eb` | `(octave: i32) -> i32` | - |
| `note_E` | `(octave: i32) -> i32` | - |
| `note_F` | `(octave: i32) -> i32` | - |
| `note_Fs` | `(octave: i32) -> i32` | - |
| `note_Gb` | `(octave: i32) -> i32` | - |
| `note_G` | `(octave: i32) -> i32` | - |
| `note_Gs` | `(octave: i32) -> i32` | - |
| `note_Ab` | `(octave: i32) -> i32` | - |
| `note_A` | `(octave: i32) -> i32` | - |
| `note_As` | `(octave: i32) -> i32` | - |
| `note_Bb` | `(octave: i32) -> i32` | - |
| `note_B` | `(octave: i32) -> i32` | - |
| `C4` | `() -> i32` | Common note shortcuts |
| `A4` | `() -> i32` | - |
| `C3` | `() -> i32` | - |
| `C5` | `() -> i32` | - |
| `scale_major` | `(root: i32) -> array<i32, 7>` | Scale intervals (semitones from root) Major: W W H W W W H (2 2 1 2 2 2 1) |
| `scale_minor` | `(root: i32) -> array<i32, 7>` | Natural minor: W H W W H W W (2 1 2 2 1 2 2) |
| `scale_pentatonic_major` | `(root: i32) -> array<i32, 5>` | Pentatonic major: C D E G A (5 notes) |
| `scale_pentatonic_minor` | `(root: i32) -> array<i32, 5>` | Pentatonic minor: C Eb F G Bb (5 notes) |
| `scale_blues` | `(root: i32) -> array<i32, 6>` | Blues scale: C Eb F F# G Bb (6 notes) |
| `scale_chromatic` | `(root: i32) -> array<i32, 12>` | Chromatic scale (all 12 notes) |
| `scale_whole_tone` | `(root: i32) -> array<i32, 6>` | Whole tone scale: C D E F# G# A# (6 notes, all whole steps) |
| `scale_dorian` | `(root: i32) -> array<i32, 7>` | Dorian mode: D E F G A B C (minor with raised 6th) |
| `scale_phrygian` | `(root: i32) -> array<i32, 7>` | Phrygian mode: E F G A B C D (minor with lowered 2nd) |
| `scale_lydian` | `(root: i32) -> array<i32, 7>` | Lydian mode: F G A B C D E (major with raised 4th) |
| `scale_mixolydian` | `(root: i32) -> array<i32, 7>` | Mixolydian mode: G A B C D E F (major with lowered 7th) |
| `chord_major` | `(root: i32) -> array<i32, 3>` | Major triad: C E G (root, major 3rd, perfect 5th) |
| `chord_minor` | `(root: i32) -> array<i32, 3>` | Minor triad: C Eb G (root, minor 3rd, perfect 5th) |
| `chord_dim` | `(root: i32) -> array<i32, 3>` | Diminished triad: C Eb Gb |
| `chord_aug` | `(root: i32) -> array<i32, 3>` | Augmented triad: C E G# |
| `chord_maj7` | `(root: i32) -> array<i32, 4>` | Major 7th: C E G B |
| `chord_min7` | `(root: i32) -> array<i32, 4>` | Minor 7th: C Eb G Bb |
| `chord_dom7` | `(root: i32) -> array<i32, 4>` | Dominant 7th: C E G Bb |
| `chord_sus2` | `(root: i32) -> array<i32, 3>` | Suspended 2nd: C D G |
| `chord_sus4` | `(root: i32) -> array<i32, 3>` | Suspended 4th: C F G |
| `chord_power` | `(root: i32) -> array<i32, 2>` | Power chord (rock): C G (root + perfect 5th) |
| `midi_to_freq_accurate` | `(note: i32) -> f32` | Get frequency for a MIDI note (more accurate than stdlib/audio.flow version) |
| `freq` | `(midi_note: i32) -> f32` | Shorthand: get frequency from MIDI note |
| `progression_145` | `(root: i32) -> array<array<i32, 3>, 4>` | Common chord progression: I - IV - V - I (in major key) |
| `progression_pop` | `(root: i32) -> array<array<i32, 3>, 4>` | Pop progression: I - V - vi - IV (e.g., C - G - Am - F) |
| `progression_blues` | `(root: i32) -> array<array<i32, 3>, 4>` | Blues progression: I - IV - I - V (12-bar simplified) |
| `transpose` | `(note: i32, semitones: i32) -> i32` | Transpose a MIDI note by semitones |
| `octave_up` | `(note: i32) -> i32` | Octave shift |
| `octave_down` | `(note: i32) -> i32` | - |
| `chord_invert` | `(chord: array<i32, 3>) -> array<i32, 3>` | Invert a chord (move lowest note up an octave) |
| `is_in_scale` | `(note: i32, scale: array<i32, 7>) -> bool` | Check if note is in scale (basic check for 7-note scales) |

### `audio/simd.flow`

Audio SIMD Helpers  Portable loops live here; the always-linked Flow runtime module

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `audio_gain_interleaved_f32` | `(data: ptr<f32>, frames: i32, channels: i32, gain: f32) -> void` | Portable implementation (no external link required) |
| `audio_gain_interleaved_f32_fast` | `(data: ptr<f32>, frames: i32, channels: i32, gain: f32) -> void` | Optional fast path (lib/runtime/audio_simd.flow, always linked by flow run) |
| `audio_mix_interleaved_f32` | `(dst: ptr<f32>, src: ptr<f32>, frames: i32, channels: i32) -> void` | - |
| `audio_copy_interleaved_f32` | `(dst: ptr<f32>, src: ptr<f32>, frames: i32, channels: i32) -> void` | - |
| `audio_mix_interleaved_f32_fast` | `(dst: ptr<f32>, src: ptr<f32>, frames: i32, channels: i32) -> void` | - |
| `audio_copy_interleaved_f32_fast` | `(dst: ptr<f32>, src: ptr<f32>, frames: i32, channels: i32) -> void` | - |

### `audio/sink.flow`

Audio Sink: one output target, device or file  Every audio example writes through a sink instead of talking to the device

**Structs:** `AudioSink`

**Constants:**

- `SINK_DEVICE: i32`
- `SINK_WAV: i32`
- `SINK_SILENT: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `sink_open` | `(rate: i32, channels: i32, block: i32) -> AudioSink` | Open the sink the environment asks for. |
| `sink_write` | `(s: ptr<AudioSink>, data: ptr<f32>, frames: i32) -> i32` | Write interleaved f32 frames. Returns frames accepted. |
| `sink_close` | `(s: ptr<AudioSink>) -> i64` | - |
| `sink_mode` | `(s: ptr<AudioSink>) -> i32` | - |
| `sink_is_offline` | `(s: ptr<AudioSink>) -> bool` | - |
| `sink_frames` | `(s: ptr<AudioSink>) -> i64` | - |
| `sink_is_render` | `() -> bool` | True when this run wrote a WAV, so the example can read it back and check it. Survives sink_close, which is when the file is finished and readable. |
| `sink_render_path` | `() -> string` | Path of the WAV this run wrote. Empty string when nothing was written. |

### `audio/synth.flow`

Synth Presets Module - Ready-to-Use Instruments  Pre-configured synthesizers that sound good out of the box.

**Structs:** `Synth`, `ADSREnvelope`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `synth_bass` | `() -> Synth` | Deep bass synth - thick and powerful |
| `synth_lead` | `() -> Synth` | Lead synth - bright and cutting |
| `synth_pad` | `() -> Synth` | Pad synth - lush and atmospheric |
| `synth_pluck` | `() -> Synth` | Pluck synth - percussive and bright |
| `synth_organ` | `() -> Synth` | Organ synth - classic tone wheel sound |
| `synth_fm` | `() -> Synth` | FM synth - digital and metallic |
| `synth_sub` | `() -> Synth` | Sub bass - deep rumble |
| `synth_brass` | `() -> Synth` | Brass synth - punchy and bright |
| `synth_tick` | `(synth: Synth, freq: f32, gate: bool) -> f32` | Generate one sample from the synth |

### `audio/verify.flow`

Offline render verification: how CI listens to audio without a sound card.  Every audio example can render to a WAV instead of opening a device

**Structs:** `VerifyReport`, `VerifySpec`

**Constants:**

- `VERIFY_MAX_BINS: i32`
- `VERIFY_BLOCK: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `verify_bank_clear` | `() -> void` | Goertzel bank |
| `verify_bank_add` | `(hz: f64) -> i32` | Append one analysis frequency. Returns its bin index, or -1 when full. |
| `verify_bank_count` | `() -> i32` | - |
| `verify_bank_freq` | `(i: i32) -> f64` | - |
| `verify_bank_tone` | `(expect_hz: f64, rate_hz: f64) -> i32` | Bin 0 is `expect_hz`; the rest is a semitone ladder that avoids it. |
| `verify_bank_power` | `(i: i32) -> f64` | Goertzel magnitude squared for one bin. |
| `verify_report_bad` | `() -> VerifyReport` | - |
| `verify_wav` | `(path: string, edge_frames: i32) -> VerifyReport` | Stream the whole file once and measure everything. `edge_frames` is the head/tail window used for the fade check. Call verify_bank_tone first if a tone check is wanted; pass expect_hz <= 0 through verify_run to skip it. |
| `verify_spec` | `(seconds: f64, ceiling_db: f32, expect_hz: f64) -> VerifySpec` | The usual spec: 48 kHz stereo, the safety chain's own ceiling and fade length, duration matched to 10 ms. Pass expect_hz <= 0 for material with no single pitch. |
| `verify_spec_rate` | `(spec: VerifySpec, rate: i32, channels: i32) -> VerifySpec` | - |
| `verify_spec_tolerance` | `(spec: VerifySpec, tol_seconds: f64) -> VerifySpec` | - |
| `verify_spec_fade` | `(spec: VerifySpec, fade_ms: f64) -> VerifySpec` | Only needed when the example overrode the safety chain's fade length. |
| `verify_run` | `(path: string, spec: VerifySpec) -> bool` | Read the render back and check it against the spec. Prints one line per check and returns true only if every line passed. This is the call an example gates its exit code on. |

### `audio/wav.flow`

WAV File I/O  Offline render target for the audio examples: everything that can play to a

**Structs:** `WavInfo`

**Constants:**

- `WAV_SEEK_SET: i32`
- `WAV_SEEK_CUR: i32`
- `WAV_HEADER_BYTES: i64`
- `WAV_STAGE_FRAMES: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `wav_write_open` | `(path: string, rate: i32, channels: i32) -> bool` | Open a WAV file for writing. Returns false if the path cannot be created or another file is already open. |
| `wav_write_frames` | `(data: ptr<f32>, frames: i32) -> i32` | Append interleaved f32 frames. Returns frames written. |
| `wav_write_frame` | `(fr: Frame) -> i32` | Append one interleaved frame from a stereo Frame (channels must be 2). |
| `wav_write_close` | `() -> i64` | Patch the RIFF/data sizes and close. Returns frames written. |
| `wav_write_is_open` | `() -> bool` | - |
| `wav_write_frame_count` | `() -> i64` | - |
| `wav_info_bad` | `() -> WavInfo` | - |
| `wav_info_duration` | `(info: WavInfo) -> f64` | - |
| `wav_read_open` | `(path: string) -> WavInfo` | Open a WAV file for streaming reads: 8, 16, 24 or 32-bit PCM or 32-bit float. `bits` and `format` in the result describe the file. |
| `wav_read_frames` | `(dst: ptr<f32>, frames: i32) -> i32` | Read up to `frames` interleaved f32 frames into `dst`. Returns frames read (0 at end of file). Integer PCM is read as raw bytes into `dst` and widened to f32 in place, last sample first: each f32 is at least as wide as its source sample, so no unread byte is overwritten. |
| `wav_read_close` | `() -> void` | - |
| `wav_read_is_open` | `() -> bool` | - |

### `audio.flow`

Audio Module - Core Types and Operations  Real-time audio processing primitives with proper DSP nomenclature.

**Structs:** `SampleRate`, `Samples`, `Seconds`, `Frame`, `Layout`, `Buffer`, `AudioBufferF32`

**Constants:**

- `DB_SILENCE: f32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `sample_rate_new` | `(hz: f64) -> SampleRate` | Constructors |
| `samples_new` | `(count: i64) -> Samples` | - |
| `seconds_new` | `(value: f64) -> Seconds` | - |
| `sample_rate_44100` | `() -> SampleRate` | Common sample rates |
| `sample_rate_48000` | `() -> SampleRate` | - |
| `sample_rate_96000` | `() -> SampleRate` | - |
| `samples_to_seconds` | `(s: Samples, rate: SampleRate) -> Seconds` | Convert samples to seconds: samples / sample_rate |
| `seconds_to_samples` | `(t: Seconds, rate: SampleRate) -> Samples` | Convert seconds to samples: seconds * sample_rate (rounded) |
| `samples_per_ms` | `(rate: SampleRate) -> f64` | Get samples per millisecond |
| `ms_to_samples` | `(ms: f64, rate: SampleRate) -> Samples` | Convert milliseconds to samples |
| `frame_new` | `(left: f32, right: f32) -> Frame` | Create a stereo frame |
| `frame_mono` | `(value: f32) -> Frame` | Create a mono frame (same value both channels) |
| `frame_zero` | `() -> Frame` | Create a silent frame |
| `frame_mix` | `(a: Frame, b: Frame) -> Frame` | Mix two frames together |
| `frame_scale` | `(f: Frame, gain: f32) -> Frame` | Scale a frame by a gain value |
| `frame_pan` | `(value: f32, pan: f32) -> Frame` | Pan a mono signal (-1.0 = full left, 0.0 = center, 1.0 = full right) |
| `frame_to_mono` | `(f: Frame) -> f32` | Convert stereo to mono (average) |
| `layout_interleaved` | `() -> Layout` | - |
| `layout_planar` | `() -> Layout` | - |
| `buffer_create` | `(frames: i32, channels: i32) -> Buffer` | Create a buffer descriptor |
| `audio_buffer_empty_f32` | `() -> AudioBufferF32` | - |
| `audio_buffer_alloc_f32` | `(frames: i32, channels: i32, layout: Layout) -> AudioBufferF32` | - |
| `audio_buffer_free_f32` | `(buf: AudioBufferF32) -> void` | - |
| `audio_buffer_index` | `(buf: AudioBufferF32, frame: i32, channel: i32) -> i32` | - |
| `audio_buffer_get_f32` | `(buf: AudioBufferF32, frame: i32, channel: i32) -> f32` | - |
| `audio_buffer_set_f32` | `(buf: AudioBufferF32, frame: i32, channel: i32, value: f32) -> void` | - |
| `audio_buffer_zero_f32` | `(buf: AudioBufferF32) -> void` | - |
| `audio_buffer_copy_interleaved_f32` | `(dst: AudioBufferF32, src: AudioBufferF32, frames: i32) -> void` | - |
| `audio_buffer_add_interleaved_f32` | `(dst: AudioBufferF32, src: AudioBufferF32, frames: i32) -> void` | - |
| `audio_buffer_frame_count` | `(buf: AudioBufferF32) -> i32` | - |
| `audio_buffer_channel_count` | `(buf: AudioBufferF32) -> i32` | - |
| `buffer_stereo` | `(frames: i32) -> Buffer` | Create a stereo buffer (most common case) |
| `buffer_mono` | `(frames: i32) -> Buffer` | Create a mono buffer |
| `buffer_sample_count` | `(buf: Buffer) -> i32` | Get total sample count (frames * channels) |
| `buffer_duration` | `(buf: Buffer, rate: SampleRate) -> Seconds` | Get buffer duration in seconds |
| `linear_to_db` | `(linear: f32) -> f32` | Convert linear amplitude to decibels: 20 * log10(linear). 1.0 -> 0 dB, 0.5 -> -6.02 dB, 0.0 (or negative) -> DB_SILENCE. |
| `db_to_linear` | `(db: f32) -> f32` | Convert decibels to linear amplitude: 10^(db/20). 0 dB -> 1.0, -6.02 dB -> 0.5, <= -96 dB -> 0.0 |
| `midi_to_freq` | `(note: i32) -> f32` | MIDI note to frequency (A4 = 69 = 440Hz): f = 440 * 2^((note - 69) / 12) Exact via powf; the old repeated-multiply version drifted by ~2.4e-4 relative over four octaves and only handled whole semitones. |
| `midi_to_freq_f` | `(note: f32) -> f32` | MIDI note to frequency with a fractional (pitch-bent / detuned) note number. |
| `freq_to_period_samples` | `(freq: f32, rate: SampleRate) -> f32` | Frequency to period in samples |
| `clip` | `(sample: f32) -> f32` | Hard clip a sample to [-1.0, 1.0] |
| `soft_clip` | `(sample: f32) -> f32` | Soft clip using tanh-like curve (warmer saturation) |
| `frame_clip` | `(f: Frame) -> Frame` | Clip a frame |

### `autodiff.flow`

FLOW Automatic Differentiation Library  Two modes:

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `dual_var` | `(x: f32) -> Dual` | Seed forward-mode AD: Dual(x, 1) so ∂/∂x propagates. |
| `dual_const` | `(x: f32) -> Dual` | Lift a constant into Dual space: Dual(x, 0). |
| `dual_add` | `(a: Dual, b: Dual) -> Dual` | Dual addition: (a+b, a'+b'). |
| `dual_sub` | `(a: Dual, b: Dual) -> Dual` | Dual subtraction: (a-b, a'-b'). |
| `dual_mul` | `(a: Dual, b: Dual) -> Dual` | Dual multiply via product rule: (ab, a'b + ab'). |
| `dual_div` | `(a: Dual, b: Dual) -> Dual` | Dual divide via quotient rule: a/b with derivative (a'b - ab')/b². |
| `dual_pow` | `(x: Dual, n: f32) -> Dual` | Dual power x^n for constant n: derivative n x^{n-1} x'. |
| `dual_sq` | `(x: Dual) -> Dual` | Dual square x² with derivative 2x x'. |
| `dual_sqrt` | `(x: Dual) -> Dual` | Dual square root √x; domain x.val > 0. |
| `dual_exp` | `(x: Dual) -> Dual` | Dual exponential e^x with derivative e^x x'. |
| `dual_log` | `(x: Dual) -> Dual` | Dual natural log ln(x); domain x.val > 0. |
| `dual_sin` | `(x: Dual) -> Dual` | Dual sine (radians): (sin x, cos(x) x'). |
| `dual_cos` | `(x: Dual) -> Dual` | Dual cosine (radians): (cos x, -sin(x) x'). |
| `dual_tan` | `(x: Dual) -> Dual` | Dual tangent (radians): derivative x' / cos²(x). |
| `dual_relu` | `(x: Dual) -> Dual` | Dual ReLU: max(0,x); gradient is 0 for x <= 0. |
| `dual_sigmoid` | `(x: Dual) -> Dual` | Dual sigmoid σ(x)=1/(1+e^{-x}); derivative σ(1-σ)x'. |
| `dual_tanh` | `(x: Dual) -> Dual` | Dual tanh; derivative (1 - tanh²x) x'. |
| `numerical_grad` | `(f_plus: f32, f_minus: f32, epsilon: f32) -> f32` | Central finite-difference gradient: (f+ - f-) / (2ε). Useful for checking autodiff implementations. |
| `dual_val` | `(d: Dual) -> f32` | Extract primal value from a Dual. |
| `dual_grad` | `(d: Dual) -> f32` | Extract forward-mode derivative (tangent) from a Dual. |
| `dx` | `(x: f32) -> Dual` | Alias for dual_var: Dual(x, 1). |
| `d` | `(x: f32) -> Dual` | Alias for dual_const: Dual(x, 0). |
| `add` | `(a: Dual, b: Dual) -> Dual` | Overloaded Dual+Dual addition with forward gradients. |
| `add` | `(a: Dual, b: f32) -> Dual` | Add Dual and scalar constant. |
| `add` | `(a: f32, b: Dual) -> Dual` | Add scalar constant and Dual. |
| `sub` | `(a: Dual, b: Dual) -> Dual` | Overloaded Dual−Dual subtraction with forward gradients. |
| `sub` | `(a: Dual, b: f32) -> Dual` | Subtract scalar from Dual. |
| `sub` | `(a: f32, b: Dual) -> Dual` | Subtract Dual from scalar (gradient negated). |
| `mul` | `(a: Dual, b: Dual) -> Dual` | Overloaded Dual×Dual multiply (product rule). |
| `mul` | `(a: Dual, b: f32) -> Dual` | Scale Dual by scalar. |
| `mul` | `(a: f32, b: Dual) -> Dual` | Scale Dual by scalar (left multiply). |
| `div` | `(a: Dual, b: Dual) -> Dual` | Dual÷Dual division (quotient rule). Prefer this name for operator `/` sugar. |
| `ddiv` | `(a: Dual, b: Dual) -> Dual` | Dual÷Dual division (quotient rule); legacy name ddiv. |
| `div` | `(a: Dual, b: f32) -> Dual` | Divide Dual by scalar. |
| `divs` | `(a: Dual, b: f32) -> Dual` | Divide Dual by scalar; named divs to avoid C div conflict historically. |
| `div` | `(a: f32, b: Dual) -> Dual` | Divide scalar by Dual (reciprocal-style quotient rule). |
| `rdiv` | `(a: f32, b: Dual) -> Dual` | Divide scalar by Dual; legacy name rdiv. |
| `addc` | `(a: f32, b: Dual) -> Dual` | Legacy alias: scalar + Dual. |
| `rsub` | `(a: f32, b: Dual) -> Dual` | Legacy alias: scalar − Dual. |
| `smul` | `(a: f32, b: Dual) -> Dual` | Legacy alias: scalar × Dual. |
| `scale` | `(a: f32, b: Dual) -> Dual` | Scale Dual by scalar (alias of mul). |
| `add` | `(a: f32, b: f32) -> f32` | Scalar addition (overload for mixed Dual expressions). |
| `sub` | `(a: f32, b: f32) -> f32` | Scalar subtraction overload. |
| `mul` | `(a: f32, b: f32) -> f32` | Scalar multiplication overload. |
| `neg` | `(a: Dual) -> Dual` | Negate Dual value and gradient. |
| `sigmoid` | `(x: Dual) -> Dual` | Short alias for dual_sigmoid. |
| `ln` | `(x: Dual) -> Dual` | Short alias for dual_log (natural logarithm). |
| `log` | `(x: Dual) -> Dual` | Alias of ln / dual_log on Dual. |
| `e` | `(x: Dual) -> Dual` | Short alias for dual_exp. |
| `sinD` | `(x: Dual) -> Dual` | Dual sine alias (avoids shadowing C sin). |
| `cosD` | `(x: Dual) -> Dual` | Dual cosine alias (avoids shadowing C cos). |
| `tanhD` | `(x: Dual) -> Dual` | Dual tanh alias (avoids shadowing C tanh). |
| `sq` | `(x: Dual) -> Dual` | Dual square x². |
| `cube` | `(x: Dual) -> Dual` | Dual cube x³. |
| `pow4` | `(x: Dual) -> Dual` | Dual fourth power x⁴. |
| `sq_diff` | `(x: Dual, c: f32) -> Dual` | Squared residual (x − c)² for constant c. |
| `linear` | `(x: Dual, a: f32, b: f32) -> Dual` | Affine map a*x + b on Dual. |
| `quadratic` | `(x: Dual, a: f32, b: f32, c: f32) -> Dual` | Quadratic a*x² + b*x + c on Dual. |
| `sin_scaled` | `(x: Dual, a: f32) -> Dual` | Dual sin(a*x) for constant scale a. |
| `cos_scaled` | `(x: Dual, a: f32) -> Dual` | Dual cos(a*x) for constant scale a. |
| `exp_scaled` | `(x: Dual, a: f32) -> Dual` | Dual exp(a*x) for constant scale a. |
| `chain_add` | `(f: Dual, g: Dual) -> Dual` | Chain helper: Dual sum f + g. |
| `chain_mul` | `(f: Dual, g: Dual) -> Dual` | Chain helper: Dual product f * g. |
| `weighted_sum` | `(f: Dual, a: f32, g: Dual, b: f32) -> Dual` | Weighted Dual sum: a*f + b*g. |
| `sum3` | `(a: Dual, b: Dual, c: Dual) -> Dual` | Sum of three Dual values (and their gradients). |

### `autodiff_reverse.flow`

Reverse-Mode Automatic Differentiation Helpers  Provides operations that return both value AND local gradient,

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `op_add` | `(a: f32, b: f32) -> BinaryResult` | a+b with local grads (1, 1) for reverse-mode backprop. |
| `op_sub` | `(a: f32, b: f32) -> BinaryResult` | a−b with local grads (1, −1). |
| `op_mul` | `(a: f32, b: f32) -> BinaryResult` | a*b with local grads (b, a) via product rule. |
| `op_div` | `(a: f32, b: f32) -> BinaryResult` | a/b with local grads (1/b, −a/b²). |
| `op_sq` | `(x: f32) -> UnaryResult` | x² with local grad 2x. |
| `op_sqrt` | `(x: f32) -> UnaryResult` | √x with local grad 1/(2√x); domain x > 0. |
| `op_exp` | `(x: f32) -> UnaryResult` | e^x with local grad e^x. |
| `op_log` | `(x: f32) -> UnaryResult` | ln(x) with local grad 1/x; domain x > 0. |
| `op_sigmoid` | `(x: f32) -> UnaryResult` | Sigmoid σ(x) with local grad σ(1−σ). |
| `op_sin` | `(x: f32) -> UnaryResult` | sin(x) with local grad cos(x). |
| `op_cos` | `(x: f32) -> UnaryResult` | cos(x) with local grad −sin(x). |
| `op_tanh` | `(x: f32) -> UnaryResult` | tanh(x) with local grad 1 − tanh²(x). |
| `op_relu` | `(x: f32) -> UnaryResult` | ReLU max(0,x) with local grad 1 if x>0 else 0. |
| `op_neg` | `(x: f32) -> UnaryResult` | Negation −x with local grad −1. |

### `automata.flow`

automata: a cellular-automaton framework.  Import: import "stdlib/automata.flow"

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `ca_seed` | `(s: i32) -> void` | - |
| `ca_rand_u32` | `() -> u32` | - |
| `ca_rand_below` | `(n: i32) -> i32` | Uniform on [0, n). |
| `ca_rand_unit` | `() -> f64` | Uniform on [0, 1). |
| `ca_fold` | `(i: i32, n: i32, bound: i32) -> i32` | Fold one axis index into range under `bound`. Returns -1 when the index is outside a fixed boundary. |
| `ca_get` | `(grid: ptr<i32>, w: i32, h: i32, x: i32, y: i32, bound: i32, outside: i32) -> i32` | Read a cell, returning `outside` where a fixed boundary bites. |
| `ca_set` | `(grid: ptr<i32>, w: i32, h: i32, x: i32, y: i32, v: i32) -> void` | - |
| `ca_nb_count` | `(nb: i32) -> i32` | ---------------------------------------------------------- neighbourhoods |
| `ca_nb_dx` | `(nb: i32, k: i32, x: i32, y: i32) -> i32` | Offsets depend on the cell for the two non-square tilings: hexagonal rows are staggered (odd-r), and a triangle points up or down by parity. |
| `ca_nb_dy` | `(nb: i32, k: i32, x: i32, y: i32) -> i32` | - |
| `ca_count_state` | `(grid: ptr<i32>, w: i32, h: i32, x: i32, y: i32, nb: i32, bound: i32, state: i32) -> i32` | How many neighbours hold `state`. |
| `ca_nb_sum` | `(grid: ptr<i32>, w: i32, h: i32, x: i32, y: i32, nb: i32, bound: i32, outside: i32) -> i32` | Sum over the neighbourhood, with `outside` counted where fixed. |
| `ca_elementary_bit` | `(rule: i32, l: i32, c: i32, r: i32) -> i32` | Wolfram's numbering: the rule byte's bit (4l + 2c + r) is the new centre. |
| `ca_elementary_step` | `(src: ptr<i32>, dst: ptr<i32>, n: i32, rule: i32, bound: i32) -> i32` | - |
| `ca_elementary_raster` | `(rows: ptr<i32>, n: i32, gens: i32, rule: i32, bound: i32) -> void` | Fill a `gens x n` raster, row 0 already holding the initial condition. The raster is the usual space-time diagram: time increases downward. |
| `ca_seed_single` | `(row: ptr<i32>, n: i32) -> void` | A single 1 in the middle of an otherwise empty row. |
| `ca_seed_random` | `(row: ptr<i32>, n: i32, nstates: i32) -> void` | - |
| `ca_totalistic_step` | `(src: ptr<i32>, dst: ptr<i32>, n: i32, k: i32, radius: i32, code: i32, bound: i32) -> i32` | k-state totalistic: the new value is digit (sum of the 2r+1 window) of the code written in base k. Radius 1, k = 3 gives Wolfram's totalistic codes. |
| `ca_outer_totalistic_step` | `(src: ptr<i32>, dst: ptr<i32>, n: i32, k: i32, radius: i32, code: i32, bound: i32) -> i32` | Outer totalistic: the centre keeps its own identity, so the code is indexed by (centre, outer sum) rather than by the total alone. |
| `ca_parse_bs` | `(spec: string, out: ptr<i32>) -> bool` | Parse B/S notation ("B3/S23", "b36/s23", "23/3" is not accepted) into two bitmasks: out[0] births, out[1] survivals, bit n meaning n neighbours. Returns false if the string names no neighbour counts or holds a character outside "BbSs0-9/ ". |
| `ca_bs_has` | `(mask: i32, count: i32) -> bool` | - |
| `ca_life_step` | `(src: ptr<i32>, dst: ptr<i32>, w: i32, h: i32, birth: i32, survive: i32, nb: i32, bound: i32) -> i32` | One synchronous life-like generation. Cells are 0 or 1. |
| `ca_life_step_mode` | `(src: ptr<i32>, dst: ptr<i32>, w: i32, h: i32, birth: i32, survive: i32, nb: i32, bound: i32, mode: i32, alpha_ppm: i32) -> i32` | The same rule under a chosen schedule. CA_SYNC            classic: dst is a full new generation CA_ASYNC_RANDOM    dst starts as a copy of src; each cell is offered an update with probability alpha_ppm / 1e6, and the |
| `ca_generations_step` | `(src: ptr<i32>, dst: ptr<i32>, w: i32, h: i32, birth: i32, survive: i32, nstates: i32, nb: i32, bound: i32) -> i32` | Multi-state "generations" rules. State 1 is alive; states 2 .. nstates-1 are the refractory tail, counting up and then dying; state 0 is empty. Only state-1 neighbours count. Brian's Brain is nstates 3 with B2/S. |
| `ca_cyclic_step` | `(src: ptr<i32>, dst: ptr<i32>, w: i32, h: i32, nstates: i32, threshold: i32, nb: i32, bound: i32) -> i32` | Greenberg-Hastings / cyclic CA: state s is eaten by s+1 mod nstates once `threshold` neighbours already hold s+1. |
| `ca_wireworld_step` | `(src: ptr<i32>, dst: ptr<i32>, w: i32, h: i32, bound: i32) -> i32` | Wireworld: head -> tail -> wire, and wire -> head when exactly one or two of its eight neighbours are heads. That single clause is what makes the rule a logic family rather than a decoration. |
| `ca_sandpile_sweep` | `(grid: ptr<i32>, delta: ptr<i32>, w: i32, h: i32, threshold: i32, bound: i32) -> i32` | One parallel toppling sweep of the abelian sandpile. Every site holding at least `threshold` grains gives one grain to each von Neumann neighbour; grains that leave a fixed boundary are lost. Returns the number of sites that toppled, so zero means the configuration is stable. |
| `ca_sandpile_avalanche` | `(grid: ptr<i32>, delta: ptr<i32>, touched: ptr<i32>, w: i32, h: i32, x: i32, y: i32, threshold: i32, bound: i32, max_sweeps: i32, stats: ptr<i32>) -> i32` | Drop one grain and relax to stability. Fills stats with the avalanche observables the scaling laws are stated in: stats[0] size      total topplings stats[1] duration  sweeps needed to return to stability |
| `ca_turmite_step` | `(grid: ptr<i32>, w: i32, h: i32, st: ptr<i32>, table: ptr<i32>, ncolours: i32, bound: i32) -> i32` | - |
| `ca_langton_table` | `(out: ptr<i32>) -> void` | Langton's ant as a one-state, two-colour turmite: RL. |
| `ca_ant_table` | `(turns: string, out: ptr<i32>) -> i32` | A turmite table from a turn string over {L, R, N, U}: "RL" is Langton's ant, "RLR" and "LLRR" are the well-known multi-colour ants. Returns the number of colours, or 0 if the string holds an unknown letter. |
| `ca_margolus_step` | `(grid: ptr<i32>, w: i32, h: i32, table: ptr<i32>, parity: i32) -> void` | The Margolus neighbourhood partitions the grid into 2x2 blocks, offset by one cell on odd steps. A rule is a table of 16 entries mapping the block's 4-bit occupancy to the next one, with bit 0 top-left, bit 1 top-right, bit 2 bottom-left, bit 3 bottom-right. When the table is a permutation of |
| `ca_margolus_is_permutation` | `(table: ptr<i32>) -> bool` | - |
| `ca_margolus_invert` | `(table: ptr<i32>, inv: ptr<i32>) -> bool` | The inverse table, so the same stepper runs the CA backwards. |
| `ca_margolus_hpp_table` | `(out: ptr<i32>) -> void` | HPP lattice gas in Margolus form: every particle moves diagonally across its block (a 180 degree rotation), except that a pair meeting head-on along one diagonal leaves along the other. This is the billiard-ball model's collision, and the table is its own inverse. |
| `ca_margolus_critters_table` | `(out: ptr<i32>) -> void` | Critters (Toffoli and Margolus): complement the block, leave it alone when exactly two cells are on, and also rotate when exactly three are on. It is reversible and it has gliders. |
| `ca_margolus_tron_table` | `(out: ptr<i32>) -> void` | Tron: complement blocks that are uniform, leave everything else. Also an involution. |
| `ca_population` | `(grid: ptr<i32>, n: i32) -> i32` | ---------------------------------------------------------------- measures |
| `ca_count_value` | `(grid: ptr<i32>, n: i32, v: i32) -> i32` | - |
| `ca_density` | `(grid: ptr<i32>, n: i32) -> f64` | - |
| `ca_hamming` | `(a: ptr<i32>, b: ptr<i32>, n: i32) -> i32` | - |
| `ca_entropy` | `(grid: ptr<i32>, n: i32, nstates: i32, bins: ptr<i32>) -> f64` | Shannon entropy of the state distribution, in bits per cell. `bins` must hold at least `nstates` entries and is used as scratch. |
| `ca_block_entropy` | `(row: ptr<i32>, n: i32, len: i32, bins: ptr<i32>) -> f64` | Block entropy of a binary row: Shannon entropy over the 2^len sliding windows, divided by len, so a maximally random row scores 1 bit per cell and a constant row scores 0. `bins` needs 2^len entries; len <= 12. |
| `ca_hash` | `(grid: ptr<i32>, n: i32) -> i64` | FNV-1a over the cell values: a configuration fingerprint for cycle detection. Two different configurations colliding is a 2^-64 event, and callers that cannot accept even that should compare the states directly once a hash matches. |
| `ca_cycle_find` | `(ring: ptr<i64>, len: i32, h: i64) -> i32` | Search a ring of past hashes for `h`; returns the slot, or -1. |
| `ca_find_cycle` | `(a: ptr<i32>, b: ptr<i32>, n: i32, rule: i32, bound: i32, max_steps: i32, ring: ptr<i64>, out: ptr<i32>) -> i32` | Run a 1D rule until the configuration repeats. Fills out[0] with the period and out[1] with the transient length, both -1 if nothing repeated within `max_steps`. `ring` must hold `max_steps` hashes. |
| `ca_input_entropy` | `(row: ptr<i32>, n: i32, bound: i32, bins: ptr<i32>) -> f64` | Shannon entropy, in bits, of how often each of the eight elementary neighbourhood patterns was looked up over one row. |
| `ca_classify` | `(rule: i32, width: i32, gens: i32, bound: i32, wk: CAWork, evidence: ptr<f64>) -> i32` | - |
| `ca_class_name` | `(cls: i32) -> string` | - |
| `ca_blit_pack` | `(grid: ptr<i32>, w: i32, h: i32, px: i32, pal: ptr<u8>, nstates: i32, out: ptr<u8>) -> void` | Pack a grid into an RGB8 buffer for one gfx_blit_rgb call, scaling each cell to `px` by `px` device pixels. `pal` holds 3 bytes per state. A dense grid drawn cell by cell with fill_rect is tens of thousands of calls a frame; this is one. |

### `bigint.flow`

Big integers: a magnitude in 32-bit limbs, lowest first, and a sign.  bigint_parse(s)  bigint_format(a, buf, cap)     decimal text

*No `export` items found (internal / extern-only module).*

### `bitfield.flow`

Bitfield operations

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `bitfield_extract_u32` | `(val: u32, offset: u32, width: u32) -> u32` | Bitfield operations |
| `bitfield_insert_u32` | `(val: u32, offset: u32, width: u32, field_val: u32) -> u32` | - |
| `bitfield_extract_u64` | `(val: u64, offset: u32, width: u32) -> u64` | - |
| `bitfield_insert_u64` | `(val: u64, offset: u32, width: u32, field_val: u64) -> u64` | - |

### `bits.flow`

std.bits: the bit operations a processor has an instruction for.  bits_ctz64(x), bits_ctz32(x)            zero bits below the lowest set bit

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `bits_ctz64` | `(x: u64) -> i32` | - |
| `bits_clz64` | `(x: u64) -> i32` | - |
| `bits_ctz32` | `(x: u32) -> i32` | - |
| `bits_clz32` | `(x: u32) -> i32` | - |
| `bits_popcount64` | `(x: u64) -> i32` | - |
| `bits_popcount32` | `(x: u32) -> i32` | - |
| `bits_width64` | `(x: u64) -> i32` | - |
| `bits_width32` | `(x: u32) -> i32` | - |
| `bits_rotl64` | `(x: u64, k: i32) -> u64` | - |
| `bits_rotr64` | `(x: u64, k: i32) -> u64` | - |
| `bits_rotl32` | `(x: u32, k: i32) -> u32` | - |
| `bits_rotr32` | `(x: u32, k: i32) -> u32` | - |
| `bits_bswap64` | `(x: u64) -> u64` | - |
| `bits_bswap32` | `(x: u32) -> u32` | - |

### `blake3.flow`

std.blake3: the BLAKE3 hash, keyed hash and key derivation, each with a 32-byte digest. The algorithm is the one of the BLAKE3 paper and its reference implementation.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `blake3` | `(data: span<u8>, out: span<mut u8>) -> void` | The digest of `data`, into the first 32 bytes of `out`. |
| `blake3_one_lane` | `(data: span<u8>, out: span<mut u8>) -> void` | blake3 with one compression at a time: the plain form. |
| `blake3_keyed` | `(key: span<u8>, data: span<u8>, out: span<mut u8>) -> void` | The keyed hash. `key` holds 32 bytes. |
| `blake3_derive_key` | `(context: span<u8>, material: span<u8>, out: span<mut u8>) -> void` | A key of 32 bytes derived from `material` for the purpose named by `context`. |

### `blas.flow`

BLAS/LAPACK bindings via Apple Accelerate (or OpenBLAS on Linux) Import: import "stdlib/blas.flow"

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `mat_new` | `(rows: i32, cols: i32) -> Mat` | Allocate a zero-filled rows×cols matrix (row-major f64). Caller must mat_free. |
| `mat_free` | `(m: Mat) -> void` | Free matrix storage if owned (owns == 1); no-op for wrapped views. |
| `mat_wrap` | `(data: ptr<f64>, rows: i32, cols: i32) -> Mat` | Wrap existing row-major buffer as Mat without taking ownership. |
| `mat_clone` | `(m: Mat) -> Mat` | Deep-copy matrix into a new owned Mat. |
| `mat_get` | `(m: Mat, i: i32, j: i32) -> f64` | Read element m[i, j] (0-based, row-major). |
| `mat_set` | `(m: Mat, i: i32, j: i32, val: f64) -> void` | Write element m[i, j] = val (0-based, row-major). |
| `gemm` | `(A: Mat, B: Mat, C: Mat) -> void` | Matrix product via BLAS dgemm: C = A @ B. Shapes: A (m×k), B (k×n), C (m×n). Overwrites C. |
| `gemm_alpha_beta` | `(alpha: f64, A: Mat, B: Mat, beta: f64, C: Mat) -> void` | Scaled GEMM: C = alpha * A @ B + beta * C (BLAS dgemm). |
| `gemv` | `(A: Mat, x: ptr<f64>, y: ptr<f64>) -> void` | Matrix-vector product via BLAS dgemv: y = A @ x. |
| `dot` | `(x: ptr<f64>, y: ptr<f64>, n: i32) -> f64` | Dot product of length-n vectors via BLAS ddot: x · y. |
| `norm2` | `(x: ptr<f64>, n: i32) -> f64` | Euclidean 2-norm of length-n vector via BLAS dnrm2: \|\|x\|\|_2. |
| `axpy` | `(alpha: f64, x: ptr<f64>, y: ptr<f64>, n: i32) -> void` | BLAS daxpy: y = alpha * x + y (in-place on y). |
| `scal` | `(alpha: f64, x: ptr<f64>, n: i32) -> void` | BLAS dscal: scale vector in place, x = alpha * x. |
| `geev` | `(A: Mat, wr: ptr<f64>, wi: ptr<f64>, vr: ptr<f64>) -> i32` | Computes eigenvalues and optionally right eigenvectors for a general matrix A via LAPACK dgeev. Overwrites A. wr: real parts of eigenvalues (needs A.cols slots) wi: imaginary parts of eigenvalues (needs A.cols slots) |
| `geqrf` | `(A: Mat, tau: ptr<f64>) -> i32` | QR factorization via LAPACK dgeqrf. Overwrites A with Q/R factors. tau must point at at least min(A.rows, A.cols) f64 slots. Returns LAPACK info (0 = success). |
| `solve` | `(A: Mat, b: ptr<f64>, x: ptr<f64>) -> i32` | Solve A x = b via LAPACK (LU). Writes solution to x. Returns 0 on success; non-zero info on failure. A is not modified. |
| `getrf` | `(A: Mat, pivots: ptr<i32>) -> i32` | In-place LU factorization via LAPACK dgetrf. Overwrites A with L/U factors. pivots must point at at least min(A.rows, A.cols) i32 slots (max 1024 here). Returns LAPACK info (0 = success). |
| `lu_factor` | `(A: Mat, pivots: ptr<i32>) -> i32` | Alias for getrf. It matches pattern-adoption sketch naming. |
| `matmul` | `(A: Mat, B: Mat) -> Mat` | Allocate and return C = A @ B (caller must mat_free C). |
| `transpose` | `(A: Mat) -> Mat` | Return a new matrix that is the transpose of A. |
| `eye` | `(n: i32) -> Mat` | n×n identity matrix (ones on diagonal). |
| `zeros` | `(rows: i32, cols: i32) -> Mat` | rows×cols zero matrix (alias for mat_new). |
| `ones` | `(rows: i32, cols: i32) -> Mat` | rows×cols matrix filled with 1.0. |

### `byte_dfa.flow`

std.byte_dfa: a regular expression compiled to a byte table, for searching lines in large inputs.

**Structs:** `ByteDfa`, `LineHit`, `ByteLits`, `ByteMatch`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `bd_compile` | `(pattern: string) -> ptr<ByteDfa>` | - |
| `bd_ok` | `(d: ptr<ByteDfa>) -> bool` | - |
| `bd_prefix_len` | `(d: ptr<ByteDfa>) -> i32` | - |
| `bd_state_count` | `(d: ptr<ByteDfa>) -> i32` | - |
| `bd_literal_skips` | `(d: ptr<ByteDfa>) -> i32` | How many states search for a whole literal: see bd_mark_literal. |
| `bd_part_len` | `(d: ptr<ByteDfa>) -> i32` | How many bytes the run has that a search looks for first, or 0. |
| `bd_find` | `(d: ptr<ByteDfa>, buf: ptr<u8>, from: i64, n: i64) -> i64` | Offset of the byte that completes the first match at or after `from`, or -1. bd_next_line widens the offset to its line. |
| `bd_next_line` | `(d: ptr<ByteDfa>, buf: ptr<u8>, from: i64, n: i64) -> LineHit` | The first line at or after `from` that has a match: `start` is its first byte and `end` is the offset of its newline, or n when the last line has none. Search again from `end + 1`. |
| `bd_count_lines` | `(d: ptr<ByteDfa>, buf: ptr<u8>, n: i64) -> i64` | The number of lines in buf[0 .. n) that have a match. |
| `bd_lits_new` | `() -> ByteLits` | - |
| `bd_lits_add` | `(s: ptr<ByteLits>, lit: span<u8>) -> i32` | Add a string. Its number, or -1 for an empty one or a full set. A string added twice keeps its first number in matches. |
| `bd_lits_find_pairs` | `(s: ptr<ByteLits>, text: span<u8>, from: i32) -> ByteMatch` | bd_lits_find by a test of two bytes in the table of pairs, one position at a time. |
| `bd_lits_find_shuffle` | `(s: ptr<ByteLits>, text: span<u8>, from: i32) -> ByteMatch` | bd_lits_find by byte shuffles, 16 positions at a time. |
| `bd_lits_find` | `(s: ptr<ByteLits>, text: span<u8>, from: i32) -> ByteMatch` | The leftmost match at or after `from`, the longest that starts there. For matches that do not overlap, search again from at + len. Where vec_shuffle is one instruction or two it is used, and elsewhere the table of pairs. |

### `bytebuf.flow`

Growable byte buffer and ASCII character tests.  The code lives in compiler/src/bytebuf.flow, a leaf module the compiler's

*No `export` items found (internal / extern-only module).*

### `checked_arith.flow`

Checked / saturating / wrapping integer arithmetic (#275). Prefer these helpers when you need defined overflow behaviour outside the safety-profile default (which aborts via FLOW_CHECKED_*).

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `wrapping_add_i32` | `(a: i32, b: i32) -> i32` | Checked / saturating / wrapping integer arithmetic (#275). Prefer these helpers when you need defined overflow behaviour outside the safety-profile default (which aborts via FLOW_CHECKED_*). |
| `wrapping_sub_i32` | `(a: i32, b: i32) -> i32` | - |
| `wrapping_mul_i32` | `(a: i32, b: i32) -> i32` | - |
| `saturating_add_i32` | `(a: i32, b: i32) -> i32` | - |
| `saturating_sub_i32` | `(a: i32, b: i32) -> i32` | - |
| `saturating_mul_i32` | `(a: i32, b: i32) -> i32` | - |
| `checked_add_i32` | `(a: i32, b: i32, out: ptr<i32>) -> i32` | checked_* returns 1 and writes the sum when no overflow; returns 0 on overflow (out parameter style: Flow has no Option type yet). |
| `wrapping_add_i64` | `(a: i64, b: i64) -> i64` | - |
| `saturating_add_i64` | `(a: i64, b: i64) -> i64` | - |
| `saturating_sub_i64` | `(a: i64, b: i64) -> i64` | - |
| `saturating_mul_i64` | `(a: i64, b: i64) -> i64` | - |

### `circuit.flow`

MODIFIED NODAL ANALYSIS: a small circuit simulator core, in Flow.  WHY A MATRIX AND NOT A `flow` BLOCK

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `circ_reset` | `() -> bool` | Clear the netlist. Every program starts here. |
| `circ_error` | `() -> i32` | - |
| `circ_add_r` | `(n1: i32, n2: i32, ohms: f64) -> i32` | - |
| `circ_add_c` | `(n1: i32, n2: i32, farads: f64, v0: f64) -> i32` | Capacitor with an initial voltage (used only when circ_tran_init(true)). |
| `circ_add_l` | `(n1: i32, n2: i32, henries: f64, i0: f64) -> i32` | Inductor with an initial current (flowing n1 -> n2). |
| `circ_add_v` | `(n1: i32, n2: i32, volts: f64) -> i32` | - |
| `circ_add_i` | `(n1: i32, n2: i32, amps: f64) -> i32` | Current amps flows into n1, through the source, out of n2 (SPICE sign). |
| `circ_add_e` | `(n1: i32, n2: i32, c1: i32, c2: i32, gain: f64) -> i32` | VCVS: v(n1) - v(n2) = gain * (v(c1) - v(c2)) |
| `circ_add_g` | `(n1: i32, n2: i32, c1: i32, c2: i32, gm: f64) -> i32` | VCCS: current gm * (v(c1) - v(c2)) flows into n1 and out of n2. |
| `circ_add_d` | `(n1: i32, n2: i32, is_sat: f64, nvt: f64) -> i32` | Diode: i = Is * (exp(v / (n*VT)) - 1), anode n1, cathode n2. |
| `circ_add_q` | `(nc: i32, nb: i32, ne: i32, is_sat: f64, bf: f64, br: f64, vt: f64) -> i32` | NPN BJT, Ebers-Moll transport form. Terminals collector, base, emitter. |
| `circ_set_value` | `(e: i32, val: f64) -> void` | Change an element value in place (a source waveform, a switch resistance). |
| `circ_get_value` | `(e: i32) -> f64` | - |
| `circ_set_method` | `(m: i32) -> void` | - |
| `circ_set_gmin` | `(g: f64) -> void` | - |
| `circ_set_tol` | `(reltol: f64, abstol: f64) -> void` | - |
| `circ_set_maxiter` | `(n: i32) -> void` | - |
| `circ_finalize` | `() -> bool` | Assign branch-current rows and fix the matrix order. Returns false when a cap is exceeded. |
| `circ_dim_of` | `() -> i32` | - |
| `circ_node_count` | `() -> i32` | - |
| `circ_v` | `(node: i32) -> f64` | - |
| `circ_vd` | `(n1: i32, n2: i32) -> f64` | - |
| `circ_iterations` | `() -> i32` | - |
| `circ_worst_iterations` | `() -> i32` | - |
| `circ_solve_count` | `() -> i32` | - |
| `circ_factor_count` | `() -> i32` | - |
| `circ_reject_count` | `() -> i32` | - |
| `circ_i` | `(e: i32) -> f64` | Branch current of element e, in the n1 -> n2 direction (collector current for a BJT). |
| `circ_ib` | `(e: i32) -> f64` | Base current of a BJT. |
| `circ_state` | `(e: i32) -> f64` | The state variable of a reactive element: capacitor voltage or inductor current at the last accepted point. |
| `circ_op` | `() -> bool` | DC operating point |
| `circ_tran_init` | `(use_ic: bool, dt_prime: f64) -> bool` | Prepare for transient analysis. With use_ic the reactive states start from the values passed to circ_add_c / circ_add_l; otherwise they start from the DC operating point. The trapezoidal companion model needs the branch derivative at t = 0 as well |
| `circ_tran_step` | `(dt: f64) -> bool` | One fixed step. Returns false if Newton or LU failed. |
| `circ_time_now` | `() -> f64` | - |
| `circ_tran_step_adaptive` | `(dt_try: f64, tol: f64, dt_min: f64, dt_max: f64) -> f64` | Adaptive step by step doubling: one step of dt against two of dt/2. The error estimate is the largest normalized difference between the two results over the reactive state variables. Returns the step actually taken, or 0.0 on failure; circ_next_dt() suggests the next trial step. |
| `circ_next_dt` | `() -> f64` | - |

### `clock.flow`

A clock that only goes forward, and waiting until a moment on it.  let mut next: i64 = clock_ns()

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `clock_ns` | `() -> i64` | Nanoseconds since some moment before the program started. |
| `clock_sleep_until` | `(moment: i64) -> void` | Wait until clock_ns() is at least `moment`. One that has passed is no wait. A signal does not end the wait early. |
| `clock_sleep` | `(ns: i64) -> void` | Wait for this many nanoseconds. |

### `collections.flow`

FLOW Collections Standard Library HashMap, Set, Queue, Stack, Vector

*No `export` items found (internal / extern-only module).*

### `complex_linalg.flow`

Complex linear algebra additions (Pure Flow Implementation).

**Structs:** `CMat`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `cmat_new` | `(rows: i32, cols: i32) -> CMat` | - |
| `cmat_free` | `(A: CMat) -> void` | - |
| `cmat_clone` | `(A: CMat) -> CMat` | - |
| `cmat_get` | `(A: CMat, r: i32, c: i32) -> c128` | - |
| `cmat_set` | `(A: CMat, r: i32, c: i32, val: c128) -> void` | - |
| `cgemm` | `(A: CMat, B: CMat, C: CMat) -> void` | Pure Flow complex matrix multiplication C = A @ B |
| `cgemm_alpha_beta` | `(alpha: c128, A: CMat, B: CMat, beta: c128, C: CMat) -> void` | Scaled GEMM: C = alpha * A @ B + beta * C |
| `cgetrf` | `(A: CMat, pivots: ptr<i32>) -> i32` | LU decomposition with partial pivoting |
| `cgetrs` | `(A: CMat, pivots: ptr<i32>, b: ptr<c128>, x: ptr<c128>) -> void` | Solve system A*x = b using previously computed LU |
| `csolve` | `(A: CMat, b: ptr<c128>, x: ptr<c128>) -> i32` | Solve system A*x = b |
| `cmat_exp` | `(A: CMat) -> CMat` | Matrix exponential using Taylor series approximation |

### `concurrent.flow`

FLOW Concurrency Standard Library Threads, mutexes, channels, atomics. Real pthread/atomic backends. See docs/language/concurrency-vs-go.md

*No `export` items found (internal / extern-only module).*

### `crypto.flow`

flow:lenient - cast arrays to ptrs Cryptographic primitives (FFI to platform or bundled implementations)

*No `export` items found (internal / extern-only module).*

### `csv.flow`

std.csv: CSV text as RFC 4180 writes it, read where it lies.  csv_next reads one event at a time from a buffer and allocates nothing.

**Structs:** `CsvReader`, `CsvCount`

**Constants:**

- `CSV_END: i32`
- `CSV_ERROR: i32`
- `CSV_FIELD: i32`
- `CSV_ROW: i32`
- `CSV_PLAIN: i32`
- `CSV_QUOTED: i32`
- `CSV_ESCAPED: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `csv_reader` | `(buf: span<u8>, sep: u8) -> CsvReader` | - |
| `csv_next` | `(r: ptr<CsvReader>) -> i32` | - |
| `csv_unescape` | `(r: ptr<CsvReader>, out: span<mut u8>) -> i32` | Write the last field with each doubled quote made one. The number of bytes, or -1 when `out` is too short. |
| `csv_count` | `(buf: span<u8>, sep: u8) -> CsvCount` | The counts of `buf`, as reading it with csv_next gives them. |
| `csv_count_events` | `(buf: span<u8>, sep: u8) -> CsvCount` | csv_count by reading one event at a time: the plain form. |

### `deflate.flow`

std.deflate: DEFLATE (RFC 1951), with the gzip (RFC 1952) and zlib (RFC 1950) containers around it.

**Constants:**

- `DF_BAD_DATA: i64`
- `DF_NO_SPACE: i64`
- `DF_BAD_CHECK: i64`
- `DF_TOO_BIG: i64`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `inflate_raw_used` | `(src: ptr<u8>, n: i64, dst: ptr<u8>, cap: i64, used: ptr<i64>) -> i64` | Decompress the raw DEFLATE stream src[0 .. n) into dst[0 .. cap). The number of bytes written, or a negative DF_ code. `used`, when it is not null, receives the number of input bytes the stream took. |
| `inflate_raw` | `(src: ptr<u8>, n: i64, dst: ptr<u8>, cap: i64) -> i64` | - |
| `deflate_bound` | `(n: i64) -> i64` | A dst size that deflate_raw never overruns for n bytes of input, at any level. |
| `deflate_raw` | `(src: ptr<u8>, n: i64, dst: ptr<u8>, cap: i64, level: i32) -> i64` | Compress src[0 .. n) into dst[0 .. cap) as a raw DEFLATE stream. Level 0 stores, 1 is the fastest that compresses, 6 is the usual choice and 9 searches longest. The number of bytes written, or a negative DF_ code. |
| `deflate_raw_part` | `(src: ptr<u8>, n: i64, dst: ptr<u8>, cap: i64, level: i32, skip: i64, final: bool) -> i64` | Compress src[skip .. n) as one piece of a raw DEFLATE stream. The bytes src[0 .. skip) are what came before it in the stream: the piece may copy from them and does not write them. With `final` false the piece ends on a byte boundary with an empty stored block and leaves the stream open, so |
| `crc32_update` | `(crc: u32, p: ptr<u8>, n: i64) -> u32` | CRC-32 (the gzip and zip polynomial) of p[0 .. n), continuing from `crc`. Start with 0. |
| `crc32_bytes` | `(p: ptr<u8>, n: i64) -> u32` | - |
| `adler32_update` | `(adler: u32, p: ptr<u8>, n: i64) -> u32` | Adler-32 (the zlib checksum) of p[0 .. n), continuing from `adler`. Start with 1. |
| `adler32_bytes` | `(p: ptr<u8>, n: i64) -> u32` | - |
| `gzip_bound` | `(n: i64) -> i64` | A dst size that gzip_compress and zlib_compress never overrun. |
| `gzip_compress` | `(src: ptr<u8>, n: i64, dst: ptr<u8>, cap: i64, level: i32) -> i64` | Compress src[0 .. n) into dst[0 .. cap) as one gzip member, with no file name and no time, so equal input gives equal output. The number of bytes written, or a negative DF_ code. |
| `gzip_decompress` | `(src: ptr<u8>, n: i64, dst: ptr<u8>, cap: i64) -> i64` | Decompress the gzip data src[0 .. n) into dst[0 .. cap). A file of several members decompresses to their contents joined, as gzip gives. The number of bytes written, or a negative DF_ code. |
| `gzip_size` | `(src: ptr<u8>, n: i64) -> i64` | The size the last gzip member in src[0 .. n) says it decompresses to, modulo 4 GiB, or -1 when src is too short to be gzip. For a file of one member under 4 GiB, this is the dst size gzip_decompress needs. |
| `zlib_compress` | `(src: ptr<u8>, n: i64, dst: ptr<u8>, cap: i64, level: i32) -> i64` | Compress src[0 .. n) into dst[0 .. cap) as a zlib stream. The number of bytes written, or a negative DF_ code. |
| `zlib_decompress` | `(src: ptr<u8>, n: i64, dst: ptr<u8>, cap: i64) -> i64` | Decompress the zlib stream src[0 .. n) into dst[0 .. cap). The number of bytes written, or a negative DF_ code. A stream that asks for a preset dictionary is DF_BAD_DATA. |

### `deflate_par.flow`

std.deflate_par: DEFLATE compression on several threads.  deflate_raw_par(src, n, dst, cap, level, threads)    a raw stream

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `deflate_raw_par` | `(src: ptr<u8>, n: i64, dst: ptr<u8>, cap: i64, level: i32, threads: i64) -> i64` | Compress src[0 .. n) into dst[0 .. cap) as a raw DEFLATE stream, on `threads` threads. The number of bytes written, or a negative DF_ code. `deflate_bound_par(n)` is a dst size that always fits. |
| `deflate_bound_par` | `(n: i64) -> i64` | A dst size that deflate_raw_par never overruns for n bytes of input. |
| `gzip_compress_par` | `(src: ptr<u8>, n: i64, dst: ptr<u8>, cap: i64, level: i32, threads: i64) -> i64` | Compress src[0 .. n) as one gzip member, on `threads` threads. The CRC-32 runs on a thread of its own beside the compression. |

### `derive.flow`

Runtime for @derive.  `@derive(Json)` and `@derive(SoA)` on a struct make flowc write functions

**Structs:** `JsonOut`, `JsonIn`

**Constants:**

- `CLI_OK: i32`
- `CLI_HELP: i32`
- `CLI_VERSION: i32`
- `CLI_USAGE: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `derive_grow` | `(p: ptr<u8>, bytes: i64) -> ptr<u8>` | - |
| `json_empty` | `(text: string) -> bool` | - |
| `json_out_new` | `() -> JsonOut` | - |
| `json_out_open` | `(w: ptr<JsonOut>) -> void` | - |
| `json_out_close` | `(w: ptr<JsonOut>) -> void` | - |
| `json_out_string` | `(w: ptr<JsonOut>, text: string) -> void` | - |
| `json_out_key` | `(w: ptr<JsonOut>, key: string) -> void` | The key of the next member, with the comma that separates it from the one before. |
| `json_out_bool` | `(w: ptr<JsonOut>, v: bool) -> void` | - |
| `json_out_i64` | `(w: ptr<JsonOut>, v: i64) -> void` | - |
| `json_out_f64` | `(w: ptr<JsonOut>, v: f64) -> void` | - |
| `json_out_text` | `(w: ptr<JsonOut>) -> string` | - |
| `json_in_new` | `(text: string) -> JsonIn` | - |
| `json_in_open` | `(c: ptr<JsonIn>) -> void` | The `{` that opens an object. |
| `json_in_next_key` | `(c: ptr<JsonIn>) -> bool` | Move to the next member of the open object and remember its key. Returns false at the closing `}` or after a fault. |
| `json_in_key_is` | `(c: ptr<JsonIn>, key: string) -> bool` | - |
| `json_in_unknown` | `(c: ptr<JsonIn>) -> void` | A key the struct has no field for. |
| `json_in_string` | `(c: ptr<JsonIn>) -> string` | - |
| `json_in_null` | `(c: ptr<JsonIn>) -> bool` | True when the next value is `null`, which is then read. An Option field reads `null` as None. |
| `json_in_bool` | `(c: ptr<JsonIn>) -> bool` | - |
| `json_in_i64` | `(c: ptr<JsonIn>) -> i64` | - |
| `json_in_f64` | `(c: ptr<JsonIn>) -> f64` | - |
| `json_in_end` | `(c: ptr<JsonIn>) -> bool` | True when the whole text was one well-formed value with nothing after it. |
| `cli_is` | `(arg: string, short: string, long: string) -> bool` | True when `arg` is the short or the long spelling of an option. An empty spelling matches nothing. |
| `cli_int` | `(text: string, out: ptr<i64>, unsigned: bool) -> bool` | Read a whole decimal integer. `unsigned` refuses a minus sign. |
| `cli_float` | `(text: string, out: ptr<f64>) -> bool` | Read a whole decimal number. |
| `url_segment` | `(text: string) -> string` | `text` as one path segment: every byte outside A-Z a-z 0-9 - . _ ~ is percent-encoded, so a slash or a question mark cannot leave the segment. |
| `url_int` | `(v: i64) -> string` | - |

### `dotenv.flow`

std.dotenv: read the text of a .env file.  let env: DotEnv = dotenv_parse(text, true)

**Structs:** `DotEnv`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `dotenv_parse` | `(text: string, expand: bool) -> DotEnv` | Read the text of a .env file. A line it cannot read is left out. |
| `dotenv_get` | `(e: DotEnv, name: string) -> string` | The value of `name`, or null. The last line that sets a name counts. The text belongs to `e`. |
| `dotenv_free` | `(e: DotEnv) -> void` | - |

### `dsp.flow`

DSP Pipeline Module  Functional DSP primitives that compose with the |> operator.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `map_f32` | `(arr: ptr<f32>, n: i32, f: (f32) -> f32) -> ptr<f32>` | Apply a function element-wise: out[i] = f(arr[i]). |
| `filter_f32` | `(arr: ptr<f32>, n: i32, pred: (f32) -> bool, out_n: ptr<i32>) -> ptr<f32>` | Keep only elements where pred returns true. Returns a pointer; writes the filtered count to out_n. |
| `reduce_f32` | `(arr: ptr<f32>, n: i32, init: f32, f: (f32, f32) -> f32) -> f32` | Left fold: acc = f(acc, arr[0]), then f(acc, arr[1]), etc. |
| `scan_f32` | `(arr: ptr<f32>, n: i32, init: f32, f: (f32, f32) -> f32) -> ptr<f32>` | Prefix scan: out[0] = init, out[i] = f(out[i-1], arr[i]). |
| `zip_with_f32` | `(a: ptr<f32>, b: ptr<f32>, n: i32, f: (f32, f32) -> f32) -> ptr<f32>` | Element-wise combine two buffers: out[i] = f(a[i], b[i]). |
| `scale_f32` | `(arr: ptr<f32>, n: i32, gain: f32) -> ptr<f32>` | Scale every element by a scalar gain. |
| `offset_f32` | `(arr: ptr<f32>, n: i32, dc: f32) -> ptr<f32>` | Add a constant offset to every element. |
| `clip_f32` | `(arr: ptr<f32>, n: i32, lo: f32, hi: f32) -> ptr<f32>` | Clip elements to [lo, hi]. |
| `sum_f32` | `(arr: ptr<f32>, n: i32) -> f32` | Sum all elements. |
| `dot_f32` | `(a: ptr<f32>, b: ptr<f32>, n: i32) -> f32` | Dot product of two buffers. |
| `map_f64` | `(arr: ptr<f64>, n: i32, f: (f64) -> f64) -> ptr<f64>` | f64 primitives |
| `reduce_f64` | `(arr: ptr<f64>, n: i32, init: f64, f: (f64, f64) -> f64) -> f64` | - |
| `scan_f64` | `(arr: ptr<f64>, n: i32, init: f64, f: (f64, f64) -> f64) -> ptr<f64>` | - |
| `zip_with_f64` | `(a: ptr<f64>, b: ptr<f64>, n: i32, f: (f64, f64) -> f64) -> ptr<f64>` | - |
| `scale_f64` | `(arr: ptr<f64>, n: i32, gain: f64) -> ptr<f64>` | - |
| `sum_f64` | `(arr: ptr<f64>, n: i32) -> f64` | - |
| `dot_f64` | `(a: ptr<f64>, b: ptr<f64>, n: i32) -> f64` | - |

### `dynamics/attractor.flow`

Attractors & nonlinear flows (indexed vector fields + RK4) Import: import "stdlib/dynamics/attractor.flow"

*No `export` items found (internal / extern-only module).*

### `dynamics/core.flow`

Dynamical system DSL types (declarative struct syntax) Import: import "stdlib/dynamics/core.flow"

*No `export` items found (internal / extern-only module).*

### `dynamics/ga.flow`

Genetic algorithm for feedback gain search Import: import "stdlib/dynamics/ga.flow"

*No `export` items found (internal / extern-only module).*

### `dynamics/ga_analysis.flow`

GA + dynamical systems unified analysis Import: import "stdlib/dynamics/ga_analysis.flow"

*No `export` items found (internal / extern-only module).*

### `dynamics/gramian.flow`

Controllability / observability Gramians (finite & infinite horizon) Import: import "stdlib/dynamics/gramian.flow"

*No `export` items found (internal / extern-only module).*

### `dynamics/linalg.flow`

Dynamics linear algebra (f64, caller-provided buffers) Import: import "stdlib/dynamics/linalg.flow"

*No `export` items found (internal / extern-only module).*

### `dynamics/lqr.flow`

Discrete LQR helpers (pattern-adoption #162). Scalar-input (m=1) discrete Riccati fixed-point for n <= 8. Prefer this over private mini-linalg in apps until LAPACK DARE lands.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `dlqr_diag_q_scalar_u` | `( ad: ptr<f64>, bd: ptr<f64>, q_diag: ptr<f64>, r: f64, n: i32, k_out: ptr<f64>, max_iter: i32 ) -> i32` | Discrete LQR for Ad (n×n), Bd (n×1), diagonal Q, scalar R. Writes gain row K into k_out (length n); control law u = -K x. Returns iteration count on success, or -1 if n out of range / no converge. |
| `lqr_diag_q` | `(ad: ptr<f64>, bd: ptr<f64>, q_diag: ptr<f64>, r: f64, n: i32, k_out: ptr<f64>, max_iter: i32) -> i32` | Alias matching pattern-adoption sketch naming. |

### `dynamics/pde.flow`

PDE helpers (pattern-adoption #163). Stdlib MVP for field evolution without `field` / `boundary` grammar yet. Import: import "stdlib/dynamics/pde.flow"

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `laplacian_1d_at` | `(u: ptr<f64>, i: i32, dx: f64) -> f64` | Second difference at interior index i: (u[i-1] - 2 u[i] + u[i+1]) / dx^2. Caller must ensure 0 < i < n-1. |
| `laplacian_1d` | `(u: ptr<f64>, out: ptr<f64>, n: i32, dx: f64) -> void` | Write laplacian into out for interior cells; out[0] and out[n-1] set to 0. |
| `heat_euler_step_1d` | `( u: ptr<f64>, next: ptr<f64>, n: i32, r: f64, left_bc: f64, right_bc: f64 ) -> void` | One explicit Euler heat step with Dirichlet ends: next[i] = u[i] + r * (u[i-1] - 2 u[i] + u[i+1])   for interior next[0] = left_bc, next[n-1] = right_bc where r = alpha * dt / dx^2 (stable for r <= 0.5 on a unit grid). |
| `field_copy_1d` | `(src: ptr<f64>, dst: ptr<f64>, n: i32) -> void` | Copy n samples from src into dst. |
| `heat_euler_step_csr` | `( u: ptr<f64>, next: ptr<f64>, n: i32, r: f64, row_ptrs: ptr<i32>, col_indices: ptr<i32>, weights: ptr<f64> ) -> void` | Graph field evolution on an irregular neighbor network (CSR format). Computes: next[i] = u[i] + r * sum_{j in N(i)} w_ij * (u[j] - u[i]) If weights is null, w_ij = 1.0 is assumed. Boundaries: This operator is purely defined over the adjacency provided. |
| `heat_euler_step_csr_ordered_inplace` | `( field: ptr<f64>, scratch: ptr<f64>, n: i32, rate: f64, dt: f64, row_ptrs: ptr<i32>, col_indices: ptr<i32>, first_node: i32 ) -> void` | In-place, order-preserving diffusion over CSR adjacency. field and scratch must be distinct buffers. The active field indices are first_node .. first_node + n - 1, and col_indices stores field indices in that same index space (not necessarily zero-based). |

### `dynamics/portrait.flow`

Phase-portrait trail helpers (pattern-adoption #165). Ring-buffer + project helpers until `represent phase_portrait` lowers. Import: import "stdlib/dynamics/portrait.flow"

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `trail_push_2d` | `( xs: ptr<f64>, zs: ptr<f64>, capacity: i32, head: ptr<i32>, count: ptr<i32>, x: f64, z: f64 ) -> void` | Push (x, z) into a fixed-capacity ring. Updates head/count in place via ptrs. xs/zs must each have length >= capacity. |
| `trail_index` | `(head: i32, count: i32, capacity: i32, i: i32) -> i32` | Oldest→newest index for draw order: i in 0..count maps to ring slot. |
| `project_axis` | `(v: f64, vmin: f64, vmax: f64, width: i32, pad: i32) -> i32` | Linear map from world v in [vmin, xmax] to pixel in [pad, width-pad). vmin>vmax is allowed (inverted axis, e.g. screen y). |

### `dynamics/schur_lattice.flow`

Schur / lattice / orthogonal-colligation route for all-pass synthesis Import: import "stdlib/dynamics/schur_lattice.flow"

*No `export` items found (internal / extern-only module).*

### `dynamics/state_space.flow`

State-space simulation, controllability, transformations Import: import "stdlib/dynamics/state_space.flow"

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `state_step` | `(sys: DynamicalSystem, x: ptr<f64>, u: ptr<f64>, x_next: ptr<f64>) -> void` | One discrete step: x_next = A x + B u. |
| `plant_step` | `(sys: DynamicalSystem, x: ptr<f64>, u: ptr<f64>, x_next: ptr<f64>) -> void` | Alias matching pattern-adoption naming (`plant.step` surface). |

### `dynamics/wfc.flow`

Wave Function Collapse (constraint propagation on tile grids) Import: import "stdlib/dynamics/wfc.flow"

*No `export` items found (internal / extern-only module).*

### `dynamics/wfc_ga_coupling.flow`

GA + WFC coupled guidance for state-space evolution Import: import "stdlib/dynamics/wfc_ga_coupling.flow"

*No `export` items found (internal / extern-only module).*

### `dynamics.flow`

Flow Dynamical Systems Standard Library  Declarative DSL via structs (no new keywords required):

*No `export` items found (internal / extern-only module).*

### `experiment.flow`

experiment: running behavioural and psychophysical experiments in Flow.  The case for compiling an experiment rather than interpreting it is narrow

**Structs:** `XpOnset`, `XpResponse`

**Constants:**

- `XP_KEY_A: i32`
- `XP_KEY_S: i32`
- `XP_KEY_D: i32`
- `XP_KEY_F: i32`
- `XP_KEY_Z: i32`
- `XP_KEY_X: i32`
- `XP_KEY_C: i32`
- `XP_KEY_V: i32`
- `XP_KEY_B: i32`
- `XP_KEY_1: i32`
- `XP_KEY_2: i32`
- `XP_KEY_3: i32`
- `XP_KEY_4: i32`
- `XP_KEY_J: i32`
- `XP_KEY_K: i32`
- `XP_KEY_L: i32`
- `XP_KEY_M: i32`
- `XP_KEY_N: i32`
- `XP_KEY_RETURN: i32`
- `XP_KEY_SPACE: i32`
- `XP_FIXATION: i32`
- `XP_STIMULUS: i32`
- `XP_FEEDBACK: i32`
- `XP_DONE: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `xp_now_ns` | `() -> i64` | Nanoseconds on the monotonic clock. Never goes backwards, unaffected by NTP steps or the user changing the system time mid-session. |
| `xp_ms_to_ns` | `(ms: f64) -> i64` | - |
| `xp_ns_to_ms` | `(ns: i64) -> f64` | - |
| `xp_ns_to_us` | `(ns: i64) -> f64` | - |
| `xp_clock_resolution_ns` | `(samples: i32) -> i64` | Smallest nonzero clock increment observed over `samples` back-to-back reads. This is the floor on reaction-time resolution: an RT cannot be reported finer than the clock can tick. |
| `xp_refresh_set` | `(hz: f64) -> void` | Nominal display refresh, used by xp_align_to_frame. This is what the display is *told* to be; nothing here verifies it against the panel. |
| `xp_refresh_hz_get` | `() -> f64` | - |
| `xp_frame_ns` | `() -> i64` | - |
| `xp_epoch_mark` | `() -> i64` | Start of the frame grid. Call once, after the window is up. |
| `xp_align_to_frame` | `(t_ns: i64) -> i64` | Round a target time up to the next nominal refresh boundary. Without a vsync callback this is a grid, not a guarantee; see the honesty section of docs/library/experiments.md. |
| `xp_onset_reset` | `() -> void` | - |
| `xp_onset_n` | `() -> i32` | - |
| `xp_onset_mean_us` | `() -> f64` | - |
| `xp_onset_sd_us` | `() -> f64` | - |
| `xp_onset_worst_us` | `() -> f64` | Worst absolute onset error seen since the last reset. This is the number a reviewer should be shown, rather than the mean. |
| `xp_onset_last_us` | `() -> f64` | - |
| `xp_wait_until` | `(target_ns: i64) -> i64` | Sleep coarsely, then spin, until the monotonic clock reaches target_ns. Handing the last two milliseconds to a spin loop is the whole trick: the scheduler will not wake a thread to better than about a millisecond, and a millisecond is six percent of a 60 Hz frame. |
| `xp_present_at` | `(target_ns: i64) -> XpOnset` | Wait for the target instant and count the miss against the onset statistics. Call this immediately before drawing, so the returned error is the onset error of the frame you are about to present. Use xp_wait_until instead for waits that are not stimulus onsets (frame pacing, inter-block pauses), so |
| `xp_seed` | `(seed: u32) -> u32` | - |
| `xp_seed_of_record` | `() -> u32` | The seed that was actually installed. Log it with the data; an experiment whose randomisation cannot be regenerated is not reproducible. |
| `xp_rand` | `() -> f64` | - |
| `xp_rand_int` | `(n: i32) -> i32` | - |
| `xp_rand_normal` | `() -> f64` | - |
| `xp_rand_exp` | `(mean: f64) -> f64` | - |
| `xp_ex_gaussian` | `(mu: f64, sigma: f64, tau: f64) -> f64` | Ex-Gaussian reaction time: Gaussian(mu, sigma) plus Exponential(tau). This is the standard descriptive RT distribution (Ratcliff 1979); tau supplies the right tail that a plain Gaussian cannot. |
| `xp_design_reset` | `() -> void` | - |
| `xp_factor` | `(levels: i32) -> i32` | Add a factor with `levels` levels. Returns its index, or -1 if the design is already full. Level codes are 0 .. levels-1 throughout. |
| `xp_nfactors` | `() -> i32` | - |
| `xp_nlevels` | `(factor: i32) -> i32` | - |
| `xp_design_build` | `(reps: i32) -> i32` | Cross every factor with every other, `reps` times. Trials come out in systematic order; call xp_shuffle to randomise. Returns the trial count, or -1 if the design does not fit. |
| `xp_ntrials` | `() -> i32` | - |
| `xp_ncells` | `() -> i32` | - |
| `xp_level` | `(pos: i32, factor: i32) -> i32` | Level of `factor` on the trial presented at position `pos`. |
| `xp_cell` | `(pos: i32) -> i32` | Cell index (the position in the systematic cross) of the trial at `pos`. |
| `xp_blocks` | `(n: i32) -> bool` | Split the trial list into n equal blocks. Returns false if the trial count does not divide evenly, because a ragged last block quietly unbalances a design and that should be an error rather than a rounding. |
| `xp_nblocks_get` | `() -> i32` | - |
| `xp_block_of` | `(pos: i32) -> i32` | - |
| `xp_practice` | `(n: i32) -> void` | Mark the first n positions as practice. They are presented and logged like any other trial; the analysis is expected to drop them. |
| `xp_is_practice` | `(pos: i32) -> bool` | - |
| `xp_npractice_get` | `() -> i32` | - |
| `xp_shuffle` | `(seed: u32) -> u32` | Fisher-Yates over the whole presentation order. The seed is stored and returned so it can go in the data file and regenerate the exact sequence. |
| `xp_shuffle_within_blocks` | `(seed: u32) -> u32` | Shuffle within each block, so the block structure survives randomisation. |
| `xp_shuffle_seed_get` | `() -> u32` | - |
| `xp_latin` | `(n: i32, row: i32, pos: i32) -> i32` | Balanced Latin square (Williams design): condition to run at position `pos` for the participant in row `row`, with `n` conditions. Every condition appears once per row and once per column, and for even n every ordered pair of conditions is immediately adjacent exactly once, which |
| `xp_latin_balanced` | `(n: i32) -> bool` | - |
| `xp_response_miss` | `(timeout_ms: f64, onset_err_us: f64) -> XpResponse` | - |
| `xp_response_make` | `(key: i32, rt_ms: f64, expected: i32, onset_err_us: f64) -> XpResponse` | - |
| `xp_isi_ns` | `(min_ms: f64, jitter_ms: f64) -> i64` | Fixation duration is jittered so the participant cannot use a rhythm to predict onset, which is the single most common way an RT effect leaks away. |
| `xp_trial_begin` | `(fix_ms: f64, jitter_ms: f64, timeout_ms: f64, feedback_ms: f64, expected: i32) -> void` | - |
| `xp_trial_state` | `() -> i32` | - |
| `xp_trial_onset_ns` | `() -> i64` | - |
| `xp_trial_result` | `() -> XpResponse` | - |
| `xp_trial_poll` | `(g: Gfx, k0: i32, k1: i32, k2: i32, k3: i32) -> i32` | Call once per frame, after gfx_poll and before drawing. Returns the state to draw. The stimulus onset time is stamped on the first frame in which the state is XP_STIMULUS, which is the frame the caller then draws and presents; the residual is the present-to-photon latency, which software |
| `xp_response_sim` | `(onset: XpOnset, key: i32, rt_ms: f64, expected: i32, timeout_ms: f64) -> XpResponse` | Simulated participant. The presentation wait is real, so onset_err_us is a real measurement of this machine; the key and the RT come from the caller's responder model. Nothing here pretends a finger was involved. |
| `xp_fmt_reset` | `() -> void` | - |
| `xp_fmt_str` | `(s: string) -> void` | - |
| `xp_fmt_i32` | `(v: i32) -> void` | - |
| `xp_fmt_f64` | `(v: f64, decimals: i32) -> void` | Fixed-point, `decimals` places, round-half-up with carry. Written out here rather than handed to printf so a CSV row is byte-identical everywhere. |
| `xp_fmt_len` | `() -> i32` | - |
| `xp_mkdir_for` | `(dir: string) -> bool` | Create the directory a path lives in, walking each `/`-separated prefix so it behaves like `mkdir -p`. An existing directory counts as success. This calls mkdir(2) rather than shelling out: the transpiler emits a prototype for every extern, and a `system` prototype collides with the one |
| `xp_log_open` | `(path: string) -> bool` | Open the data file and write the header. Column set is fixed so that a reader never has to guess: unused factor columns hold -1. subject,block,trial,practice,f0,f1,f2,f3,response,rt_ms,correct,onset_err_us |
| `xp_log_is_open` | `() -> bool` | - |
| `xp_log_row` | `(subject: i32, pos: i32, resp: XpResponse) -> bool` | Write one trial. `pos` is the presentation position, so the factor levels and the block come from the design rather than from the caller restating them. |
| `xp_log_rows` | `() -> i32` | - |
| `xp_log_close` | `() -> void` | - |
| `xp_timing_write` | `(path: string, label: string) -> bool` | Write the timing report. Kept out of stdout on purpose: these numbers are a property of the machine and the run, and stdout has to stay byte-identical for the CI gate. Returns false if the file could not be written. |
| `xp_fixation` | `(g: Gfx, cx: i32, cy: i32, arm: i32, thick: i32, r: i32, gr: i32, b: i32) -> void` | A fixation cross: two bars, centred, drawn in one call so every paradigm gets the same one. |
| `xp_center_text` | `(g: Gfx, cx: i32, y: i32, s: string, scale: i32, r: i32, gr: i32, b: i32) -> void` | - |
| `xp_instruction_panel` | `(g: Gfx, w: i32, h: i32, title: string) -> void` | Instruction screen scaffolding: a panel, a title, then numbered lines the caller adds with xp_instruction_line. |
| `xp_instruction_line` | `(g: Gfx, x: i32, y: i32, s: string, r: i32, gr: i32, b: i32) -> void` | - |
| `xp_progress` | `(g: Gfx, x: i32, y: i32, w: i32, h: i32, done: i32, total: i32) -> void` | Progress bar over the block: filled fraction is trials done over total. |
| `xp_feedback_bar` | `(g: Gfx, cx: i32, y: i32, w: i32, h: i32, resp: XpResponse) -> void` | Correct / incorrect / too-slow feedback, as a coloured bar under fixation. |

### `fixed_point.flow`

Fixed point math operations (Q format)

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `q16_16_from_i32` | `(val: i32) -> Q16_16` | - |
| `q16_16_to_i32` | `(val: Q16_16) -> i32` | - |
| `q16_16_add` | `(a: Q16_16, b: Q16_16) -> Q16_16` | - |
| `q16_16_sub` | `(a: Q16_16, b: Q16_16) -> Q16_16` | - |
| `q16_16_mul` | `(a: Q16_16, b: Q16_16) -> Q16_16` | - |
| `q16_16_div` | `(a: Q16_16, b: Q16_16) -> Q16_16` | - |
| `q8_24_from_i32` | `(val: i32) -> Q8_24` | - |
| `q8_24_to_i32` | `(val: Q8_24) -> i32` | - |
| `q8_24_add` | `(a: Q8_24, b: Q8_24) -> Q8_24` | - |
| `q8_24_sub` | `(a: Q8_24, b: Q8_24) -> Q8_24` | - |
| `q8_24_mul` | `(a: Q8_24, b: Q8_24) -> Q8_24` | - |
| `q8_24_div` | `(a: Q8_24, b: Q8_24) -> Q8_24` | - |

### `float_format.flow`

std.float_format: f64 to text with a chosen number of digits.  float_fixed(v, digits, buf, cap)        3.14159 with 2 is "3.14"

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `float_fixed` | `(v: f64, digits: i32, buf: ptr<u8>, cap: i32) -> i32` | `digits` digits after the point, from 0 to 1074. |
| `float_significant` | `(v: f64, digits: i32, buf: ptr<u8>, cap: i32) -> i32` | `digits` significant digits, from 1 to 1074. An exponent is written when the number is under 0.0001 or has more digits before the point than that. |
| `float_hex` | `(v: f64, buf: ptr<u8>, cap: i32) -> i32` | Hexadecimal, which strtod reads back to the same double. |

### `float_parse.flow`

std.float_parse: decimal text to f64, correctly rounded.  float_parse(p, out)       reads the number at the start of the span p,

**Structs:** `F64Parse`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `float_pow5_word` | `(i: i32) -> u64` | Word i of the table of powers of five, for the test that checks it. |
| `float_bits_from_decimal` | `(w: u64, q: i64) -> u64` | The bits of the double nearest w * 10^q, sign clear. w is at most 19 digits. |
| `float_line_end` | `(p: span<u8>) -> i64` | - |
| `float_parse_span` | `(p: span<u8>, out: ptr<f64>) -> bool` | - |
| `float_parse` | `(p: span<u8>, out: ptr<f64>) -> i64` | - |
| `parse_f64_bytes` | `(p: span<u8>) -> F64Parse` | ok when p is one number and nothing else. |
| `parse_f64` | `(s: string) -> F64Parse` | ok when the string is one number and nothing else. |

### `fmm2d.flow`

fmm2d: Carrier-Greengard-Rokhlin adaptive Fast Multipole Method in 2D.  Implements the analytic apparatus of

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `fmm2d_configure` | `(p: i32, s: i32) -> void` | - |
| `fmm2d_set_particles` | `(n: i32, x: ptr<f64>, y: ptr<f64>, q: ptr<f64>) -> bool` | - |
| `fmm2d_evaluate` | `() -> bool` | - |
| `fmm2d_direct_evaluate` | `() -> bool` | - |
| `fmm2d_rel_field_error` | `() -> f64` | Paper-style relative field error: \|\|E_fmm - E_dir\|\|_2 / \|\|E_dir\|\|_2 |
| `fmm2d_max_rel_error` | `() -> f64` | - |
| `fmm2d_potential` | `(i: i32) -> f64` | - |
| `fmm2d_ex` | `(i: i32) -> f64` | - |
| `fmm2d_ey` | `(i: i32) -> f64` | - |
| `fmm2d_nboxes` | `() -> i32` | - |
| `fmm2d_nleaves` | `() -> i32` | - |
| `fmm2d_max_level` | `() -> i32` | - |
| `fmm2d_time_ms` | `() -> f64` | - |
| `fmm2d_direct_time_ms` | `() -> f64` | - |
| `fmm2d_m2l_count` | `() -> f64` | - |
| `fmm2d_p2p_count` | `() -> f64` | - |
| `fmm2d_box_cx` | `(b: i32) -> f64` | - |
| `fmm2d_box_cy` | `(b: i32) -> f64` | - |
| `fmm2d_box_h` | `(b: i32) -> f64` | - |
| `fmm2d_box_half` | `(b: i32) -> f64` | - |
| `fmm2d_box_leaf` | `(b: i32) -> i32` | - |
| `fmm2d_box_level` | `(b: i32) -> i32` | - |
| `fmm2d_particle_x` | `(i: i32) -> f64` | - |
| `fmm2d_particle_y` | `(i: i32) -> f64` | - |
| `fmm2d_particle_q` | `(i: i32) -> f64` | - |
| `fmm2d_n` | `() -> i32` | - |
| `fmm2d_p` | `() -> i32` | - |
| `fmm2d_s` | `() -> i32` | - |

### `font.flow`

Bitmap font: 5x7 glyphs for printable ASCII (32..126).  Renderer-agnostic on purpose. This module only answers "which pixels are lit

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `font_char_width` | `() -> i32` | - |
| `font_char_height` | `() -> i32` | - |
| `font_glyph_row` | `(ch: i32, row: i32) -> u8` | Row bit pattern for `ch` at `row` (0..6). Unknown characters render blank. |
| `font_pixel` | `(ch: i32, col: i32, row: i32) -> bool` | True when the glyph for `ch` lights the pixel at (col, row). |
| `font_text_width` | `(s: string, scale: i32) -> i32` | Width in pixels of `s` drawn at `scale`, including one blank column between characters (no trailing gap). |
| `font_text_height` | `(scale: i32) -> i32` | - |
| `font_int_width` | `(n: i32, scale: i32) -> i32` | Digits needed to render `n` (a lone minus sign counts as one). |

### `fsm.flow`

Finite State Machine (FSM) primitives.  Provides deterministic state transitions, event dispatching,

**Structs:** `FsmTransition`, `StateMachine`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `fsm_new` | `(initial_state: i32) -> StateMachine` | - |
| `fsm_free` | `(fsm: ptr<StateMachine>) -> void` | - |
| `fsm_add_transition` | `( fsm: ptr<StateMachine>, from_state: i32, event: i32, to_state: i32 ) -> bool` | - |
| `fsm_can_trigger` | `(fsm: ptr<StateMachine>, event: i32) -> bool` | - |
| `fsm_trigger` | `(fsm: ptr<StateMachine>, event: i32) -> bool` | - |
| `fsm_reset` | `(fsm: ptr<StateMachine>) -> void` | - |
| `fsm_current_state` | `(fsm: ptr<StateMachine>) -> i32` | - |
| `fsm_previous_state` | `(fsm: ptr<StateMachine>) -> i32` | - |

### `gfx.flow`

gfx: explicit native graphics API (macOS / Linux SDL2 / Windows)  Backend: runtime/gfx_macos.m, runtime/gfx_linux.c, runtime/gfx_windows.c

**Constants:**

- `GFX_RESIZABLE: i32`
- `CURSOR_ARROW: i32`
- `CURSOR_HAND: i32`
- `CURSOR_CROSSHAIR: i32`
- `CURSOR_RESIZE_H: i32`
- `CURSOR_RESIZE_V: i32`
- `CURSOR_GRAB: i32`
- `CURSOR_GRABBING: i32`
- `CURSOR_TEXT: i32`
- `TEXT_REGULAR: i32`
- `TEXT_MEDIUM: i32`
- `TEXT_SEMIBOLD: i32`
- `TEXT_BOLD: i32`
- `TEXT_TABULAR: i32`
- `TEXT_MONO: i32`
- `TEXT_TRACKED: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gfx_open` | `(w: i32, h: i32, title: string) -> Gfx` | - |
| `gfx_close` | `(g: Gfx) -> void` | - |
| `gfx_poll` | `(g: Gfx) -> void` | - |
| `gfx_should_close` | `(g: Gfx) -> bool` | - |
| `gfx_key_down` | `(g: Gfx, keycode: i32) -> bool` | - |
| `gfx_clear` | `(g: Gfx, r: i32, g2: i32, b: i32) -> void` | - |
| `gfx_fill_rect` | `(g: Gfx, x: i32, y: i32, w: i32, h: i32, r: i32, g2: i32, b: i32) -> void` | - |
| `gfx_text` | `(g: Gfx, x: i32, y: i32, text: string, size: i32, r: i32, g2: i32, b: i32) -> void` | Native platform text. The macOS backend uses CoreText/SF Pro; other backends provide a link-compatible fallback. |
| `gfx_blit_rgb` | `(g: Gfx, x: i32, y: i32, w: i32, h: i32, src: ptr<u8>) -> void` | Blit a packed RGB8 buffer (w*h*3 bytes, row-major) at (x, y). Per-pixel fields (particle sands, software rasterizers, image filters) should build a buffer and blit it once per frame. A fill_rect per pixel is tens of thousands of calls a frame and will not keep up. |
| `gfx_blit_rgb_region` | `(g: Gfx, src: ptr<u8>, src_w: i32, x: i32, y: i32, w: i32, h: i32) -> void` | Copy only the rectangle (x, y, w, h) of src, a packed RGB8 canvas src_w pixels wide that covers the whole framebuffer. |
| `gfx_present` | `(g: Gfx) -> void` | - |
| `gfx_text_input` | `(g: Gfx, out: ptr<u8>, cap: i32) -> i32` | The text typed and pasted since the last call, as UTF-8, up to cap bytes into out. Byte 8 is a backspace. It follows the keyboard layout. Input methods that compose one character over several keys are not read. The number of bytes written. |
| `gfx_frame_pump` | `(g: Gfx) -> bool` | Poll events; return false if the window should close or Esc is down. |
| `gfx_run` | `(g: Gfx, max_frames: i32) -> i32` | Run up to max_frames, calling user-defined flow_gfx_frame(ctx, frame) each tick. Returns the number of frames completed. Requires linking the gfx runtime. |
| `gfx_time_ms` | `(g: Gfx) -> f64` | Milliseconds since the window opened. The clock lives on the gfx ABI rather than in stdlib/time.flow because it has to mean the right thing in every build mode, and the backends disagree on purpose: |
| `gfx_wait_frame` | `(g: Gfx, target_fps: i32) -> void` | Sleep out the remainder of the current frame at target_fps. There is no vsync on the native paths, so without this a demo runs as fast as the machine allows and its speed becomes hardware-dependent. No-op in the recorder (which should run flat out) and in the browser (where present |
| `gfx_mouse` | `(g: Gfx) -> Mouse` | - |
| `gfx_mouse_x` | `(g: Gfx) -> i32` | - |
| `gfx_mouse_y` | `(g: Gfx) -> i32` | - |
| `gfx_mouse_down` | `(g: Gfx, button: i32) -> bool` | button: 0 = left, 1 = right, 2 = middle |
| `gfx_mouse_wheel` | `(g: Gfx) -> i32` | Cumulative scroll total. Diff against your own previous value. |
| `gfx_open_hidpi` | `(w: i32, h: i32, title: string, flags: i32) -> Gfx` | A window of w x h points with a framebuffer in device pixels. flags: GFX_RESIZABLE. |
| `gfx_maximize` | `(g: Gfx) -> void` | Grows the window to the usable area of its screen (the visible frame on macOS, maximized under SDL; nothing in the recorder or the browser). A HiDPI framebuffer follows the new size. |
| `gfx_set_present_hook` | `(g: Gfx, present: ptr<void>, wait: ptr<void>) -> void` | A program with its own Metal renderer hands the window its present function (C: int32_t present(void *layer, const uint8_t *rgb, const uint8_t *overlay, int32_t w, int32_t h, uint64_t overlay_version, int32_t has_overlay, int32_t x0, int32_t y0, int32_t x1, int32_t y1), 1 when it drew the frame) |
| `gfx_metrics` | `(g: Gfx) -> GfxMetrics` | Framebuffer width and height in pixels, pixels per point, and a generation that changes on reallocation. |
| `gfx_cursor` | `(g: Gfx, kind: i32) -> void` | Set the mouse cursor to one of the CURSOR_* shapes. |
| `gfx_text_ex` | `(g: Gfx, x: i32, baseline: i32, text: string, size: i32, rgb: i32, style: i32) -> i32` | System-font text on a baseline, size in pixels, colour 0xRRGGBB and TEXT_* style, returning its width. |
| `gfx_text_width` | `(g: Gfx, text: string, size: i32, style: i32) -> i32` | Width in pixels that gfx_text_ex would advance, without drawing. |

### `gfx_gpu.flow`

gfx_gpu: the GPU present of a native gfx window (macOS)  A program that draws its frame on the CPU and hands it over with gfx_blit_rgb

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gfx_present_gpu` | `(g: Gfx, on: bool) -> bool` | Present on the GPU: full-size frames from gfx_blit_rgb in a gfx_open_hidpi window go to the screen through the window's own Metal present, with what was drawn over them as an overlay, in place of the CPU copy. True when it is in place. False when the platform has no such path (it is macOS only), there |
| `gfx_gpu_frames` | `(g: Gfx) -> i32` | Frames the GPU present has put on screen since the program started. |

### `gif.flow`

GIF89a animated encoder, pure Flow. Writes an infinite-loop animation with a fixed 256-color global palette and correct GIF-variant LZW compression. Only libc file I/O and malloc/free cross the FFI line.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gif_map_rgb` | `(r: i32, g: i32, b: i32) -> i32` | Nearest palette index for a 24-bit color, integer math only: quantize to the cube, then let one of the 4 grays win when it is strictly closer. |
| `gif_begin` | `(path: string, width: i32, height: i32, delay_cs: i32) -> i32` | Opens `path` and writes the GIF89a header, logical screen descriptor, global color table, and a NETSCAPE2.0 infinite-loop extension. `delay_cs` is the per-frame delay in centiseconds. Returns 0 on success. |
| `gif_add_frame_rgb` | `(pixels: ptr<u8>, width: i32, height: i32) -> i32` | Adds one full frame. `pixels` is RGB24, row-major, width*height*3 bytes. Dimensions must match gif_begin. Returns 0 on success. |
| `gif_begin_palette` | `(path: string, width: i32, height: i32, pal: ptr<u8>, ncolors: i32) -> i32` | Opens `path` and writes the header, a global colour table from `pal` (`ncolors` RGB triples, 1..256, padded with black to a power of two) and a NETSCAPE2.0 infinite-loop extension. Frames then go through gif_add_frame_indexed. Returns 0 on success. |
| `gif_add_frame_indexed` | `(idx: ptr<u8>, width: i32, height: i32, x: i32, y: i32, fw: i32, fh: i32, delay_cs: i32, disposal: i32, transparent: i32) -> i32` | Adds one frame from `idx`: palette indices for the whole canvas, row-major. Only the fw x fh rectangle at (x, y) is stored. Delay in centiseconds; disposal is the GIF method (0..3); `transparent` is an index or -1. Returns 0 on success. |
| `gif_end` | `() -> i32` | Writes the trailer and closes the file. Returns 0 on success. |

### `gpu_cpu.flow`

std.gpu_cpu: run @gpu kernels on the CPU with workgroups, barriers and workgroup memory (#1885).

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_cpu_launch` | `(body: ptr<void>, env: ptr<void>, groups_x: i32, groups_y: i32, groups_z: i32, local_x: i32, local_y: i32, local_z: i32) -> i32` | Run `body(env)` once per work-item of a groups_x x groups_y x groups_z grid of local_x x local_y x local_z workgroups. Returns 0, 1 for a bad size (above 1024 work-items a group) or a nested launch, 2 for a barrier that not every work-item of a group reached. |
| `gpu_mma_m8n8k16_s8` | `(a: i32, b: i32, c0: i32, c1: i32, j: i32) -> i32` | One warp's mma.sync m8n8k16 s8 (see gpu_mma_m8n8k16_s8 in compiler/src/mlirgen.flow): each lane posts its A and B fragments, waits for the workgroup, computes its D element j from the warp's fragments in PTX's layout, and waits again so the next call cannot overwrite them first. |
| `gpu_f16x2` | `(lo: f32, hi: f32) -> i32` | lo and hi rounded to f16 (to nearest, ties to even), packed with lo in the low 16 bits: one register of an f16 mma fragment. |
| `gpu_f16` | `(v: i32, j: i32) -> f32` | The f16 in half j of v (0 low, 1 high), widened to f32 exactly. |
| `gpu_mma_m16n8k8_f16` | `(a0: i32, a1: i32, b: i32, c0: f32, c1: f32, c2: f32, c3: f32, j: i32) -> f32` | One warp's mma.sync m16n8k8 f32.f16.f16.f32 (see gpu_mma_m16n8k8_f16 in compiler/src/mlirgen.flow): D element j of this lane. The eight products are exact in f32; here they and c are summed in double and rounded once. A T4 rounds its partial sums, so its D can be 1 ulp from this one. |
| `gpu_local_id` | `() -> i32` | - |
| `gpu_local_id_x` | `() -> i32` | - |
| `gpu_local_id_y` | `() -> i32` | - |
| `gpu_local_id_z` | `() -> i32` | - |
| `gpu_block_id` | `() -> i32` | - |
| `gpu_block_id_x` | `() -> i32` | - |
| `gpu_block_id_y` | `() -> i32` | - |
| `gpu_block_id_z` | `() -> i32` | - |
| `gpu_block_size` | `() -> i32` | - |
| `gpu_block_size_x` | `() -> i32` | - |
| `gpu_block_size_y` | `() -> i32` | - |
| `gpu_block_size_z` | `() -> i32` | - |
| `gpu_grid_size` | `() -> i32` | - |
| `gpu_grid_size_x` | `() -> i32` | - |
| `gpu_grid_size_y` | `() -> i32` | - |
| `gpu_grid_size_z` | `() -> i32` | - |
| `gpu_thread_id` | `() -> i32` | - |
| `gpu_thread_id_x` | `() -> i32` | - |
| `gpu_thread_id_y` | `() -> i32` | - |
| `gpu_thread_id_z` | `() -> i32` | - |
| `gpu_barrier` | `() -> void` | - |

### `gpu_gradients.flow`

GPU gradient kernels (manual reverse-mode building blocks)  These are elementwise backward kernels for ML training on GPU, not a

*No `export` items found (internal / extern-only module).*

### `gpu_graph.flow`

Typed render/compute graph (issue #812)

**Structs:** `GpuDim3`, `GpuGraphResource`, `GpuBinding`, `GpuPass`, `GpuPingPong`, `GpuDep`, `GpuGraph`, `GpuGraphError`

**Constants:**

- `GPU_RES_STORAGE_BUFFER: i32`
- `GPU_RES_STORAGE_TEXTURE: i32`
- `GPU_GRAPH_ACCESS_READ: i32`
- `GPU_GRAPH_ACCESS_WRITE: i32`
- `GPU_GRAPH_ACCESS_READ_WRITE: i32`
- `GPU_LIFE_PERSISTENT: i32`
- `GPU_LIFE_TRANSIENT: i32`
- `GPU_GRAPH_FMT_NONE: i32`
- `GPU_GRAPH_FMT_R32FLOAT: i32`
- `GPU_GRAPH_FMT_RG32FLOAT: i32`
- `GPU_GRAPH_FMT_RGBA16FLOAT: i32`
- `GPU_GRAPH_FMT_RGBA8UNORM: i32`
- `GPU_DIM_BUFFER: i32`
- `GPU_DIM_1D: i32`
- `GPU_DIM_2D: i32`
- `GPU_DIM_3D: i32`
- `GPU_PASS_COMPUTE: i32`
- `GPU_PASS_RENDER: i32`
- `GPU_HAZARD_STRICT: i32`
- `GPU_HAZARD_ALLOW_FEEDBACK: i32`
- `GPU_GRAPH_OK: i32`
- `GPU_GRAPH_ERR_CONFLICTING_BINDING: i32`
- `GPU_GRAPH_ERR_SAME_PASS_RW: i32`
- `GPU_GRAPH_ERR_PINGPONG_ALIAS: i32`
- `GPU_GRAPH_ERR_BAD_ACCESS: i32`
- `GPU_GRAPH_ERR_WORKGROUP: i32`
- `GPU_GRAPH_ERR_FULL: i32`
- `GPU_GRAPH_ERR_UNKNOWN_RESOURCE: i32`
- `GPU_GRAPH_ERR_TRANSIENT: i32`
- `GPU_GRAPH_ERR_BARRIER: i32`
- `GPU_GRAPH_ERR_INVALID_RESOURCE: i32`
- `GPU_GRAPH_MAX_RESOURCES: i32`
- `GPU_GRAPH_MAX_PASSES: i32`
- `GPU_GRAPH_MAX_BINDINGS: i32`
- `GPU_GRAPH_MAX_PINGPONG: i32`
- `GPU_GRAPH_MAX_DEPS: i32`
- `GPU_GRAPH_MAX_WG_THREADS: i32`
- `GPU_GRAPH_MAX_WG_BYTES: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_dim3` | `(x: i32, y: i32, z: i32) -> GpuDim3` | - |
| `gpu_dim3_1` | `(x: i32) -> GpuDim3` | - |
| `gpu_graph_ok` | `() -> GpuGraphError` | - |
| `gpu_graph_error_name` | `(code: i32) -> string` | - |
| `gpu_graph_new` | `() -> GpuGraph` | - |
| `gpu_access_has_read` | `(usage: i32) -> bool` | - |
| `gpu_access_has_write` | `(usage: i32) -> bool` | - |
| `gpu_graph_physical` | `(g: GpuGraph, resource_id: i32) -> i32` | - |
| `gpu_graph_pingpong_read_id` | `(g: GpuGraph, pp_id: i32) -> i32` | - |
| `gpu_graph_pingpong_write_id` | `(g: GpuGraph, pp_id: i32) -> i32` | - |
| `gpu_graph_add_storage_buffer` | `(g: ptr<GpuGraph>, name: string, usage: i32, lifetime: i32, bytes: i32) -> i32` | - |
| `gpu_graph_add_storage_texture` | `(g: ptr<GpuGraph>, name: string, usage: i32, lifetime: i32, format: i32, dim: i32, width: i32, height: i32, depth: i32) -> i32` | - |
| `gpu_graph_add_pingpong` | `(g: ptr<GpuGraph>, name: string, a: i32, b: i32) -> i32` | - |
| `gpu_graph_pingpong_swap` | `(g: ptr<GpuGraph>, pp_id: i32) -> i32` | - |
| `gpu_graph_add_compute` | `(g: ptr<GpuGraph>, name: string, workgroup: GpuDim3, dispatch: GpuDim3, workgroup_bytes: i32, barrier: i32) -> i32` | - |
| `gpu_graph_add_render` | `(g: ptr<GpuGraph>, name: string, draw_count: i32) -> i32` | - |
| `gpu_graph_set_iterations` | `(g: ptr<GpuGraph>, pass_id: i32, iterations: i32) -> i32` | - |
| `gpu_graph_set_feedback` | `(g: ptr<GpuGraph>, pass_id: i32) -> i32` | - |
| `gpu_graph_set_hazard_mode` | `(g: ptr<GpuGraph>, mode: i32) -> void` | - |
| `gpu_graph_bind` | `(g: ptr<GpuGraph>, pass_id: i32, resource_id: i32, usage: i32, slot: i32) -> i32` | - |
| `gpu_graph_bind_pingpong` | `(g: ptr<GpuGraph>, pass_id: i32, pp_id: i32, read_slot: i32, write_slot: i32) -> i32` | - |
| `gpu_graph_derive_deps` | `(g: ptr<GpuGraph>) -> i32` | - |
| `gpu_graph_has_dep` | `(g: GpuGraph, from_pass: i32, to_pass: i32) -> bool` | - |
| `gpu_graph_validate` | `(g: ptr<GpuGraph>) -> GpuGraphError` | - |
| `gpu_graph_access_name` | `(usage: i32) -> string` | - |
| `gpu_graph_format_wgsl` | `(format: i32) -> string` | - |
| `gpu_graph_dim_wgsl` | `(dim: i32) -> string` | - |
| `gpu_graph_dim_metal` | `(dim: i32) -> string` | - |
| `gpu_graph_metal_access` | `(usage: i32) -> string` | - |
| `gpu_graph_wgsl_binding_at` | `(res: GpuGraphResource, slot: i32, usage: i32) -> string` | - |
| `gpu_graph_metal_binding_at` | `(res: GpuGraphResource, slot: i32, usage: i32) -> string` | - |
| `gpu_graph_wgsl_workgroup` | `(wg: GpuDim3) -> string` | - |
| `gpu_graph_emit_wgsl_pass` | `(g: GpuGraph, pass_id: i32) -> string` | Missing kernels fail *closed* rather than emitting a syntactically valid no-op and falsely counting it as a supported backend implementation. |
| `gpu_graph_emit_metal_pass` | `(g: GpuGraph, pass_id: i32) -> string` | - |
| `gpu_graph_same_source_both_backends` | `(g: GpuGraph) -> bool` | Same Flow graph lowers to both backends; used by the vgpu fluid and FFT-ocean families so Metal and WebGPU share one resource/pass layout. |
| `gpu_graph_vgpu_fluid` | `() -> GpuGraph` | vgpu interactive-fluid family: splat velocity and dye, advect, curl, vorticity, divergence, pressure (Jacobi ping-pong), project, advect-dye, display. |
| `gpu_graph_vgpu_fft_ocean` | `() -> GpuGraph` | vgpu FFT-ocean family: Phillips spectrum, Stockham IFFT with workgroup memory/barriers, displacement, normals/foam, present. |
| `gpu_graph_vgpu_fft_ocean_surface` | `() -> GpuGraph` | FFT-ocean surface family shares the compute graph and presents a grid. |

### `gpu_graph_exec.flow`

Native executor for the typed GPU render/compute graph (#812).  Runs a validated GpuGraph on the host GPU: Metal on macOS

**Structs:** `GpuGraphExec`, `GpuGraphRun`

**Constants:**

- `GPU_GRAPH_EXEC_OK: i32`
- `GPU_GRAPH_EXEC_ERR_UNAVAILABLE: i32`
- `GPU_GRAPH_EXEC_ERR_INVALID: i32`
- `GPU_GRAPH_EXEC_ERR_UNSUPPORTED: i32`
- `GPU_GRAPH_EXEC_ERR_BACKEND: i32`
- `GPU_GRAPH_EXEC_ERR_ARGUMENT: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_graph_resource_byte_size` | `(g: GpuGraph, resource_id: i32) -> i64` | Byte length of a resource's raw contents, the size an upload or a resource read must use: bytes for a buffer, width * height * texel bytes for a 2D texture. 0 for an unknown id. |
| `gpu_graph_exec_available` | `() -> bool` | - |
| `gpu_graph_exec_new` | `(g: ptr<GpuGraph>) -> GpuGraphExec` | Validate the graph, allocate its resources and compile its passes. On failure the result has a null handle and a nonzero code. |
| `gpu_graph_exec_upload` | `(ex: ptr<GpuGraphExec>, resource_id: i32, src: ptr<void>, nbytes: i64) -> i32` | Replace a resource's contents with raw bytes in its layout (see gpu_graph_resource_byte_size). Returns a GPU_GRAPH_EXEC_* code. |
| `gpu_graph_exec_read_resource` | `(ex: ptr<GpuGraphExec>, resource_id: i32, dst: ptr<void>, nbytes: i64) -> i32` | Copy a resource's current raw contents to dst. |
| `gpu_graph_exec_run` | `(ex: ptr<GpuGraphExec>, width: i32, height: i32) -> GpuGraphRun` | Run every pass once (compute iterations included) and render a width x height frame. The pixels stay on the executor until gpu_graph_exec_readback copies them out. |
| `gpu_graph_exec_readback` | `(ex: ptr<GpuGraphExec>, dst: ptr<u8>, nbytes: i64) -> i32` | Copy the last frame's rgba8unorm pixels, top row first. nbytes must be width * height * 4 of the last run. |
| `gpu_graph_exec_free` | `(ex: ptr<GpuGraphExec>) -> void` | Release the device resources. The executor cannot be used afterwards. |

### `gpu_graph_export.flow`

Portable JSON bridge from Flow's validated GPU graph to a real WebGPU command-submission host. No vendor shaders are embedded here: the same Flow graph emitter builds the WGSL for each pass (#812).

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_graph_export_webgpu_json` | `(g: ptr<GpuGraph>) -> string` | Fails closed on graph errors or unimplemented backend kernels. The caller may only deliver this manifest to the browser if validation succeeded. |

### `gpu_graph_kernels.flow`

GPU bodies for vgpu-derived storage pass graphs (#812). Emitted WGSL and Metal share the same physical resource names and operation. The ocean inverse uses a correctness-first separable 64-point inverse DFT;

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_graph_body_wgsl` | `(name: string, a: string, b: string, c: string) -> string` | Supported kernels have executable shader bodies. Unknown kernels emit nothing. |
| `gpu_graph_body_metal` | `(name: string, a: string, b: string, c: string) -> string` | Supported kernels have executable shader bodies. Unknown kernels emit nothing. |

### `gpu_graph_reference.flow`

CPU reference for the built-in GPU graph kernels (#812).  gpu_graph_reference_run evaluates a validated GpuGraph on the CPU with

**Constants:**

- `GPU_GRAPH_REF_OK: i32`
- `GPU_GRAPH_REF_ERR_INVALID: i32`
- `GPU_GRAPH_REF_ERR_KERNEL: i32`
- `GPU_GRAPH_REF_ERR_ARGUMENT: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_graph_reference_run` | `(g: ptr<GpuGraph>, width: i32, height: i32, frames: i32, out: ptr<u8>) -> i32` | Run `frames` frames of the graph from zeroed resources and write the last render pass as width * height rgba8unorm pixels (top row first) to out. Returns a GPU_GRAPH_REF_* code. |

### `gpu_kernels.flow`

GPU kernels for ML workloads (Metal/CUDA codegen via @gpu) Mojo-style: annotate kernels, compile with `flow gpu <file>`

*No `export` items found (internal / extern-only module).*

### `gpu_live.flow`

gpu_live: a resident Metal host for real-time frame loops.  One device, one command queue and one shader cache live in the process.

**Constants:**

- `GL_FORMAT_NONE: i32`
- `GL_RGBA8: i32`
- `GL_BGRA8: i32`
- `GL_RGBA16F: i32`
- `GL_R32F: i32`
- `GL_RGBA32F: i32`
- `GL_R8: i32`
- `GL_DEPTH32F: i32`
- `GL_TEX_SAMPLED: i32`
- `GL_TEX_STORAGE: i32`
- `GL_USE_SHADER_WRITE: i32`
- `GL_TEX_TARGET: i32`
- `GL_TEX_STREAM: i32`
- `GL_TEX_GPU_ONLY: i32`
- `GL_VERTEX_SLOT_BASE: i32`
- `GL_BUF_STREAM: i32`
- `GL_V_FLOAT: i32`
- `GL_V_FLOAT2: i32`
- `GL_V_FLOAT3: i32`
- `GL_V_FLOAT4: i32`
- `GL_V_UCHAR4_NORM: i32`
- `GL_V_UINT: i32`
- `GL_V_INT: i32`
- `GL_BLEND_NONE: i32`
- `GL_BLEND_ALPHA: i32`
- `GL_BLEND_ADD: i32`
- `GL_BLEND_PREMUL: i32`
- `GL_CULL_NONE: i32`
- `GL_CULL_BACK: i32`
- `GL_CULL_FRONT: i32`
- `GL_DEPTH_OFF: i32`
- `GL_DEPTH_TEST: i32`
- `GL_DEPTH_WRITE: i32`
- `GL_TRIANGLES: i32`
- `GL_LINES: i32`
- `GL_POINTS: i32`
- `GL_TRIANGLE_STRIP: i32`
- `GL_LOAD_CLEAR: i32`
- `GL_LOAD_KEEP: i32`
- `GL_WINDOW: i32`
- `GL_STAT_BUFFERS: i32`
- `GL_STAT_TEXTURES: i32`
- `GL_STAT_PIPELINES: i32`
- `GL_STAT_RESOURCE_BYTES: i32`
- `GL_STAT_ALLOCATIONS: i32`
- `GL_STAT_FRAMES_SUBMITTED: i32`
- `GL_STAT_FRAMES_COMPLETED: i32`
- `GL_STAT_DEVICE_BYTES: i32`
- `GL_STAT_PROCESS_RSS: i32`
- `GL_STAT_LIBRARY_COMPILES: i32`
- `GL_STAT_LIBRARY_HITS: i32`
- `GL_STAT_DRAWABLES: i32`
- `GL_STAT_FRAME_SLOTS: i32`
- `GL_STAT_PASS_TIMING: i32`
- `GL_STAT_UNIFIED_MEMORY: i32`
- `GL_STAT_OVERLAY_TEXTURE: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gl_init` | `(flags: i32) -> bool` | Open the device. Returns true when the GPU path is ready. False when there is no Metal device, the platform is not macOS, or FLOW_GL_FORCE_OFF=1 is set. |
| `gl_available` | `() -> bool` | - |
| `gl_shutdown` | `() -> void` | Wait for the GPU, then release every resource and the device. |
| `gl_last_error` | `() -> string` | - |
| `gl_device_name` | `() -> string` | - |
| `gl_stat` | `(which: i32) -> i64` | Counters: see the GL_STAT_* selectors. |
| `gl_force_off` | `(off: bool) -> void` | Turn the GPU path off (true) or allow it (false) before gl_init. |
| `gl_attach_window` | `(ctx: ptr<void>, vsync: bool) -> i32` | Present into a gfx window. `ctx` is the ctx field of a Gfx from gfx_open or gfx_open_hidpi. Call it from the thread that opened the window. After it succeeds the CPU framebuffer of that window is no longer drawn: composite CPU pixels through a texture and gl_blit instead. |
| `gl_detach_window` | `() -> void` | - |
| `gl_window` | `() -> GlWindow` | Drawable size in pixels, pixels per point, and whether a window is attached. |
| `gl_set_vsync` | `(on: bool) -> void` | - |
| `gl_buffer_new` | `(bytes: i64, flags: i32) -> i32` | Resident buffers. Shared memory: the CPU writes and the GPU reads the same bytes. |
| `gl_buffer_write` | `(buf: i32, offset: i64, src: ptr<u8>, n: i64) -> i32` | - |
| `gl_buffer_ptr` | `(buf: i32) -> ptr<u8>` | The CPU address of the buffer's current copy, for writes with no extra copy. Null on error. |
| `gl_buffer_read` | `(buf: i32, offset: i64, dst: ptr<u8>, n: i64) -> i32` | Slow path. Waits for the GPU to go idle, then copies the bytes out. |
| `gl_buffer_wrap` | `(ptr: ptr<u8>, bytes: i64) -> i32` | Wrap page aligned memory without copying. The pointer and the size must both be multiples of the page size (16384 on Apple silicon). The caller keeps the memory alive until after gl_buffer_free and gl_wait_idle. |
| `gl_buffer_free` | `(buf: i32) -> i32` | - |
| `gl_texture_new` | `(w: i32, h: i32, format: i32, usage: i32) -> i32` | Resident textures. usage is a sum of GL_TEX_* flags. |
| `gl_texture_upload` | `(tex: i32, src: ptr<u8>, bytes_per_row: i32) -> i32` | Copy a whole image from `src` (bytes_per_row bytes per row). |
| `gl_texture_upload_rect` | `(tex: i32, x: i32, y: i32, w: i32, h: i32, src: ptr<u8>, bytes_per_row: i32) -> i32` | Copy the rectangle (x, y, w, h). `src` points at the rectangle's first pixel. On a GL_TEX_STREAM texture this writes only the copy for the current frame slot, so a dirty rectangle must also cover what changed in the previous frames. gl_overlay_present does that for a CPU overlay. |
| `gl_texture_read` | `(tex: i32, dst: ptr<u8>, bytes_per_row: i32) -> i32` | Slow path. Waits for the GPU to go idle, then copies the pixels out. |
| `gl_texture_free` | `(tex: i32) -> i32` | - |
| `gl_compute_pipeline` | `(msl: string, entry: string) -> i32` | Compile (once, cached by the hash of the source) and build a compute pipeline. |
| `gl_render_pipeline` | `(msl: string, vs_entry: string, fs_entry: string, color_format: i32, depth_format: i32, blend: i32) -> i32` | A render pipeline with no vertex buffers: vertices come from vertex_id. |
| `gl_render_pipeline_begin` | `(msl: string, vs_entry: string, fs_entry: string, color_format: i32, depth_format: i32, blend: i32) -> i32` | Builder form for pipelines with vertex buffers: begin, then layouts and attributes, then gl_render_pipeline_build. depth_format 0 means no depth. |
| `gl_pipeline_vertex_layout` | `(pipe: i32, slot: i32, stride: i32, per_instance: bool) -> i32` | - |
| `gl_pipeline_vertex_attr` | `(pipe: i32, location: i32, slot: i32, format: i32, offset: i32) -> i32` | - |
| `gl_pipeline_state` | `(pipe: i32, cull: i32, depth_mode: i32) -> i32` | Cull mode and depth mode (GL_CULL_*, GL_DEPTH_*). Front faces wind counter-clockwise. |
| `gl_render_pipeline_build` | `(pipe: i32) -> i32` | - |
| `gl_pipeline_free` | `(pipe: i32) -> i32` | - |
| `gl_begin_frame` | `() -> i32` | Start a frame. Waits only when every frame slot is still in flight on the GPU. |
| `gl_bind_buffer` | `(slot: i32, buf: i32, offset: i64) -> i32` | Bindings stay set until replaced. Buffer slots and texture slots are the Metal argument indices, shared by the vertex, fragment and compute stages. |
| `gl_bind_texture` | `(slot: i32, tex: i32) -> i32` | - |
| `gl_bind_sampler` | `(slot: i32, linear: bool, repeat: bool) -> i32` | - |
| `gl_bind_bytes` | `(slot: i32, src: ptr<u8>, n: i32) -> i32` | Per-frame constants. The bytes go into a ring of uniform memory that is reused every frame slot, and the slot is bound to that range. No allocation. |
| `gl_dispatch` | `(pipe: i32, x: i32, y: i32, z: i32) -> i32` | One thread per element: x * y * z threads, in groups the pipeline picks. |
| `gl_dispatch_groups` | `(pipe: i32, gx: i32, gy: i32, gz: i32, tx: i32, ty: i32, tz: i32) -> i32` | gx * gy * gz threadgroups of tx * ty * tz threads. |
| `gl_dispatch_indirect` | `(pipe: i32, args_buf: i32, offset: i64, tx: i32, ty: i32, tz: i32) -> i32` | Group counts from three u32 values in args_buf at offset. |
| `gl_pass_begin` | `(color: i32, depth: i32, load: i32, r: f32, g: f32, b: f32, a: f32, clear_depth: f32) -> i32` | Begin a render pass into texture `color` (GL_WINDOW for the window) and an optional depth texture (0 for none). |
| `gl_draw` | `(pipe: i32, topology: i32, first: i32, count: i32, instances: i32) -> i32` | - |
| `gl_draw_indexed` | `(pipe: i32, topology: i32, index_buf: i32, index_u32: bool, first_index: i32, count: i32, instances: i32) -> i32` | - |
| `gl_draw_indirect` | `(pipe: i32, topology: i32, args_buf: i32, offset: i64) -> i32` | Four u32 values in args_buf at offset: vertex count, instance count, first vertex, first instance. |
| `gl_pass_begin_noattach` | `(w: i32, h: i32) -> i32` | A render pass with no attachments, for fragment shaders that write device buffers. Pipelines for it use GL_FORMAT_NONE as the colour format. |
| `gl_pass_name` | `(name: string) -> i32` | Name the next pass (at most 31 bytes). A pending compute encoder ends, so the next dispatch starts a new named pass. |
| `gl_pass_label` | `(index: i32) -> string` | Name of pass `index` in the last completed frame, "" when there is none. |
| `gl_overlay_target` | `(dst: i32) -> i32` | CPU overlay on a gfx window. Call gl_overlay_begin(ctx) after the program has finished with the previous frame's HUD: it clears the area drawn last frame to alpha 0. Then draw with gfx_text, gfx_fill_rect and the other gfx calls. gl_overlay_present(x, y, w, h) uploads only that rectangle (plus what |
| `gl_overlay_begin` | `(ctx: ptr<void>) -> i32` | - |
| `gl_overlay_present` | `(x: i32, y: i32, w: i32, h: i32) -> i32` | - |
| `gl_pass_end` | `() -> i32` | - |
| `gl_blit` | `(src: i32, dst: i32, blend: i32) -> i32` | Draw texture `src` over the whole of `dst` (GL_WINDOW for the window), scaling with a linear filter. blend is GL_BLEND_NONE for a copy, or GL_BLEND_PREMUL / GL_BLEND_ALPHA to composite, as for a CPU overlay. |
| `gl_present` | `() -> i32` | End the frame: commit it and show the window drawable if a pass drew into it. |
| `gl_submit` | `() -> i32` | End the frame without presenting. For offscreen and compute-only frames. |
| `gl_wait_idle` | `() -> i32` | Block until every submitted frame has finished on the GPU. |
| `gl_gpu_time_ms` | `() -> f64` | GPU time of the last completed frame, from the command buffer timestamps. |
| `gl_pass_count` | `() -> i32` | Number of timed passes in the last completed frame, and the GPU time of one. |
| `gl_pass_time_ms` | `(index: i32) -> f64` | - |

### `gpu_memory.flow`

First-class GPU / unified memory  CPU heap stays in stdlib/memory.flow.

**Structs:** `GpuBuffer`

**Constants:**

- `GPU_MEM_DEFAULT: i32`
- `GPU_MEM_SHARED: i32`
- `GPU_MEM_PRIVATE: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_available` | `() -> bool` | - |
| `gpu_backend_name` | `() -> string` | - |
| `gpu_null_buffer` | `() -> GpuBuffer` | - |
| `gpu_is_null` | `(buf: GpuBuffer) -> bool` | - |
| `gpu_alloc_flags` | `(size: i64, flags: i32) -> GpuBuffer` | - |
| `gpu_alloc` | `(size: i64) -> GpuBuffer` | Default = unified/shared on Metal |
| `gpu_alloc_unified` | `(size: i64) -> GpuBuffer` | - |
| `gpu_alloc_private` | `(size: i64) -> GpuBuffer` | - |
| `gpu_alloc_f32` | `(count: i64) -> GpuBuffer` | - |
| `gpu_alloc_f64` | `(count: i64) -> GpuBuffer` | - |
| `gpu_alloc_i32` | `(count: i64) -> GpuBuffer` | - |
| `gpu_free` | `(buf: GpuBuffer) -> void` | - |
| `gpu_size` | `(buf: GpuBuffer) -> i64` | - |
| `gpu_host_ptr` | `(buf: GpuBuffer) -> ptr<void>` | Host mapping for unified/shared buffers (null if private) |
| `gpu_is_unified` | `(buf: GpuBuffer) -> bool` | - |
| `gpu_copy_h2d` | `(dst: GpuBuffer, src: ptr<void>, nbytes: i64) -> i32` | - |
| `gpu_copy_d2h` | `(dst: ptr<void>, src: GpuBuffer, nbytes: i64) -> i32` | - |
| `gpu_copy_h2d_i32` | `(dst: GpuBuffer, src: ptr<i32>, nbytes: i64) -> i32` | Typed convenience overloads (ptr<i32>/f32/f64 decay to void* at the ABI) |
| `gpu_copy_d2h_i32` | `(dst: ptr<i32>, src: GpuBuffer, nbytes: i64) -> i32` | - |
| `gpu_copy_h2d_f32` | `(dst: GpuBuffer, src: ptr<f32>, nbytes: i64) -> i32` | - |
| `gpu_copy_d2h_f32` | `(dst: ptr<f32>, src: GpuBuffer, nbytes: i64) -> i32` | - |
| `gpu_copy_d2d` | `(dst: GpuBuffer, src: GpuBuffer, nbytes: i64) -> i32` | - |
| `gpu_sync` | `() -> void` | - |
| `gpu_mul_f32` | `(out: GpuBuffer, a: GpuBuffer, b: GpuBuffer, n: i64) -> i32` | Elementwise multiply kernels (Metal on macOS, -1 from the stub elsewhere). The backward pair is the same kernel with different operands: grad_a = grad_out * b, grad_b = grad_out * a. |
| `gpu_mul_backward_a_f32` | `(grad_a: GpuBuffer, grad_out: GpuBuffer, b: GpuBuffer, n: i64) -> i32` | - |
| `gpu_mul_backward_b_f32` | `(grad_b: GpuBuffer, grad_out: GpuBuffer, a: GpuBuffer, n: i64) -> i32` | - |
| `gpu_allocate` | `(size: i64) -> GpuBuffer` | Short aliases for the allocation helpers above |
| `gpu_copy_to_device` | `(dst: GpuBuffer, src: ptr<void>, nbytes: i64) -> i32` | - |
| `gpu_copy_from_device` | `(dst: ptr<void>, src: GpuBuffer, nbytes: i64) -> i32` | - |
| `gpu_copy_device_to_device` | `(dst: GpuBuffer, src: GpuBuffer, nbytes: i64) -> i32` | - |
| `unified_allocate` | `(size: i64) -> GpuBuffer` | - |
| `gpu_model_dispatch_count` | `() -> i64` | Only completed device-side tensor dispatches count as GPU execution proof. |

### `gpu_render.flow`

Render jobs: textured, instanced, depth-tested and multisampled geometry from Flow on Metal and WebGPU (#811).

**Structs:** `GpuJob`, `GpuPipeline`

**Constants:**

- `GPU_CULL_NONE: i32`
- `GPU_CULL_BACK: i32`
- `GPU_CULL_FRONT: i32`
- `GPU_DEPTH_ALWAYS: i32`
- `GPU_DEPTH_TEST: i32`
- `GPU_DEPTH_WRITE: i32`
- `GPU_BLEND_NONE: i32`
- `GPU_BLEND_ALPHA: i32`
- `GPU_BLEND_ADD: i32`
- `GPU_STEP_VERTEX: i32`
- `GPU_STEP_INSTANCE: i32`
- `GPU_BUFFER_VERTEX: i32`
- `GPU_BUFFER_INDEX: i32`
- `GPU_BUFFER_UNIFORM: i32`
- `GPU_JOB_MAX: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_itoa` | `(v: i32) -> string` | Small helpers |
| `gpu_job_ok` | `(j: ptr<GpuJob>) -> bool` | - |
| `gpu_job_error` | `(j: ptr<GpuJob>) -> string` | - |
| `gpu_job_new` | `(name: string, width: i32, height: i32, root: string) -> ptr<GpuJob>` | A job whose files go to build/gpu_render/NAME (or $FLOW_GPU_JOB_ROOT/NAME). |
| `gpu_vertex_buffer` | `(j: ptr<GpuJob>, data: ptr<f32>, n: i32) -> i32` | A vertex buffer of `n` floats. |
| `gpu_index_buffer` | `(j: ptr<GpuJob>, data: ptr<u32>, n: i32) -> i32` | An index buffer of `n` u32 indices. |
| `gpu_uniform_buffer` | `(j: ptr<GpuJob>, data: ptr<f32>, nvec4: i32) -> i32` | A uniform block of `nvec4` vec4s (4 floats each). |
| `gpu_texture` | `(j: ptr<GpuJob>, d: GpuTextureDesc, data: ptr<u8>) -> i32` | A texture. `data` holds every layer's rgba8 texels, or null for a render target. |
| `gpu_sampler` | `(j: ptr<GpuJob>, d: GpuSamplerDesc) -> i32` | - |
| `gpu_pipeline_new` | `(j: ptr<GpuJob>, name: string, vs_out: ptr<GpuVarying>, nv: i32, fs_in: ptr<GpuVarying>, nf: i32) -> ptr<GpuPipeline>` | A pipeline whose vertex stage writes `vs_out` and whose fragment stage reads `fs_in`. The two lists must link (gpu_stage_links): flowc checks this at compile time when both are constant arrays, and this call checks it again at run time. |
| `gpu_pipeline_vs` | `(p: ptr<GpuPipeline>) -> ptr<GxFn>` | - |
| `gpu_pipeline_fs` | `(p: ptr<GpuPipeline>) -> ptr<GxFn>` | - |
| `gpu_pipeline_state` | `(p: ptr<GpuPipeline>, topology: i32, cull: i32, depth: i32, blend: i32) -> void` | - |
| `gpu_pipeline_targets` | `(p: ptr<GpuPipeline>, t: GpuRenderTargets) -> void` | - |
| `gpu_pipeline_uniforms` | `(p: ptr<GpuPipeline>, nvec4: i32) -> void` | - |
| `gpu_pipeline_vertex_buffer` | `(p: ptr<GpuPipeline>, slot: i32, stride: i32, step: i32) -> void` | Declare vertex buffer `slot` with its byte stride and step rate. |
| `gpu_pipeline_attribute` | `(p: ptr<GpuPipeline>, slot: i32, a: GpuVertexAttribute) -> void` | Declare an f32 attribute read from vertex buffer `slot`. |
| `gpu_pipeline_texture` | `(p: ptr<GpuPipeline>, b: GpuTextureBinding) -> void` | Bind a texture (with a sampler of the same slot) for sampling. |
| `gpu_pipeline_finish` | `(p: ptr<GpuPipeline>) -> i32` | Emit both stages and register the pipeline. Returns its id, or -1. |
| `gpu_group` | `(j: ptr<GpuJob>, p: ptr<GpuPipeline>, uniform: i32) -> i32` | A bind group for pipeline `p`: its uniform buffer (or -1) and, through gpu_group_texture, one texture and sampler per declared slot. |
| `gpu_group_texture` | `(j: ptr<GpuJob>, p: ptr<GpuPipeline>, g: i32, slot: i32, tex: i32, smp: i32) -> void` | Put texture `tex` and sampler `smp` in `slot` of group `g`. The texture must be the kind the pipeline declared for that slot. |
| `gpu_pass` | `(j: ptr<GpuJob>, color: i32, resolve: i32, depth: i32, r: f32, g: f32, b: f32, a: f32) -> void` | Begin a pass that renders into `color` (resolving into `resolve` when multisampled, -1 otherwise) with optional `depth` (-1 for none). The colour is cleared to (r, g, b, a) and depth to 1. |
| `gpu_bundle_begin` | `(j: ptr<GpuJob>) -> void` | Draws between these two calls are recorded once as a render bundle on WebGPU and encoded directly on Metal. |
| `gpu_bundle_end` | `(j: ptr<GpuJob>) -> void` | - |
| `gpu_draw` | `(j: ptr<GpuJob>, p: ptr<GpuPipeline>, g: i32, vbs: ptr<i32>, nvb: i32, count: i32, instances: i32, first: i32, first_instance: i32) -> void` | A non-indexed draw of `count` vertices and `instances` instances. |
| `gpu_draw_indexed` | `(j: ptr<GpuJob>, p: ptr<GpuPipeline>, g: i32, vbs: ptr<i32>, nvb: i32, ibuf: i32, count: i32, instances: i32, first: i32, base_vertex: i32, first_instance: i32) -> void` | An indexed draw of `count` indices from `first`, with `base_vertex` added to each index. |
| `gpu_output` | `(j: ptr<GpuJob>, tex: i32) -> void` | The texture the hosts read back: a single-sample 2d rgba8 texture of the job's size. |
| `gpu_probe_pixel` | `(j: ptr<GpuJob>, label: string, x: i32, y: i32, r: i32, g: i32, b: i32, a: i32, tol: i32) -> void` | Pixel (x, y) has every channel within `tol` of (r, g, b, a) in 0..255. |
| `gpu_probe_dominant` | `(j: ptr<GpuJob>, label: string, x: i32, y: i32, ch: i32, margin: i32) -> void` | Channel `ch` (0 r, 1 g, 2 b) of pixel (x, y) exceeds both others by at least `margin`. |
| `gpu_probe_differ` | `(j: ptr<GpuJob>, label: string, x0: i32, y0: i32, x1: i32, y1: i32, min_diff: i32) -> void` | The summed channel difference of two pixels is at least `min_diff`. |
| `gpu_probe_brighter` | `(j: ptr<GpuJob>, label: string, x0: i32, y0: i32, x1: i32, y1: i32, margin: i32) -> void` | Pixel (x, y) is brighter (sum of r, g, b) than pixel (x1, y1) by `margin`. |
| `gpu_probe_between` | `(j: ptr<GpuJob>, label: string, x0: i32, y0: i32, x1: i32, y1: i32, lo: i32, hi: i32, min_n: i32, max_n: i32) -> void` | In the rectangle [x0, x1) x [y0, y1), the number of pixels whose red channel lies strictly between `lo` and `hi` is within [min_n, max_n]. Used to count partially covered edge pixels. |
| `gpu_job_write` | `(j: ptr<GpuJob>) -> bool` | Write job.txt and probes.txt. False (with gpu_job_error) when any step of the job failed. |

### `gpu_render_host.flow`

Run a render job on Metal and WebGPU and check the frames (#811).  gpu_job_run writes the job, replays it on each backend named in

**Structs:** `GpuFrame`, `GpuFrameCmp`

**Constants:**

- `GPU_CHANNEL_TOL: i32`
- `GPU_EDGE_PIXELS: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_str_eq` | `(a: string, b: string) -> bool` | String equality by content (see #1464 for why not ==). |
| `gpu_repo_root` | `() -> string` | - |
| `gpu_job_root` | `() -> string` | - |
| `gpu_frame_read` | `(path: string, want: i32) -> GpuFrame` | - |
| `gpu_frame_compare` | `(a: GpuFrame, b: GpuFrame) -> GpuFrameCmp` | Per-channel comparison: the largest difference and the number of pixels with a channel off by more than GPU_CHANNEL_TOL. |
| `gpu_hex_read` | `(path: string, want: i32) -> GpuFrame` | - |
| `gpu_hex_write` | `(path: string, header: string, fr: GpuFrame) -> bool` | - |
| `gpu_probes_check` | `(probes: string, fr: GpuFrame, w: i32) -> string` | Check every probe; "" when all hold, otherwise the first that fails. |
| `gpu_job_run` | `(j: ptr<GpuJob>) -> i32` | Write, render and check a job. Returns 0 when every backend that ran passed (and, with FLOW_GPU_REQUIRE=1, at least one ran). |

### `gpu_resource_types.flow`

Resource and stage-interface contracts for the cross-backend GPU IR (#811). These are backend-independent descriptor checks. Shader source comes from gpu_stage_codegen. Callers validate before constructing render/compute passes.

**Structs:** `GpuTextureDesc`, `GpuSamplerDesc`, `GpuVarying`, `GpuVertexAttribute`, `GpuTextureBinding`

**Constants:**

- `GPU_TEX_2D: i32`
- `GPU_TEX_CUBE: i32`
- `GPU_FORMAT_RGBA8: i32`
- `GPU_FORMAT_RGBA16F: i32`
- `GPU_FORMAT_DEPTH32F: i32`
- `GPU_USE_SAMPLED: i32`
- `GPU_USE_STORAGE: i32`
- `GPU_USE_COLOR_ATTACHMENT: i32`
- `GPU_USE_DEPTH_ATTACHMENT: i32`
- `GPU_FILTER_NEAREST: i32`
- `GPU_FILTER_LINEAR: i32`
- `GPU_ADDRESS_CLAMP: i32`
- `GPU_ADDRESS_REPEAT: i32`
- `GPU_SCALAR_F32: i32`
- `GPU_SCALAR_I32: i32`
- `GPU_SCALAR_U32: i32`
- `GPU_INTERPOLATE_PERSPECTIVE: i32`
- `GPU_INTERPOLATE_FLAT: i32`
- `GPU_ACCESS_SAMPLE: i32`
- `GPU_ACCESS_STORAGE_READ: i32`
- `GPU_ACCESS_STORAGE_WRITE: i32`
- `GPU_STAGE_VERTEX: i32`
- `GPU_STAGE_FRAGMENT: i32`
- `GPU_STAGE_COMPUTE: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_texture_bytes_per_pixel` | `(format: i32) -> i32` | - |
| `gpu_texture_valid` | `(d: GpuTextureDesc) -> bool` | - |
| `gpu_texture_total_bytes` | `(d: GpuTextureDesc) -> i64` | - |
| `gpu_sampler_valid` | `(d: GpuSamplerDesc) -> bool` | - |
| `gpu_varying_valid` | `(v: GpuVarying) -> bool` | - |
| `gpu_stage_links` | `(vertex: ptr<GpuVarying>, nv: i32, fragment: ptr<GpuVarying>, nf: i32) -> bool` | Every fragment input needs one precisely matching vertex output; extra vertex outputs are legal. Duplicate locations are rejected on both sides. |
| `gpu_vertex_attribute_valid` | `(a: GpuVertexAttribute) -> bool` | - |
| `gpu_texture_binding_valid` | `(b: GpuTextureBinding) -> bool` | The binding's access must be one the texture was created for. Sampling needs GPU_USE_SAMPLED and a single-sample color texture. Storage access needs GPU_USE_STORAGE on a single-sample 2D color texture, and a vertex stage cannot write a storage texture. |

### `gpu_scene.flow`

Scene helpers for render jobs (#811): column-major 4x4 matrices in the Metal and WebGPU clip convention (depth 0..1, +y up, counter-clockwise front faces) and indexed meshes with a position, normal, uv layout.

**Structs:** `GpuMesh`

**Constants:**

- `GPU_PI: f32`
- `GPU_MESH_STRIDE: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_m4_new` | `() -> ptr<f32>` | Matrices |
| `gpu_m4_identity` | `(m: ptr<f32>) -> void` | - |
| `gpu_m4_mul` | `(out: ptr<f32>, a: ptr<f32>, b: ptr<f32>) -> void` | out = a * b (out may alias neither). |
| `gpu_m4_perspective` | `(m: ptr<f32>, fovy: f32, aspect: f32, near: f32, far: f32) -> void` | Right-handed perspective onto depth 0..1. |
| `gpu_m4_look_at` | `(m: ptr<f32>, ex: f32, ey: f32, ez: f32, tx: f32, ty: f32, tz: f32) -> void` | - |
| `gpu_m4_translate` | `(m: ptr<f32>, x: f32, y: f32, z: f32) -> void` | - |
| `gpu_m4_rotate_y` | `(m: ptr<f32>, a: f32) -> void` | - |
| `gpu_m4_rotate_x` | `(m: ptr<f32>, a: f32) -> void` | - |
| `gpu_m4_scale` | `(m: ptr<f32>, x: f32, y: f32, z: f32) -> void` | - |
| `gpu_m4_store` | `(dst: ptr<f32>, at: i32, m: ptr<f32>) -> void` | Copy a matrix into a float block at vec4 index `at` (4 vec4s). |
| `gpu_v4_store` | `(dst: ptr<f32>, at: i32, x: f32, y: f32, z: f32, w: f32) -> void` | - |
| `gpu_m4_apply` | `(out: ptr<f32>, m: ptr<f32>, x: f32, y: f32, z: f32) -> void` | Apply a matrix to the point (x, y, z, 1); the result's xyzw is in out[0..3]. |
| `gpu_mesh_new` | `() -> ptr<GpuMesh>` | Meshes |
| `gpu_mesh_vertex` | `(m: ptr<GpuMesh>, x: f32, y: f32, z: f32, nx: f32, ny: f32, nz: f32, u: f32, v: f32) -> i32` | Append a vertex; returns its index. |
| `gpu_mesh_tri` | `(m: ptr<GpuMesh>, a: i32, b: i32, c: i32) -> void` | - |
| `gpu_mesh_face3` | `(m: ptr<GpuMesh>, base: i32, ax: f32, ay: f32, az: f32, bx: f32, by: f32, bz: f32, cx: f32, cy: f32, cz: f32) -> void` | A flat-shaded triangle from three points (counter-clockwise seen from its front); indices are relative to `base` so ranges can share a mesh. |
| `gpu_mesh_cube` | `(m: ptr<GpuMesh>, h: f32, base: i32) -> void` | An axis-aligned cube of half-size h centred at the origin, 24 vertices with face normals. Indices are relative to `base`. |
| `gpu_mesh_plane` | `(m: ptr<GpuMesh>, h: f32, y: f32, base: i32) -> void` | A square in the xz plane at height y, facing +y. |
| `gpu_mesh_uv_sphere` | `(m: ptr<GpuMesh>, r: f32, rings: i32, segments: i32, base: i32) -> void` | A UV sphere of radius r with smooth normals. |
| `gpu_mesh_icosphere` | `(m: ptr<GpuMesh>, r: f32, level: i32, base: i32) -> void` | An icosphere of radius r: an icosahedron with each face split into 4^level faces, pushed onto the sphere, flat-shaded. |
| `gpu_mesh_pyramid` | `(m: ptr<GpuMesh>, h: f32, base: i32) -> void` | A square pyramid of half-size h, apex up. |
| `gpu_mesh_octahedron` | `(m: ptr<GpuMesh>, h: f32, base: i32) -> void` | A regular octahedron of radius h. |
| `gpu_mesh_prism` | `(m: ptr<GpuMesh>, h: f32, base: i32) -> void` | A triangular prism of half-size h along z. |

### `gpu_shader.flow`

Typed shader expressions for render stages (#811).  A Flow program builds a vertex or fragment stage out of typed

**Structs:** `GxExpr`, `GxIface`, `GxFn`

**Constants:**

- `GX_ERR: i32`
- `GX_F32: i32`
- `GX_VEC2: i32`
- `GX_VEC3: i32`
- `GX_VEC4: i32`
- `GX_MAT4: i32`
- `GX_BOOL: i32`
- `GX_U32: i32`
- `GX_MAX_ATTRS: i32`
- `GX_MAX_VARYINGS: i32`
- `GX_MAX_TEXTURES: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gx_iface_new` | `() -> ptr<GxIface>` | Construction |
| `gx_fn_new` | `(iface: ptr<GxIface>, stage: i32) -> ptr<GxFn>` | - |
| `gx_ok` | `(f: ptr<GxFn>) -> bool` | - |
| `gx_error` | `(f: ptr<GxFn>) -> string` | - |
| `gx_bad` | `(msg: string) -> GxExpr` | - |
| `gx_type_name` | `(ty: i32) -> string` | - |
| `gx_varying_type` | `(v: GpuVarying) -> i32` | The GPU type of a varying, or GX_ERR when the builder cannot carry it. |
| `gx_f` | `(v: f32) -> GxExpr` | A float literal. Both languages read "%.9g" with a forced decimal point as the same f32. |
| `gx_u` | `(v: i32) -> GxExpr` | - |
| `gx_uvec` | `(f: ptr<GxFn>, i: i32) -> GxExpr` | Uniform vec4 number `i` of the pipeline's uniform block. |
| `gx_umat` | `(f: ptr<GxFn>, i: i32) -> GxExpr` | The mat4 whose columns are uniform vec4s i .. i+3. |
| `gx_attr` | `(f: ptr<GxFn>, location: i32) -> GxExpr` | Vertex attribute at `location` (vertex stage only). |
| `gx_vertex_index` | `(f: ptr<GxFn>) -> GxExpr` | - |
| `gx_instance_index` | `(f: ptr<GxFn>) -> GxExpr` | - |
| `gx_front_facing` | `(f: ptr<GxFn>) -> GxExpr` | - |
| `gx_frag_coord` | `(f: ptr<GxFn>) -> GxExpr` | Framebuffer position of the fragment (pixel centres at +0.5). |
| `gx_in` | `(f: ptr<GxFn>, location: i32) -> GxExpr` | Fragment input at `location`. |
| `gx_add` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_sub` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_mul` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_div` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_neg` | `(a: GxExpr) -> GxExpr` | - |
| `gx_lt` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_gt` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_and` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_or` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_not` | `(a: GxExpr) -> GxExpr` | - |
| `gx_select` | `(cond: GxExpr, t: GxExpr, f: GxExpr) -> GxExpr` | cond ? t : f, for two values of one type and a bool. |
| `gx_vec2` | `(x: GxExpr, y: GxExpr) -> GxExpr` | - |
| `gx_vec3` | `(x: GxExpr, y: GxExpr, z: GxExpr) -> GxExpr` | - |
| `gx_vec4` | `(x: GxExpr, y: GxExpr, z: GxExpr, w: GxExpr) -> GxExpr` | - |
| `gx_vec4_of` | `(v: GxExpr, w: GxExpr) -> GxExpr` | vec4(v.xyz, w). |
| `gx_splat` | `(ty: i32, s: GxExpr) -> GxExpr` | A vector of `ty` with every component s. |
| `gx_f32_of` | `(a: GxExpr) -> GxExpr` | - |
| `gx_u32_mod` | `(a: GxExpr, n: i32) -> GxExpr` | - |
| `gx_u32_div` | `(a: GxExpr, n: i32) -> GxExpr` | - |
| `gx_swz` | `(v: GxExpr, pattern: string) -> GxExpr` | v.xyz, v.zx, v.w ... over x y z w (or r g b a). |
| `gx_x` | `(v: GxExpr) -> GxExpr` | - |
| `gx_y` | `(v: GxExpr) -> GxExpr` | - |
| `gx_z` | `(v: GxExpr) -> GxExpr` | - |
| `gx_w` | `(v: GxExpr) -> GxExpr` | - |
| `gx_xy` | `(v: GxExpr) -> GxExpr` | - |
| `gx_xyz` | `(v: GxExpr) -> GxExpr` | - |
| `gx_abs` | `(a: GxExpr) -> GxExpr` | - |
| `gx_sin` | `(a: GxExpr) -> GxExpr` | - |
| `gx_cos` | `(a: GxExpr) -> GxExpr` | - |
| `gx_exp` | `(a: GxExpr) -> GxExpr` | - |
| `gx_sqrt` | `(a: GxExpr) -> GxExpr` | - |
| `gx_floor` | `(a: GxExpr) -> GxExpr` | - |
| `gx_fract` | `(a: GxExpr) -> GxExpr` | - |
| `gx_acos` | `(a: GxExpr) -> GxExpr` | - |
| `gx_asin` | `(a: GxExpr) -> GxExpr` | - |
| `gx_normalize` | `(a: GxExpr) -> GxExpr` | - |
| `gx_length` | `(a: GxExpr) -> GxExpr` | - |
| `gx_dot` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_cross` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_reflect` | `(i: GxExpr, n: GxExpr) -> GxExpr` | - |
| `gx_refract` | `(i: GxExpr, n: GxExpr, eta: GxExpr) -> GxExpr` | - |
| `gx_min` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_max` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_pow` | `(a: GxExpr, b: GxExpr) -> GxExpr` | - |
| `gx_step` | `(edge: GxExpr, x: GxExpr) -> GxExpr` | - |
| `gx_atan2` | `(y: GxExpr, x: GxExpr) -> GxExpr` | - |
| `gx_clamp` | `(x: GxExpr, lo: GxExpr, hi: GxExpr) -> GxExpr` | - |
| `gx_mix` | `(a: GxExpr, b: GxExpr, t: GxExpr) -> GxExpr` | - |
| `gx_smoothstep` | `(e0: GxExpr, e1: GxExpr, x: GxExpr) -> GxExpr` | - |
| `gx_sample` | `(f: ptr<GxFn>, slot: i32, coord: GxExpr) -> GxExpr` | Sample the texture bound at `slot` (fragment stage only). A 2D texture takes a vec2 coordinate and a cube map a vec3 direction. |
| `gx_let` | `(f: ptr<GxFn>, e: GxExpr) -> GxExpr` | Bind `e` to a fresh name and return the name, so a value used several times is computed once. |
| `gx_out_position` | `(f: ptr<GxFn>, e: GxExpr) -> void` | Write the clip-space position (vertex stage). |
| `gx_out` | `(f: ptr<GxFn>, location: i32, e: GxExpr) -> void` | Write the varying at `location` (vertex stage). Its type must be the declared one. |
| `gx_out_color` | `(f: ptr<GxFn>, e: GxExpr) -> void` | Write the fragment colour. |
| `gx_discard_if` | `(f: ptr<GxFn>, cond: GxExpr) -> void` | Discard the fragment when `cond` holds. |
| `gx_check` | `(vs: ptr<GxFn>, fs: ptr<GxFn>) -> string` | Why the stage pair cannot be emitted, or "". |
| `gx_emit_wgsl` | `(vs: ptr<GxFn>, fs: ptr<GxFn>) -> string` | WGSL module with entry points vs_main and fs_main, or "" with the reason in the stage error. |
| `gx_emit_metal` | `(vs: ptr<GxFn>, fs: ptr<GxFn>) -> string` | Metal module with entry points vs_main and fs_main, or "". |

### `gpu_sim.flow`

GPU simulation layer (CPU-backed) to model DeviceContext/Queue/Buffer/Layouts. This is a compatibility + teaching layer to mirror Mojo-style APIs.

*No `export` items found (internal / extern-only module).*

### `gpu_stage_codegen.flow`

Portable P1 vertex/fragment stage descriptors and code generation (#811). The stage interface is checked as Flow data before source is emitted. A real Metal/WebGPU pipeline host still has to bind buffers, textures,

**Structs:** `GpuDrawDesc`, `GpuRenderTargets`, `GpuSampledPipeline`

**Constants:**

- `GPU_TOPOLOGY_TRIANGLES: i32`
- `GPU_TOPOLOGY_LINES: i32`
- `GPU_INDEX_NONE: i32`
- `GPU_INDEX_U16: i32`
- `GPU_INDEX_U32: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_draw_valid` | `(d: GpuDrawDesc) -> bool` | GPU index addressability and instancing are validated before draw. |
| `gpu_targets_valid` | `(rt: GpuRenderTargets) -> bool` | - |
| `gpu_sampled_pipeline_valid` | `(p: GpuSampledPipeline) -> bool` | Texture sampling is forbidden from multisampled / writable-only image bindings. A cube lookup requires vec3<f32>; a 2D sample uses vec2<f32>. |
| `gpu_emit_wgsl_sampled` | `(p: GpuSampledPipeline) -> string` | These emit a real position-fetch and texture-sampling shader pair; they do not emit empty stage stubs. Source is independent of draw/instance counts. Indexing and MSAA state are enforced by the future pipeline host. |
| `gpu_emit_metal_sampled` | `(p: GpuSampledPipeline) -> string` | - |

### `gpu_tensor.flow`

GPU tensors over the shared GpuBuffer resource model (#814).  Import: import "stdlib/gpu_tensor.flow"

**Structs:** `GpuTensor`, `GpuTensorLayout`

**Constants:**

- `GPU_DTYPE_F32: i32`
- `GPU_DTYPE_F16: i32`
- `GPU_DTYPE_I32: i32`
- `GPU_DTYPE_U8: i32`
- `GPU_ACCESS_READ: i32`
- `GPU_ACCESS_WRITE: i32`
- `GPU_ACCESS_READ_WRITE: i32`
- `GPU_RES_BUFFER: i32`
- `GPU_RES_TEXTURE: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gpu_dtype_bytes` | `(dtype: i32) -> i32` | Byte width of one element, or 0 for an unknown dtype. |
| `gpu_tensor_numel` | `(d0: i32, d1: i32, d2: i32, d3: i32) -> i32` | Number of elements in a 4-D shape, or 0 if any dimension is not positive. |
| `gpu_tensor_layout` | `(gt: GpuTensor) -> GpuTensorLayout` | Layout snapshot of a live tensor (shape, dtype, access, kind). |
| `gpu_tensor_layout_eq` | `(a: GpuTensorLayout, b: GpuTensorLayout) -> bool` | True when two layouts agree on dtype, shape, access and resource kind. |
| `gpu_tensor_empty` | `() -> GpuTensor` | Empty tensor (null storage). All bind checks fail. |
| `gpu_tensor_is_empty` | `(gt: GpuTensor) -> bool` | True when the tensor has no host-visible storage. |
| `gpu_tensor_alloc` | `(dtype: i32, d0: i32, d1: i32, d2: i32, d3: i32) -> GpuTensor` | Allocate a GpuTensor. Uses a unified GpuBuffer when the backend provides one (zero-copy). Otherwise host staging, with an explicit device buffer when alloc succeeds (private / non-unified) or host-only storage on the stub. |
| `gpu_tensor_alloc_f32` | `(d0: i32, d1: i32, d2: i32, d3: i32) -> GpuTensor` | Allocate an f32 GpuTensor with shape (d0, d1, d2, d3). |
| `gpu_tensor_from_buffer` | `(buf: GpuBuffer, dtype: i32, d0: i32, d1: i32, d2: i32, d3: i32, access: i32) -> GpuTensor` | Wrap an existing GpuBuffer as a tensor view. Unified buffers are zero-copy; private buffers get host staging (explicit upload/download). |
| `gpu_tensor_from_host` | `(t: Tensor) -> GpuTensor` | Copy a host Tensor into a GpuTensor (explicit upload). |
| `gpu_tensor_view_host` | `(t: Tensor) -> GpuTensor` | Host-only view of an existing Tensor. No device buffer; this is the explicit conversion used when a backend cannot alias host and device storage. |
| `gpu_tensor_free` | `(gt: GpuTensor) -> void` | Release owned host staging and, when this tensor allocated it, the GpuBuffer. |
| `gpu_tensor_buffer` | `(gt: GpuTensor) -> GpuBuffer` | The backing GpuBuffer (same handle @gpu / compute stages consume). |
| `gpu_tensor_ptr` | `(gt: GpuTensor) -> ptr<f32>` | Host-visible pointer for kernels and model ops. On unified memory this is the device mapping (zero-copy). |
| `gpu_tensor_is_zero_copy` | `(gt: GpuTensor) -> bool` | True when `data` is a mapping of `buffer` (no staging copy required). |
| `gpu_tensor_is_device` | `(gt: GpuTensor) -> bool` | True when a real device buffer is attached (false on the stub fallback). |
| `gpu_tensor_same_storage` | `(a: GpuTensor, b: GpuTensor) -> bool` | True when `a` and `b` share the same host-visible storage pointer. |
| `gpu_tensor_upload` | `(gt: GpuTensor) -> i32` | Copy host staging to the device buffer. No-op for zero-copy and stub. |
| `gpu_tensor_download` | `(gt: GpuTensor) -> i32` | Copy the device buffer to host staging. No-op for zero-copy and stub. |
| `gpu_tensor_to_host` | `(gt: GpuTensor) -> Tensor` | Explicit download into a new host Tensor. |
| `gpu_tensor_fill` | `(gt: GpuTensor, val: f32) -> i32` | Fill every element with `val` (in-place on the shared storage). |
| `gpu_tensor_matches` | `(gt: GpuTensor, dtype: i32, d0: i32, d1: i32, d2: i32, d3: i32) -> bool` | True when shape and dtype match the expected 4-D layout. |
| `gpu_tensor_compatible` | `(a: GpuTensor, b: GpuTensor) -> bool` | True when two tensors can alias as the same logical resource layout. |
| `gpu_tensor_can_bind` | `(gt: GpuTensor, dtype: i32, access: i32) -> bool` | True when the tensor's dtype and access bits cover a shader/model bind. |
| `gpu_tensor_require` | `(gt: GpuTensor, dtype: i32, d0: i32, d1: i32, d2: i32, d3: i32) -> i32` | 0 when the tensor matches; 1 empty, 2 dtype, 3 shape. |
| `gpu_tensor_normalize` | `(src: GpuTensor, dst: GpuTensor, scale: f32) -> i32` | dst[i] = src[i] / scale. Same-storage src==dst is allowed. |
| `gpu_tensor_scale_bias` | `(src: GpuTensor, dst: GpuTensor, scale: f32, bias: f32) -> i32` | dst[i] = src[i] * scale + bias. |
| `gpu_tensor_relu` | `(src: GpuTensor, dst: GpuTensor) -> i32` | dst[i] = max(0, src[i]). |
| `gpu_tensor_clamp01` | `(src: GpuTensor, dst: GpuTensor) -> i32` | dst[i] = clamp(src[i], 0, 1). |
| `gpu_tensor_invert01` | `(src: GpuTensor, dst: GpuTensor) -> i32` | dst[i] = 1 - clamp(src[i], 0, 1). |
| `gpu_tensor_linear` | `(out: GpuTensor, inp: GpuTensor, weight: GpuTensor) -> i32` | out = inp @ weight for 2-D f32 layouts: inp (M,K), weight (K,N), out (M,N). |
| `gpu_tensor_max_abs_diff` | `(a: GpuTensor, b: GpuTensor) -> f32` | Maximum \|a[i] - b[i]\| for equal-shape f32 tensors. |
| `gpu_tensor_argmax` | `(gt: GpuTensor) -> i32` | Flat index of the maximum f32 element, or -1 if empty. |
| `gpu_tensor_mean` | `(gt: GpuTensor) -> f32` | Mean of all f32 elements, or 0 if empty. |

### `hardware.flow`

Hardware / RTL Module - Clock Domains and Partitions  Primitives for physical hardware deployment, clock domain crossing (CDC),

**Structs:** `ClockDomain`, `Register`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `register_new` | `<T>(initial: T) -> Register<T>` | - |
| `register_read` | `<T>(reg: Register<T>) -> T` | - |
| `cdc_sync` | `<TargetRate, T>(val: T) -> T` | Emulate a clock domain crossing (CDC) synchronizer. In a software simulation, this is a pass-through. In an RTL backend, this lowers to a multi-stage flip-flop synchronizer bridging the source clock domain to the `TargetRate` clock domain. |

### `http_client.flow`

An HTTP/1.1 client.  import std.http_client { HttpReply, http_get, http_reply_free }

**Structs:** `HttpCall`, `HttpReply`, `HttpClient`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `http_encode` | `(out: ptr<ByteBuf>, text: string) -> void` | Text as part of an address: `a b&c` is `a%20b%26c`. |
| `http_client_new` | `() -> HttpClient` | The connection |
| `http_client_free` | `(c: ptr<HttpClient>) -> void` | - |
| `http_call_new` | `(method: string, url: string) -> HttpCall` | Calls |
| `http_call_free` | `(call: ptr<HttpCall>) -> void` | - |
| `http_reply_free` | `(reply: ptr<HttpReply>) -> void` | - |
| `http_client_fetch` | `(c: ptr<HttpClient>, call: ptr<HttpCall>) -> HttpReply` | - |
| `http_fetch` | `(call: ptr<HttpCall>) -> HttpReply` | One call on a connection of its own. |
| `http_get` | `(url: string) -> HttpReply` | - |
| `http_post` | `(url: string, content_type: string, body: string) -> HttpReply` | POST a body of the given type. |

### `http_message.flow`

HTTP/1.1 messages: read a request from bytes, build a response, write it.  Nothing here opens a socket. std.http_server does, and calls a handler of

**Structs:** `HttpRequest`, `HttpResponse`, `HttpReader`

**Constants:**

- `HTTP_MORE: i32`
- `HTTP_READY: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `http_request_new` | `() -> HttpRequest` | Requests |
| `http_request_clear` | `(req: ptr<HttpRequest>) -> void` | Drop what belongs to the last request. The struct is then ready for the next one. |
| `http_request_free` | `(req: ptr<HttpRequest>) -> void` | - |
| `http_header` | `(req: ptr<HttpRequest>, name: string) -> string` | The value of a header, or "". Upper and lower case are the same in `name`. |
| `http_has_header` | `(req: ptr<HttpRequest>, name: string) -> bool` | - |
| `http_route` | `(req: ptr<HttpRequest>, method: string, pattern: string) -> bool` | Whether the request is `method` on a path of this shape. `:name` stands for one part of the path, and `*` at the end for the rest of it. A GET route also takes HEAD. |
| `http_param` | `(req: ptr<HttpRequest>, name: string) -> string` | The part of the path that `:name` (or "*") stands for in the route that matched, decoded. "" when the route has no such name. |
| `http_query` | `(req: ptr<HttpRequest>, name: string) -> string` | The value of `name` in the query, decoded, or "". |
| `http_has_query` | `(req: ptr<HttpRequest>, name: string) -> bool` | - |
| `http_form` | `(req: ptr<HttpRequest>, name: string) -> string` | The value of `name` in a form that a browser posted, decoded, or "". |
| `http_reader_new` | `(max_head: i64, max_body: i64) -> HttpReader` | - |
| `http_reader_free` | `(r: ptr<HttpReader>) -> void` | - |
| `http_reader_room` | `(r: ptr<HttpReader>, n: i64) -> ptr<u8>` | Room for n more bytes. Write them there, then call http_reader_fill with how many there are. |
| `http_reader_fill` | `(r: ptr<HttpReader>, n: i64) -> void` | - |
| `http_reader_put` | `(r: ptr<HttpReader>, p: ptr<u8>, n: i64) -> void` | - |
| `http_reader_started` | `(r: ptr<HttpReader>) -> bool` | Whether part of a request has arrived. |
| `http_reader_in_body` | `(r: ptr<HttpReader>) -> bool` | Whether the head is in and the body is not. |
| `http_reader_restart` | `(r: ptr<HttpReader>) -> void` | Forget all bytes, for a new connection. |
| `http_reader_next` | `(r: ptr<HttpReader>, req: ptr<HttpRequest>) -> void` | Go to the next request of the connection. Its first bytes can be here. |
| `http_read` | `(r: ptr<HttpReader>, req: ptr<HttpRequest>) -> i32` | Look at the bytes that arrived. HTTP_READY when `req` is a whole request, HTTP_MORE when more bytes are needed, else the status to refuse with. After a request, call http_reader_next. After a refusal, close the connection: where the next request starts is not known. |
| `http_read_reply` | `(r: ptr<HttpReader>, reply: ptr<HttpRequest>, no_body: bool, ended: bool) -> i32` | The same for a reply. Its status goes to r.status, and its headers and body to `reply`. `no_body` is for the reply to a HEAD, and `ended` tells that the other side has closed the connection. Any result but HTTP_READY and HTTP_MORE means that the reply cannot be read: 413 and 431 when it is over |
| `http_response_new` | `() -> HttpResponse` | Responses |
| `http_response_clear` | `(res: ptr<HttpResponse>) -> void` | - |
| `http_response_free` | `(res: ptr<HttpResponse>) -> void` | - |
| `http_set_header` | `(res: ptr<HttpResponse>, name: string, value: string) -> bool` | Add a header. A name or a value that would break the message, such as one with a line end in it, is left out and gives false. So are Content-Length, Transfer-Encoding and Connection, which http_write takes care of. |
| `http_bytes` | `(res: ptr<HttpResponse>, content_type: string, p: ptr<u8>, n: i64) -> void` | n bytes of the given type as the whole body. A file put into the program with embed_file goes out this way. |
| `http_text` | `(res: ptr<HttpResponse>, text: string) -> void` | - |
| `http_html` | `(res: ptr<HttpResponse>, text: string) -> void` | - |
| `http_json` | `(res: ptr<HttpResponse>, text: string) -> void` | `text` is JSON already. |
| `http_add` | `(res: ptr<HttpResponse>, text: string) -> void` | Add to the end of the body. Nothing is allocated for the joined text, so this is the way to build a page from parts: a `+` between strings keeps its result until the program ends. |
| `http_add_escaped` | `(res: ptr<HttpResponse>, text: string) -> void` | Add text from outside to an HTML page. The characters that have a meaning in HTML are written as entities, in an attribute's quotes too. |
| `http_error` | `(res: ptr<HttpResponse>, status: i32) -> void` | A status and its name as the body, in place of what was there. |
| `http_redirect` | `(res: ptr<HttpResponse>, status: i32, to_url: string) -> void` | Send the browser to another address. 303 makes it a GET, 308 repeats the request there. |
| `http_status_name` | `(status: i32) -> string` | - |
| `http_date` | `(out: ptr<ByteBuf>, seconds: i64) -> void` | Seconds since 1970 as "Sun, 06 Nov 1994 08:49:37 GMT". |
| `http_write` | `(out: ptr<ByteBuf>, req: ptr<HttpRequest>, res: ptr<HttpResponse>, keep: bool, seconds: i64) -> void` | Append the response to `out` as it goes over the wire. `keep` says that the connection stays open after it, and `seconds` is the time now. |

### `http_server.flow`

An HTTP/1.1 server.  import std.http_server

**Structs:** `HttpServer`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `http_server_open` | `(host: string, port: i32, handler: (ptr<HttpRequest>, ptr<HttpResponse>) -> void) -> HttpServer` | Take connections at a numeric address. "127.0.0.1" is this machine alone, and "0.0.0.0" every network it is on. The listener of the result is negative when the address cannot be used. |
| `http_server_step` | `(s: ptr<HttpServer>, timeout_ms: i32) -> i32` | Wait for the network for at most timeout_ms milliseconds and do what there is to do. Returns how many requests were answered, or a negative number when the wait failed. |
| `http_server_run` | `(s: ptr<HttpServer>) -> i32` | Serve until a handler calls http_server_stop. Returns 0, or a negative number when waiting for the network failed. |
| `http_server_stop` | `(s: ptr<HttpServer>) -> void` | Leave http_server_run once the current round is over. |
| `http_server_close` | `(s: ptr<HttpServer>) -> void` | - |
| `http_serve` | `(port: i32, handler: (ptr<HttpRequest>, ptr<HttpResponse>) -> void) -> i32` | Serve this machine at `port` until the program ends. Returns 1 after printing why when the port cannot be used. |

### `https.flow`

HTTPS: std.http_server and std.http_client with std.tls under them.  let reply: HttpReply = https_get("https://example.com/")

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `https_client_new` | `() -> HttpClient` | A client for http and https addresses. When TLS cannot be set up, https addresses are refused and tls_error says why. Free it with https_client_free. |
| `https_client_free` | `(c: ptr<HttpClient>) -> void` | - |
| `https_fetch` | `(call: ptr<HttpCall>) -> HttpReply` | One call on a connection of its own. |
| `https_get` | `(url: string) -> HttpReply` | - |
| `https_server_open` | `(host: string, port: i32, cert_file: string, key_file: string, handler: (ptr<HttpRequest>, ptr<HttpResponse>) -> void) -> HttpServer` | Take connections as http_server_open does, over TLS. The listener is negative when the address or a file cannot be used, and tls_error has the text for a file. Close it with https_server_close. |
| `https_server_close` | `(s: ptr<HttpServer>) -> void` | - |

### `interrupt.flow`

Interrupt management and hardware barriers for embedded and bare-metal systems.  Provides global interrupt control, critical sections,

**Structs:** `CriticalSection`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `interrupt_enable` | `() -> void` | Globally enable interrupts. |
| `interrupt_disable` | `() -> u32` | Globally disable interrupts. Returns the previous interrupt state. |
| `interrupt_restore` | `(prev: u32) -> void` | Restore previous interrupt state. |
| `interrupt_is_enabled` | `() -> bool` | Check if interrupts are globally enabled. |
| `critical_section_enter` | `() -> CriticalSection` | Enter a critical section, disabling interrupts and saving previous state. |
| `critical_section_exit` | `(cs: CriticalSection) -> void` | Exit a critical section, restoring the prior interrupt state. |
| `data_memory_barrier` | `() -> void` | Data memory barrier (DMB): ensures that all memory accesses before the barrier complete before any memory access after the barrier. |
| `data_sync_barrier` | `() -> void` | Data synchronization barrier (DSB): ensures that all instructions before the barrier complete before executing any instruction after the barrier. |
| `instruction_sync_barrier` | `() -> void` | Instruction synchronization barrier (ISB): flushes the pipeline and prefetches subsequent instructions from the cache or memory. |
| `irq_enable` | `(irq: i32) -> bool` | Enable an IRQ line (0 <= irq < 64). |
| `irq_disable` | `(irq: i32) -> bool` | Disable an IRQ line (0 <= irq < 64). |
| `irq_is_enabled` | `(irq: i32) -> bool` | Query whether an IRQ line is enabled. |
| `irq_set_pending` | `(irq: i32) -> bool` | Mark an IRQ as pending. |
| `irq_clear_pending` | `(irq: i32) -> bool` | Clear pending status for an IRQ line. |
| `irq_is_pending` | `(irq: i32) -> bool` | Query whether an IRQ line is pending. |
| `irq_reset_all` | `() -> void` | Reset all software IRQ lines. |

### `io.flow`

Buffered file I/O for short jobs (#747).  Reads and writes use fread/fwrite of a known size, not per-character

**Structs:** `FileRead`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `print_benchmark` | `(name: string, time: f64) -> void` | Print a benchmark name and elapsed time. Kept for existing callers. |
| `io_read_file` | `(path: string) -> FileRead` | Read the whole file at `path` in one buffered fread. The result is NUL-terminated. Files larger than 2^31-1 bytes are refused (ok = false) rather than silently truncated. A directory open is treated as empty on both Linux and macOS, matching the tool helper. |
| `io_write_bytes` | `(path: string, buf: ptr<u8>, n: i64) -> bool` | Write `n` bytes from `buf` to `path`, replacing the file. False when the open or the write fails (including a short write). |
| `io_write_file` | `(path: string, text: string) -> bool` | Write a NUL-terminated string. The terminator is not written. |
| `io_read_text` | `(path: string) -> FileRead` | Read the file as UTF-8 text. Same buffered path as `io_read_file`, then a linear well-formedness scan. On invalid UTF-8, ok is false and `data` still holds the raw bytes so the caller can inspect them. A missing file is ok = false with len = 0. |
| `io_read_into` | `(path: string, buf: ptr<u8>, cap: i64) -> i64` | Read up to `cap` bytes into a caller-owned buffer. Returns the number of bytes stored, or -1 on open failure. The buffer is not NUL-terminated. |

### `json_index.flow`

std.json_index: where the parts of a JSON text are.  A JSON parser spends most of its time finding things: the end of a string,

**Structs:** `JsonIndex`

**Constants:**

- `JSON_INDEX_AHEAD: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `json_index` | `(src: ptr<u8>, n: i32) -> JsonIndex` | The index of the n bytes at src. The bytes have to stay until it is closed. |
| `ji_need` | `(ix: ptr<JsonIndex>) -> void` | - |
| `ji_more` | `(ix: ptr<JsonIndex>) -> bool` | - |
| `ji_place` | `(ix: ptr<JsonIndex>, k: i32) -> i32` | - |
| `ji_byte` | `(ix: ptr<JsonIndex>, k: i32) -> u8` | - |
| `ji_skip` | `(ix: ptr<JsonIndex>, k: i32) -> void` | - |
| `ji_close` | `(ix: ptr<JsonIndex>) -> void` | - |

### `json_path.flow`

JSONPath (RFC 9535): find values in JSON text.  let m: JsonMatches = json_path(text, "$.store.book[?@.price < 10].title")

**Structs:** `JsonMatches`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `json_path_bytes` | `(text: ptr<u8>, n: i64, path: string) -> JsonMatches` | The values of the n bytes of JSON at `text` that `path` names, in the order of RFC 9535. |
| `json_path` | `(text: string, path: string) -> JsonMatches` | - |
| `json_match` | `(m: ptr<JsonMatches>, i: i32) -> string` | Match i as it stands in the text, or "" when there is no such match. The string is good until the next call for the same matches. |
| `json_matches_free` | `(m: ptr<JsonMatches>) -> void` | - |

### `json_pull.flow`

std.json_pull: a pull parser for JSON text.  The parser reads one event at a time from a buffer and allocates nothing.

**Structs:** `JsonPull`, `JsonPieces`

**Constants:**

- `JP_END: i32`
- `JP_ERROR: i32`
- `JP_OBJECT: i32`
- `JP_OBJECT_END: i32`
- `JP_ARRAY: i32`
- `JP_ARRAY_END: i32`
- `JP_KEY: i32`
- `JP_STRING: i32`
- `JP_NUMBER: i32`
- `JP_TRUE: i32`
- `JP_FALSE: i32`
- `JP_NULL: i32`
- `JP_MAX_DEPTH: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `json_pull_new` | `(buf: span<u8>) -> JsonPull` | - |
| `json_pull_next` | `(p: ptr<JsonPull>) -> i32` | The next event: one of the JP_ constants. After JP_KEY, JP_STRING and JP_NUMBER the text is `p.len` bytes at `p.buf[p.at]`. |
| `json_pull_f64` | `(p: ptr<JsonPull>) -> f64` | The last number as a double, correctly rounded. |
| `json_pull_text` | `(p: ptr<JsonPull>, out: span<mut u8>) -> i64` | Write the last key or string to `out` with its escapes decoded, as UTF-8. `out` needs p.len elements at most: decoded text is never longer than its source. Returns the number of bytes written, or -1 for an escape that JSON does not have or a surrogate with no partner. |
| `json_pieces` | `(p: ptr<JsonPull>) -> JsonPieces` | Read the last key or string in pieces. It suits a reader that hashes, compares or writes the text: json_pull_text needs a buffer and a copy. |
| `json_piece_next` | `(t: ptr<JsonPieces>) -> i32` | Move to the next piece: `t.text`, valid until the next call. Returns 1 for a piece, 0 at the end of the text and -1 for an escape that JSON does not have. |

### `keys.flow`

Keyboard constants for gfx programs.  Every backend speaks macOS NSEvent virtual keycodes, because that is what the

*No `export` items found (internal / extern-only module).*

### `list.flow`

@module stdlib.list @means  List<T>, a growable array of any type.

**Structs:** `List`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `list_new` | `<T>() -> List<T>` | An empty list. It takes no memory until the first push. |

### `logpkg.flow`

Minimal logging package for tests/examples.

*No `export` items found (internal / extern-only module).*

### `map.flow`

@module stdlib.map @means  Map<V>, a hash map from strings to any type.

**Structs:** `Map`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `map_new` | `<V>() -> Map<V>` | - |

### `math.flow`

Math Module - Exported functions and constants This module demonstrates FLOW's export system

**Constants:**

- `PI: f32`
- `E: f32`
- `GOLDEN_RATIO: f32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `add` | `(a: f32, b: f32) -> f32` | Add two f32 values: a + b. |
| `subtract` | `(a: f32, b: f32) -> f32` | Subtract two f32 values: a - b. |
| `multiply` | `(a: f32, b: f32) -> f32` | Multiply two f32 values: a * b. |
| `divide` | `(a: f32, b: f32) -> f32` | Divide a by b; returns 0 and prints on division by zero. |
| `power` | `(base: f32, exponent: f32) -> f32` | Integer-power via repeated multiply; supports negative exponents as reciprocal. Exponent is treated as a whole number (loop count) rather than a general real power. |
| `sin` | `(x: f32) -> f32` | - |
| `cos` | `(x: f32) -> f32` | - |
| `sqrt` | `(x: f32) -> f32` | - |
| `fabs` | `(x: f32) -> f32` | - |
| `abs` | `(x: f32) -> f32` | - |
| `tan` | `(x: f32) -> f32` | - |
| `log` | `(x: f32) -> f32` | - |
| `exp` | `(x: f32) -> f32` | - |
| `fibonacci` | `(n: i32) -> i32` | nth Fibonacci number (F(0)=0, F(1)=1); returns 0 for n <= 0. |
| `gcd` | `(a: i32, b: i32) -> i32` | Greatest common divisor of a and b (Euclidean algorithm). |
| `lcm` | `(a: i32, b: i32) -> i32` | Least common multiple of a and b: \|a*b\|/gcd(a,b). |
| `is_prime` | `(n: i32) -> bool` | True if n is prime; false for n <= 1. Trial division up to sqrt(n). |
| `factorial_big` | `(n: i32) -> i64` | Factorial n! as i64; returns 1 for n <= 1. Watch for overflow on large n. |

### `memory.flow`

Manual memory management: real libc heap (C backend)  Flow has no GC. Heap memory is yours to allocate and free.

**Structs:** `Arena`, `FrameArena`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `sizeof_i8` | `() -> i64` | ── Sizes ────────────────────────────────────────────────────────── |
| `sizeof_i32` | `() -> i64` | - |
| `sizeof_i64` | `() -> i64` | - |
| `sizeof_f32` | `() -> i64` | - |
| `sizeof_f64` | `() -> i64` | - |
| `sizeof_ptr` | `() -> i64` | - |
| `alignof_i32` | `() -> i64` | - |
| `alignof_i64` | `() -> i64` | - |
| `alignof_f32` | `() -> i64` | - |
| `alignof_f64` | `() -> i64` | - |
| `is_power_of_two` | `(value: i64) -> bool` | ── Alignment helpers ─────────────────────────────────────────────── |
| `align_up` | `(size: i64, alignment: i64) -> i64` | -1 signals invalid/overflowing alignment. Never compute size+mask before establishing that it fits in signed 64-bit arithmetic. |
| `align_down` | `(size: i64, alignment: i64) -> i64` | - |
| `alloc_bytes` | `(size: i64) -> ptr<void>` | ── Typed heap helpers ────────────────────────────────────────────── |
| `alloc_zeroed` | `(size: i64) -> ptr<void>` | - |
| `alloc_i32` | `(count: i64) -> ptr<i32>` | - |
| `alloc_f32` | `(count: i64) -> ptr<f32>` | - |
| `alloc_f64` | `(count: i64) -> ptr<f64>` | - |
| `memory_zero_i32` | `(p: ptr<i32>, count: i64) -> void` | - |
| `memory_copy_i32` | `(dst: ptr<i32>, src: ptr<i32>, count: i64) -> void` | - |
| `grow_uninit` | `(p: ptr<void>, new_size: i64) -> ptr<void>` | ── Uninitialized growth helpers (#424) ───────────────────────────── realloc without zeroing the new region. Callers must initialize every new element before reading it. Use grow_zeroed when zero-fill is needed. |
| `grow_zeroed` | `(p: ptr<void>, old_size: i64, new_size: i64) -> ptr<void>` | - |
| `alloc_uninit` | `(elem_size: i64, count: i64) -> ptr<void>` | Allocate exactly count * elem_size bytes, no minimum capacity floor. Callers must initialize elements before reading. |
| `arena_create` | `(capacity: i64) -> Arena` | - |
| `arena_alloc` | `(arena: ptr<Arena>, size: i64) -> ptr<void>` | - |
| `arena_alloc_i32` | `(arena: ptr<Arena>, count: i64) -> ptr<i32>` | - |
| `arena_alloc_f32` | `(arena: ptr<Arena>, count: i64) -> ptr<f32>` | - |
| `arena_reset` | `(arena: ptr<Arena>) -> void` | - |
| `arena_destroy` | `(arena: ptr<Arena>) -> void` | - |
| `arena_used` | `(arena: Arena) -> i64` | - |
| `arena_remaining` | `(arena: Arena) -> i64` | - |
| `frame_arena_create` | `(capacity: i64) -> FrameArena` | - |
| `frame_arena_destroy` | `(f: ptr<FrameArena>) -> void` | - |
| `frame_begin` | `(f: ptr<FrameArena>) -> void` | Reset the frame. This is the whole deallocation. |
| `frame_alloc` | `(f: ptr<FrameArena>, size: i64) -> ptr<void>` | - |
| `frame_alloc_i32` | `(f: ptr<FrameArena>, count: i64) -> ptr<i32>` | - |
| `frame_alloc_f32` | `(f: ptr<FrameArena>, count: i64) -> ptr<f32>` | - |
| `frame_alloc_f64` | `(f: ptr<FrameArena>, count: i64) -> ptr<f64>` | - |
| `frame_end` | `(f: ptr<FrameArena>) -> void` | Close the frame: record the high-water mark so a fixed capacity can be sized from a real run, and count the frame. |
| `frame_used` | `(f: FrameArena) -> i64` | - |
| `frame_remaining` | `(f: FrameArena) -> i64` | - |
| `frame_high_water` | `(f: FrameArena) -> i64` | - |
| `frame_count` | `(f: FrameArena) -> i64` | - |

### `memory_simple.flow`

Memory Management Module Provides low-level memory allocation, manipulation, and safety functions

**Structs:** `MemoryPool`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `malloc` | `(size: i32) -> i32` | Memory allocation functions |
| `calloc` | `(nmemb: i32, size: i32) -> i32` | - |
| `realloc` | `(ptr: i32, size: i32) -> i32` | - |
| `free` | `(ptr: i32) -> void` | - |
| `aligned_alloc` | `(alignment: i32, size: i32) -> i32` | - |
| `memcpy` | `(dest: i32, src: i32, n: i32) -> i32` | Memory manipulation functions |
| `memmove` | `(dest: i32, src: i32, n: i32) -> i32` | - |
| `memset` | `(dest: i32, c: i32, n: i32) -> i32` | - |
| `memcmp` | `(s1: i32, s2: i32, n: i32) -> i32` | - |
| `is_power_of_two` | `(value: i32) -> bool` | Memory alignment and layout functions |
| `alignof_i32` | `() -> i32` | - |
| `alignof_f32` | `() -> i32` | - |
| `alignof_i8` | `() -> i32` | - |
| `sizeof_i32` | `() -> i32` | - |
| `sizeof_f32` | `() -> i32` | - |
| `sizeof_i8` | `() -> i32` | - |
| `offset_of_Point` | `(field: string) -> i32` | - |
| `is_aligned` | `(ptr: i32, alignment: i32) -> bool` | - |
| `align_up` | `(size: i32, alignment: i32) -> i32` | - |
| `align_down` | `(size: i32, alignment: i32) -> i32` | - |
| `memory_check` | `(ptr: i32, size: i32) -> bool` | Memory safety and debugging functions |
| `memory_check_write` | `(ptr: i32, size: i32) -> bool` | - |
| `memory_fill_pattern` | `(ptr: i32, pattern: i32, count: i32) -> void` | - |
| `memory_zero` | `(ptr: i32, size: i32) -> void` | - |
| `memory_copy_nonoverlapping` | `(dest: i32, src: i32, n: i32) -> void` | - |
| `memory_copy_overlapping` | `(dest: i32, src: i32, n: i32) -> void` | - |
| `alloca` | `(size: i32) -> i32` | Stack allocation functions |
| `stack_array_i32` | `(count: i32) -> i32` | - |
| `stack_array_f32` | `(count: i32) -> i32` | - |
| `memory_pool_create` | `(size: i32) -> MemoryPool` | - |
| `memory_pool_alloc` | `(pool: MemoryPool, size: i32, alignment: i32) -> i32` | - |
| `memory_pool_reset` | `(pool: MemoryPool) -> void` | - |
| `memory_pool_destroy` | `(pool: MemoryPool) -> void` | - |
| `memory_dump` | `(ptr: i32, size: i32, bytes_per_line: i32) -> void` | Memory debugging utilities |
| `memory_validate` | `(ptr: i32, size: i32) -> bool` | - |
| `format_hex` | `(value: i32) -> string` | Helper functions |
| `format_hex_ptr` | `(ptr: i32) -> string` | - |

### `memory_working.flow`

Simple Memory Management Module Basic memory allocation and manipulation functions

**Structs:** `MemoryPool`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `malloc` | `(size: i32) -> i32` | Memory allocation functions |
| `calloc` | `(nmemb: i32, size: i32) -> i32` | - |
| `realloc` | `(ptr: i32, size: i32) -> i32` | - |
| `free` | `(ptr: i32) -> i32` | - |
| `aligned_alloc` | `(alignment: i32, size: i32) -> i32` | - |
| `memcpy` | `(dest: i32, src: i32, n: i32) -> i32` | Memory manipulation functions |
| `memmove` | `(dest: i32, src: i32, n: i32) -> i32` | - |
| `memset` | `(dest: i32, c: i32, n: i32) -> i32` | - |
| `memcmp` | `(s1: i32, s2: i32, n: i32) -> i32` | - |
| `is_power_of_two` | `(value: i32) -> bool` | Memory alignment and layout functions |
| `alignof_i32` | `() -> i32` | - |
| `alignof_f32` | `() -> i32` | - |
| `alignof_i8` | `() -> i32` | - |
| `sizeof_i32` | `() -> i32` | - |
| `sizeof_f32` | `() -> i32` | - |
| `sizeof_i8` | `() -> i32` | - |
| `offset_of_Point` | `(field: string) -> i32` | - |
| `is_aligned` | `(ptr: i32, alignment: i32) -> bool` | - |
| `align_up` | `(size: i32, alignment: i32) -> i32` | - |
| `align_down` | `(size: i32, alignment: i32) -> i32` | - |
| `memory_check` | `(ptr: i32, size: i32) -> bool` | Memory safety and debugging functions |
| `memory_check_write` | `(ptr: i32, size: i32) -> bool` | - |
| `memory_fill_pattern` | `(ptr: i32, pattern: i32, count: i32) -> i32` | - |
| `memory_zero` | `(ptr: i32, size: i32) -> i32` | - |
| `memory_copy_nonoverlapping` | `(dest: i32, src: i32, n: i32) -> i32` | - |
| `memory_copy_overlapping` | `(dest: i32, src: i32, n: i32) -> i32` | - |
| `alloca` | `(size: i32) -> i32` | Stack allocation functions |
| `stack_array_i32` | `(count: i32) -> i32` | - |
| `stack_array_f32` | `(count: i32) -> i32` | - |
| `memory_pool_create` | `(size: i32) -> MemoryPool` | - |
| `memory_pool_alloc` | `(pool: MemoryPool, size: i32, alignment: i32) -> i32` | - |
| `memory_pool_reset` | `(pool: MemoryPool) -> i32` | - |
| `memory_pool_destroy` | `(pool: MemoryPool) -> i32` | - |
| `memory_dump` | `(ptr: i32, size: i32, bytes_per_line: i32) -> i32` | Memory debugging utilities |
| `memory_validate` | `(ptr: i32, size: i32) -> bool` | - |
| `format_hex` | `(value: i32) -> string` | Helper functions |
| `format_hex_ptr` | `(ptr: i32) -> string` | - |

### `ml_nn.flow`

ML neural-network building blocks (stdlib) Import: import "stdlib/ml_nn.flow" MLIR-first training via tensor ops + ptr-based SGD

*No `export` items found (internal / extern-only module).*

### `ml_opt.flow`

ML optimizers (stdlib) Import: import "stdlib/ml_opt.flow"

*No `export` items found (internal / extern-only module).*

### `mmio.flow`

Memory-mapped I/O (MMIO) primitives These use volatile C primitives via builtins or C implementations.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `mmio_read_u32` | `(addr: ptr<u32>) -> u32` | - |
| `mmio_write_u32` | `(addr: ptr<u32>, val: u32) -> void` | - |
| `mmio_read_u16` | `(addr: ptr<u16>) -> u16` | - |
| `mmio_write_u16` | `(addr: ptr<u16>, val: u16) -> void` | - |
| `mmio_read_u8` | `(addr: ptr<u8>) -> u8` | - |
| `mmio_write_u8` | `(addr: ptr<u8>, val: u8) -> void` | - |

### `modelcheck.flow`

An explicit-state model checker.  A model is three things: an initial state, a step function and an

**Structs:** `McReport`

**Constants:**

- `MC_PROVED: i32`
- `MC_REFUTED: i32`
- `MC_OUT_OF_RANGE: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `mc_explore` | `(init: i64, n_actions: i32, cap: i32, step: (i64, i32) -> i64, check: (i64) -> i32) -> McReport` | - |

### `net.flow`

FLOW Networking Standard Library TCP/UDP sockets. std.http_message and std.http_server serve HTTP.

*No `export` items found (internal / extern-only module).*

### `nn.flow`

Minimal Neural Network utilities (stdlib)  Purpose: reusable training/prediction for tiny MLPs with explicit backprop.

**Structs:** `Net2x2x1`, `Grads2x2x1`, `Net2x4x1`, `Grads2x4x1`, `Net2x8x1`, `Grads2x8x1`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `net2x2x1_param_get` | `(net: Net2x2x1, idx: i32) -> f32` | - |
| `net2x2x1_param_set` | `(net: Net2x2x1, idx: i32, value: f32) -> Net2x2x1` | - |
| `net2x2x1_grad_get` | `(g: Grads2x2x1, idx: i32) -> f32` | - |
| `net2x2x1_predict` | `(net: Net2x2x1, x0: f32, x1: f32) -> f32` | - |
| `net2x2x1_loss_xor` | `(net: Net2x2x1) -> f32` | - |
| `net2x2x1_grads_xor` | `(net: Net2x2x1) -> Grads2x2x1` | - |
| `net2x2x1_step` | `(net: Net2x2x1, grads: Grads2x2x1, lr: f32) -> Net2x2x1` | - |
| `net2x2x1_gradcheck_xor` | `(net: Net2x2x1, eps: f32) -> f32` | - |
| `net2x4x1_predict` | `(net: Net2x4x1, x0: f32, x1: f32) -> f32` | - |
| `net2x4x1_loss_xor` | `(net: Net2x4x1) -> f32` | - |
| `net2x4x1_grads_xor` | `(net: Net2x4x1) -> Grads2x4x1` | - |
| `net2x4x1_step` | `(net: Net2x4x1, grads: Grads2x4x1, lr: f32) -> Net2x4x1` | - |
| `net2x8x1_predict` | `(net: Net2x8x1, x0: f32, x1: f32) -> f32` | - |
| `net2x8x1_loss_xor` | `(net: Net2x8x1) -> f32` | - |
| `net2x8x1_grads_xor` | `(net: Net2x8x1) -> Grads2x8x1` | - |
| `net2x8x1_step` | `(net: Net2x8x1, grads: Grads2x8x1, lr: f32) -> Net2x8x1` | - |

### `nn_autogen.flow`

Auto-generated backprop for XOR loss (2x2x1) via flow tool grad flow  This file demonstrates "no hand-written backprop": gradients are generated from

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `net2x2x1_grads_xor_autogen` | `(net: Net2x2x1) -> Grads2x2x1` | Convert Grad_xor_loss_clean (generated) to Grads2x2x1 (stdlib shape) |

### `nn_xor_loss_clean.flow`

XOR loss with helper functions (for cleaner gradient codegen demo)  This version uses multi-arg helper functions instead of inlining everything.

*No `export` items found (internal / extern-only module).*

### `nn_xor_loss_clean_grad.flow`

*No `export` items found (internal / extern-only module).*

### `nn_xor_loss_params.flow`

Input file for codegen: scalar XOR loss over parameters Constraint: codegen supports only 1-arg calls, so we inline everything.

*No `export` items found (internal / extern-only module).*

### `nn_xor_loss_params_grad.flow`

*No `export` items found (internal / extern-only module).*

### `option.flow`

Option Type Represents an optional value: either Some(value) or None

*No `export` items found (internal / extern-only module).*

### `orchestrate.flow`

std.orchestrate: composition combinators for the Structural Orchestration Algebra (#723), as a library with no new syntax.

**Structs:** `Fanout2_i32`, `Fanout3_i32`, `Fanout2_f32`, `Fanout3_f32`, `Fanout2_Result_i32`, `Joined2_i32`, `PlanStage`, `Plan`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `seq_i32` | `(f: (i32) -> i32, g: (i32) -> i32, a: i32) -> i32` | - |
| `seq_f32` | `(f: (f32) -> f32, g: (f32) -> f32, a: f32) -> f32` | - |
| `fanout2_i32` | `(f: (i32) -> i32, g: (i32) -> i32, a: i32) -> Fanout2_i32` | - |
| `fanout3_i32` | `(f: (i32) -> i32, g: (i32) -> i32, h: (i32) -> i32, a: i32) -> Fanout3_i32` | - |
| `fanout2_f32` | `(f: (f32) -> f32, g: (f32) -> f32, a: f32) -> Fanout2_f32` | - |
| `fanout3_f32` | `(f: (f32) -> f32, g: (f32) -> f32, h: (f32) -> f32, a: f32) -> Fanout3_f32` | - |
| `seq_result_i32` | `( f: (i32) -> Result_i32_string, g: (i32) -> Result_i32_string, a: i32 ) -> Result_i32_string` | f, then g on f's value. An error from f is returned without calling g. |
| `fanout2_result_i32` | `( f: (i32) -> Result_i32_string, g: (i32) -> Result_i32_string, a: i32 ) -> Fanout2_Result_i32` | Runs both branches and keeps both results; the caller picks a join. |
| `join2_result_i32` | `(f2: Fanout2_Result_i32) -> Joined2_i32` | Join that requires every branch: ok with both values when both succeed, otherwise the error of the first failed branch in order. |
| `join2_first_ok_i32` | `(f2: Fanout2_Result_i32) -> Result_i32_string` | Join that accepts the first successful branch in order, for an optional branch with a fallback. The error of the last branch when neither succeeds. |
| `plan_new` | `(name: string) -> Plan` | - |
| `plan_add` | `(p: Plan, stage: string) -> Plan` | plan_add: the same plan with one stage at the end. A full plan comes back unchanged, and plan_full says so, so a shortened description stays visible. |
| `plan_len` | `(p: Plan) -> i32` | - |
| `plan_full` | `(p: Plan) -> bool` | - |
| `plan_stage_name` | `(p: Plan, i: i32) -> string` | plan_stage_name: the stage at `i`, or "" when `i` is outside the plan. |
| `plan_describe` | `(p: Plan) -> string` | plan_describe: "name: first -> second", and "name: empty" with no stages. |

### `os.flow`

errno, signals and the C constants that go with them (issue #1075).  import std.os { os_errno, os_signal_watch, os_signal_take, SIGINT, EINTR }

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `os_errno` | `() -> i32` | errno after the last failed system call. |
| `os_set_errno` | `(e: i32) -> void` | - |
| `os_strerror` | `(e: i32) -> string` | strerror(e): the system's text for an errno value. |
| `os_signal_watch` | `(sig: i32) -> bool` | Count deliveries of `sig` instead of taking its default action. False when the signal cannot be caught (SIGKILL, SIGSTOP) or is out of range. |
| `os_signal_take` | `(sig: i32) -> i32` | Deliveries of a watched `sig` since the last call; resets the count. |
| `os_signal_pending` | `(sig: i32) -> i32` | Deliveries of a watched `sig` not yet taken. |
| `os_signal_handle` | `(sig: i32, handler: ptr<void>) -> bool` | Run `handler`, a Flow function taking the signal number as i32, when `sig` arrives. Pass it as `name as ptr<void>`. |
| `os_signal_ignore` | `(sig: i32) -> bool` | - |
| `os_signal_default` | `(sig: i32) -> bool` | - |
| `os_raise` | `(sig: i32) -> i32` | Send `sig` to this process. |

### `planet.flow`

planet: a procedural planet as a system that evolves through time.  A planet is not a texture. It is the fixed point of a few slow processes

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `pl_minf` | `(a: f32, b: f32) -> f32` | Scalar helpers |
| `pl_maxf` | `(a: f32, b: f32) -> f32` | - |
| `pl_clampf` | `(v: f32, lo: f32, hi: f32) -> f32` | - |
| `pl_smoothstep` | `(e0: f32, e1: f32, x: f32) -> f32` | - |
| `pl_lerpf` | `(a: f32, b: f32, t: f32) -> f32` | - |
| `planet_seed` | `(s: u32) -> void` | Deterministic RNG: a 32-bit LCG (Numerical Recipes constants). |
| `planet_current_seed` | `() -> u32` | - |
| `pvec3` | `(x: f32, y: f32, z: f32) -> PVec3` | Vector helpers |
| `pv_norm` | `(a: PVec3) -> PVec3` | - |
| `pv_dot` | `(a: PVec3, b: PVec3) -> f32` | - |
| `pv_cross` | `(a: PVec3, b: PVec3) -> PVec3` | - |
| `pv_sub` | `(a: PVec3, b: PVec3) -> PVec3` | - |
| `planet_cell_at_dir` | `(dx: f32, dy: f32, dz: f32) -> i32` | Inverse cubesphere lookup: the cell containing a direction. |
| `planet_cell_at_lonlat` | `(lon_deg: f32, lat_deg: f32) -> i32` | - |
| `planet_init` | `() -> bool` | - |
| `planet_stage_ms` | `(slot: i32) -> f32` | - |
| `planet_stage_grid` | `() -> void` | Stage 1. Sample positions, cell areas and the eight-neighbour graph. |
| `planet_cell_dist` | `(i: i32, j: i32) -> f32` | Great-circle distance between two cells, kilometres. |
| `planet_cell_area_km2` | `(i: i32) -> f32` | - |
| `planet_cells` | `() -> i32` | - |
| `planet_face_n` | `() -> i32` | - |
| `planet_pos_x` | `(i: i32) -> f32` | - |
| `planet_pos_y` | `(i: i32) -> f32` | - |
| `planet_pos_z` | `(i: i32) -> f32` | - |
| `planet_pos` | `(i: i32) -> PVec3` | - |
| `planet_neighbor` | `(i: i32, d: i32) -> i32` | - |
| `planet_lat` | `(i: i32) -> f32` | Latitude in degrees, +90 at +Y. |
| `planet_lon` | `(i: i32) -> f32` | - |
| `planet_total_area` | `() -> f32` | Total solid angle, which must come to 4 pi. The evidence program checks it. |
| `planet_area_min` | `() -> f32` | - |
| `planet_area_max` | `() -> f32` | - |
| `planet_stage_tectonics` | `(nplates: i32) -> void` | - |
| `planet_plate` | `(i: i32) -> i32` | - |
| `planet_plate_count` | `() -> i32` | - |
| `planet_boundary` | `(i: i32) -> i32` | - |
| `planet_tectonic` | `(i: i32) -> f32` | - |
| `planet_plate_continental` | `(p: i32) -> bool` | - |
| `planet_boundary_length_km` | `() -> f32` | Total length of plate boundaries, kilometres. Counts each shared edge once by only looking at the four orthogonal neighbours and requiring i < n. |
| `planet_stage_elevation` | `() -> void` | - |
| `planet_set_sea_level_by_land_fraction` | `(target: f32) -> void` | Choose the sea-level datum so the land fraction hits `target`, then shift every elevation so sea level is exactly 0. Bisection on the area-weighted land fraction: 40 halvings on a 20 km bracket resolves to under a micrometre, so the answer is exact for f32. |
| `planet_measure_land_fraction` | `() -> f32` | - |
| `planet_elev` | `(i: i32) -> f32` | - |
| `planet_is_land` | `(i: i32) -> bool` | - |
| `planet_sea_datum` | `() -> f32` | - |
| `planet_land_fraction` | `() -> f32` | - |
| `planet_set_target_land` | `(t: f32) -> void` | - |
| `planet_set_relief` | `(r: f32) -> void` | - |
| `planet_set_erosion` | `(k: f32, m: f32, uplift: f32, diff: f32) -> void` | - |
| `planet_hypsometric` | `(e: f32) -> f32` | Area-weighted fraction of the sphere at or below `e` kilometres. This is the hypsometric curve, evaluated pointwise. |
| `planet_hypsometric_hist` | `(lo: f32, hi: f32, bins: i32, out: ptr<f32>) -> void` | Area-weighted elevation histogram: bin count in [lo, hi) split `bins` ways, written as fractions into `out`. |
| `planet_flood` | `() -> void` | Priority flood. Fills pl_w (the depression-free surface) and pl_order (the pop order, ascending in pl_w). |
| `planet_route` | `() -> void` | Steepest descent on the filled surface. Ocean cells are terminal. |
| `planet_accumulate` | `() -> void` | Upstream drainage area and longest upstream flow path, in one reverse pass over the flood order (which is descending in pl_w, so every contributor is already accumulated when its receiver is reached). |
| `planet_stage_erosion` | `(iters: i32) -> void` | Stage 4. `iters` rounds of flood, route, accumulate, incise, diffuse. |
| `planet_erode_step` | `() -> void` | One erosion round, exposed so the evolution demo can step it live. |
| `planet_flow_km2` | `(i: i32) -> f32` | - |
| `planet_flow_len_km` | `(i: i32) -> f32` | - |
| `planet_downstream` | `(i: i32) -> i32` | - |
| `planet_filled` | `(i: i32) -> f32` | - |
| `planet_lake_depth` | `(i: i32) -> f32` | - |
| `planet_measure_hack` | `(min_area_km2: f32) -> f32` | - |
| `planet_hack_exponent` | `() -> f32` | - |
| `planet_hack_intercept` | `() -> f32` | - |
| `planet_hack_r2` | `() -> f32` | - |
| `planet_hack_samples` | `() -> i32` | - |
| `planet_stage_climate` | `() -> void` | - |
| `planet_temp` | `(i: i32) -> f32` | - |
| `planet_precip` | `(i: i32) -> f32` | - |
| `planet_coast_dist` | `(i: i32) -> f32` | - |
| `planet_upwind` | `(i: i32) -> i32` | - |
| `planet_mean_land_precip` | `() -> f32` | - |
| `planet_rain_shadow_ratio` | `(hmin: f32) -> f32` | Rain-shadow evidence. Over every land cell above `hmin` kilometres that is on a slope, compare the mean precipitation where the wind is climbing (windward) against where it is descending (leeward). A real orographic model gives a ratio well above one; a noise field gives one. |
| `planet_classify_biome` | `(elev: f32, temp: f32, precip: f32, lake: f32) -> i32` | STAGE 6 --- biomes Whittaker's classification: mean annual temperature against annual precipitation, with the polar and alpine cutoffs that Whittaker's diagram leaves implicit. Precipitation thresholds are in millimetres per year. |
| `planet_stage_biomes` | `() -> void` | - |
| `planet_biome` | `(i: i32) -> i32` | - |
| `planet_biome_name` | `(b: i32) -> string` | - |
| `planet_biome_r` | `(b: i32) -> f32` | - |
| `planet_biome_g` | `(b: i32) -> f32` | - |
| `planet_biome_b` | `(b: i32) -> f32` | - |
| `planet_biome_land_fraction` | `(b: i32) -> f32` | Area-weighted fraction of land covered by biome `b`. Lakes count as land. |
| `planet_set_river_threshold` | `(a: f32) -> void` | - |
| `planet_stage_hydrology` | `() -> void` | - |
| `planet_is_river` | `(i: i32) -> bool` | - |
| `planet_river_cells` | `() -> i32` | - |
| `planet_river_length_km` | `() -> f32` | - |
| `planet_lake_cells` | `() -> i32` | - |
| `planet_lake_area_km2` | `() -> f32` | - |
| `planet_basin_count` | `() -> i32` | Number of distinct river mouths: land cells whose receiver is ocean and whose upstream area passes the river threshold. One per basin outlet. |
| `planet_drained_fraction` | `() -> f32` | Fraction of land that drains to the ocean rather than terminating inland. |
| `planet_generate` | `(seed: u32, nplates: i32, erosion_iters: i32) -> bool` | Orchestration |
| `planet_total_ms` | `() -> f32` | Total generation time, milliseconds. |
| `planet_mesh_corner` | `(face: i32, j: i32, k: i32, mesh_n: i32) -> PVec3` | Mesh helper for the globe view The simulation grid is finer than a software rasterizer wants, so the globe is drawn from a coarser cubesphere whose vertices are looked up in the simulation grid. `mesh_n` cells per face gives 6*(mesh_n+1)^2 vertices and |
| `planet_mesh_vertex_count` | `(mesh_n: i32) -> i32` | - |
| `planet_mesh_tri_count` | `(mesh_n: i32) -> i32` | - |

### `posix.flow`

FLOW POSIX Standard Library File I/O, processes, environment, and system calls

*No `export` items found (internal / extern-only module).*

### `process.flow`

Processes: run a program with an argument vector and capture what it prints, read this program's own arguments and environment.

**Structs:** `ProcStrs`, `ProcCmd`, `ProcPipe`, `ProcResult`, `ProcHandle`

**Constants:**

- `PROC_CAPTURE: i32`
- `PROC_INHERIT: i32`
- `PROC_NULL: i32`
- `PROC_MERGE: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `proc_strs_new` | `() -> ptr<ProcStrs>` | String lists |
| `proc_strs_push` | `(l: ptr<ProcStrs>, s: string) -> void` | Append `s`; the list stays NULL-terminated, so `items` is a C argv. |
| `proc_strs_len` | `(l: ptr<ProcStrs>) -> i32` | - |
| `proc_strs_get` | `(l: ptr<ProcStrs>, i: i32) -> string` | - |
| `proc_cmd` | `(program: string) -> ptr<ProcCmd>` | A command that runs `program`, found on PATH when it has no slash. |
| `proc_sh` | `(script: string) -> ptr<ProcCmd>` | `/bin/sh -c script`, for when a shell is wanted. |
| `proc_arg` | `(c: ptr<ProcCmd>, a: string) -> void` | - |
| `proc_env` | `(c: ptr<ProcCmd>, name: string, value: string) -> void` | Set NAME=value in the child's environment, on top of this program's. |
| `proc_env_clear` | `(c: ptr<ProcCmd>) -> void` | Start the child with only the variables given through proc_env. |
| `proc_cwd` | `(c: ptr<ProcCmd>, dir: string) -> void` | Run the child in `dir`. |
| `proc_timeout_ms` | `(c: ptr<ProcCmd>, ms: i64) -> void` | Kill the child with SIGKILL after `ms` milliseconds. 0 means no limit. |
| `proc_new_group` | `(c: ptr<ProcCmd>, on: bool) -> void` | Start the child as the leader of a new process group. A command with a timeout always gets one, so a timeout kills it and everything it started. The child then no longer receives signals sent to this program's group, such as Ctrl-C at a terminal. |
| `proc_input` | `(c: ptr<ProcCmd>, text: string) -> void` | Feed `text` to the child's stdin, then close it. |
| `proc_stdin` | `(c: ptr<ProcCmd>, mode: i32) -> void` | stdin: PROC_NULL (the default) or PROC_INHERIT. |
| `proc_stdout` | `(c: ptr<ProcCmd>, mode: i32) -> void` | stdout: PROC_CAPTURE (the default), PROC_INHERIT or PROC_NULL. |
| `proc_stderr` | `(c: ptr<ProcCmd>, mode: i32) -> void` | stderr: PROC_CAPTURE (the default), PROC_INHERIT, PROC_NULL or PROC_MERGE. |
| `proc_pipe_new` | `() -> ptr<ProcPipe>` | Create one pipe for use by two commands. |
| `proc_pipe_close_read` | `(p: ptr<ProcPipe>) -> void` | - |
| `proc_pipe_close_write` | `(p: ptr<ProcPipe>) -> void` | - |
| `proc_attach_stdin` | `(c: ptr<ProcCmd>, p: ptr<ProcPipe>) -> void` | Attach a pipe end before spawning. The parent closes the attached end after the child inherits it. |
| `proc_attach_stdout` | `(c: ptr<ProcCmd>, p: ptr<ProcPipe>) -> void` | - |
| `proc_spawn` | `(c: ptr<ProcCmd>) -> ptr<ProcHandle>` | Spawn a command and return immediately. Captured streams are drained by proc_wait or proc_wait_any, so several children can run together. |
| `proc_wait` | `(h: ptr<ProcHandle>) -> ptr<ProcResult>` | - |
| `proc_wait_any` | `(handles: ptr<ptr<ProcHandle>>, n: i32, index: ptr<i32>) -> ptr<ProcResult>` | Wait for whichever child finishes first. index receives its position. |
| `proc_run` | `(c: ptr<ProcCmd>) -> ptr<ProcResult>` | Run the command to completion and return what it did. |
| `proc_status` | `(c: ptr<ProcCmd>) -> i32` | Run with stdout and stderr passed through; return the exit code. |
| `proc_output` | `(c: ptr<ProcCmd>) -> string` | stdout of `c`, or "" when it could not start. stderr passes through. |
| `proc_ok` | `(r: ptr<ProcResult>) -> bool` | True when the command started and exited 0 within its time limit. |
| `proc_argc` | `() -> i32` | Number of command-line arguments, the program name included. |
| `proc_argv` | `(i: i32) -> string` | Argument `i` (0 is the program name), or "" past the end. |
| `proc_args` | `() -> ptr<ProcStrs>` | All arguments after the program name. |
| `proc_getenv` | `(name: string) -> string` | The value of environment variable `name`, or "" when it is unset. |
| `proc_has_env` | `(name: string) -> bool` | - |
| `proc_setenv` | `(name: string, value: string) -> bool` | - |
| `proc_unsetenv` | `(name: string) -> bool` | - |
| `proc_environ` | `() -> ptr<ProcStrs>` | This program's environment as NAME=value strings. |
| `proc_getcwd` | `() -> string` | The working directory, or "" when it cannot be read. |
| `proc_chdir` | `(dir: string) -> bool` | - |
| `proc_pid` | `() -> i32` | - |
| `proc_now_ms` | `() -> i64` | Milliseconds on a monotonic clock, for timing. |
| `proc_sleep_ms` | `(ms: i32) -> void` | - |
| `proc_which` | `(name: string) -> string` | The path `name` runs as: `name` itself when it has a slash and is executable, else the first executable match on PATH, else "". |
| `proc_errno` | `() -> i32` | errno after the last failed system call, and its text. |
| `proc_strerror` | `(e: i32) -> string` | - |

### `procgen.flow`

procgen: self-contained 2D/3D gradient and value noise for general use.  A procedural field is a pure function of coordinates and a seed. Same seed

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `procgen_seed` | `(s: u32) -> void` | - |
| `procgen_get_seed` | `() -> u32` | - |
| `procgen_hash` | `(ix: i32, iy: i32, iz: i32, salt: i32) -> u32` | Integer hash. Three rounds of xor-multiply, seeded from pg_seed0 so noise fields move with the module seed. |
| `procgen_noise3` | `(x: f32, y: f32, z: f32, salt: i32) -> f32` | Gradient noise in approximately [-1, 1]. |
| `procgen_noise2` | `(x: f32, y: f32, salt: i32) -> f32` | - |
| `procgen_fbm3` | `(x: f32, y: f32, z: f32, octaves: i32, salt: i32) -> f32` | Fractional Brownian motion: octaves of gradient noise at doubling frequency and halving amplitude, normalised to roughly [-1, 1]. |
| `procgen_fbm2` | `(x: f32, y: f32, octaves: i32, salt: i32) -> f32` | - |
| `procgen_ridged3` | `(x: f32, y: f32, z: f32, octaves: i32, salt: i32) -> f32` | Ridged multifractal: 1 - \|noise\| per octave, which turns the zero crossings into creases. Range [0, 1]. |
| `procgen_ridged2` | `(x: f32, y: f32, octaves: i32, salt: i32) -> f32` | - |
| `procgen_warped3` | `(x: f32, y: f32, z: f32, octaves: i32, warp: f32, salt: i32) -> f32` | Domain-warped fBm: the sample point is displaced by another noise field first, which breaks the axis-aligned look of plain fBm. |
| `procgen_warped2` | `(x: f32, y: f32, octaves: i32, warp: f32, salt: i32) -> f32` | - |
| `procgen_value2` | `(x: f32, y: f32, salt: i32) -> f32` | Value noise in [0, 1]. Hashes the integer lattice and interpolates the four corner values with a smoothstep weight, matching examples/threed/heightmap_terrain. |

### `proptest.flow`

Property testing with shrinking.  A property is a function from a tape of random choices to a bool. The

**Structs:** `Tape`, `PropReport`

**Constants:**

- `TAPE_CAP: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `tape_pick` | `(t: ptr<Tape>, bound: u64) -> u64` | A choice in [0, bound). While replaying, a read past the end of the tape yields 0, the smallest choice. |
| `tape_bits` | `(t: ptr<Tape>, bits: i32) -> u64` | An unsigned value of `bits` bits. It shrinks toward 0. |
| `tape_int` | `(t: ptr<Tape>, bits: i32) -> i64` | A signed value of `bits` bits. The choices run 0, -1, 1, -2, 2, so it shrinks toward 0 from either side. |
| `tape_bool` | `(t: ptr<Tape>) -> bool` | False or true. It shrinks toward false. |
| `prop_check` | `(seed: u64, cases: i32, prop: (ptr<Tape>) -> bool) -> PropReport` | Run `prop` on up to `cases` random tapes. The report's tape is the shrunk failing input, in replay mode and ready to be read again. |
| `prop_note` | `(t: ptr<Tape>, text: string) -> void` | Say what a property drew. Prints only while prop_run replays the shrunk failing tape, so a passing run and the search stay quiet. |
| `prop_run` | `(seed: u64, cases: i32, prop: (ptr<Tape>) -> bool) -> i32` | Check a property and report. `flow test` calls this for a test block that takes a tape: test "name" (random: ptr<Tape>) { ... }. Returns 0 when every case passes. On a failure it prints the case, the shrunk choices, the notes of one last replay and the line of the failing expect, then |

### `psychstats.flow`

psychstats: the analysis half of Flow's behavioural-experiment support.  Everything a reaction-time or psychophysics paper reports, computed in Flow

**Structs:** `PsTTest`, `PsAnovaTerm`, `PsAnova2`, `PsTrim`, `PsLogNormal`, `PsFit`, `PsBootCI`, `PsSdt`

**Constants:**

- `PS_LOGISTIC: i32`
- `PS_WEIBULL: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `ps_seed` | `(seed: u32) -> u32` | - |
| `ps_seed_of_record` | `() -> u32` | The seed the last ps_seed call actually installed. Log it beside the data. |
| `ps_rand` | `() -> f64` | Uniform f64 in [0, 1). |
| `ps_rand_int` | `(n: i32) -> i32` | Uniform integer in [0, n). n <= 0 returns 0. |
| `ps_rand_normal` | `() -> f64` | - |
| `ps_rand_binomial` | `(m: i32, p: f64) -> i32` | Number of successes in m Bernoulli(p) draws. m is a trial count, so the direct loop is both exact and cheap. |
| `ps_sum` | `(x: ptr<f64>, n: i32) -> f64` | Descriptives |
| `ps_mean` | `(x: ptr<f64>, n: i32) -> f64` | - |
| `ps_var` | `(x: ptr<f64>, n: i32) -> f64` | Sample variance, denominator n - 1. |
| `ps_sd` | `(x: ptr<f64>, n: i32) -> f64` | - |
| `ps_sem` | `(x: ptr<f64>, n: i32) -> f64` | - |
| `ps_min` | `(x: ptr<f64>, n: i32) -> f64` | - |
| `ps_max` | `(x: ptr<f64>, n: i32) -> f64` | - |
| `ps_sort_into` | `(src: ptr<f64>, n: i32, dst: ptr<f64>) -> void` | Insertion sort of src[0..n) into dst. dst may alias nothing in src. |
| `ps_quantile` | `(x: ptr<f64>, n: i32, q: f64) -> f64` | Linear-interpolation quantile on the sorted sample (numpy's default, method="linear"): position q*(n-1) in the order statistics. |
| `ps_median` | `(x: ptr<f64>, n: i32) -> f64` | - |
| `ps_gammp` | `(a: f64, x: f64) -> f64` | Regularized lower incomplete gamma P(a, x). |
| `ps_norm_cdf` | `(z: f64) -> f64` | Standard normal CDF. Phi(z) = 0.5 * (1 + sign(z) * P(1/2, z^2/2)). |
| `ps_norm_pdf` | `(z: f64) -> f64` | - |
| `ps_norm_inv` | `(p: f64) -> f64` | Standard normal quantile. Wichura, "Algorithm AS 241: The percentage points of the normal distribution", Applied Statistics 37:477-484 (1988), PPND16 branch. Maximum absolute error about 1e-16 for p in (0, 1). |
| `ps_betai` | `(a: f64, b: f64, x: f64) -> f64` | Regularized incomplete beta I_x(a, b). |
| `ps_t_p2` | `(t: f64, df: f64) -> f64` | Two-tailed p for Student's t with df degrees of freedom. |
| `ps_t_cdf` | `(t: f64, df: f64) -> f64` | CDF of Student's t. |
| `ps_f_sf` | `(f: f64, df1: f64, df2: f64) -> f64` | Upper tail of the F distribution, i.e. the ANOVA p-value. |
| `ps_ttest_paired` | `(x: ptr<f64>, y: ptr<f64>, n: i32) -> PsTTest` | Paired (within-subject) t-test on x - y. Cohen's d here is d_z = mean(diff) / sd(diff), the effect size that matches the paired test statistic (t = d_z * sqrt(n)). Report it as d_z, not as the between-subject d; the two differ whenever the pair correlation is not zero. |
| `ps_ttest_ind` | `(x: ptr<f64>, nx: i32, y: ptr<f64>, ny: i32) -> PsTTest` | Independent-samples t-test, equal variances assumed (Student's). Cohen's d is the pooled-SD version, (m1 - m2) / s_pooled. |
| `ps_anova_rm1` | `(data: ptr<f64>, n_subj: i32, k: i32) -> PsAnovaTerm` | One-way repeated-measures ANOVA. data is n_subj rows of k condition means, row-major: data[s * k + c]. Error term is the subject x condition interaction. |
| `ps_anova_rm2` | `(data: ptr<f64>, n_subj: i32, na: i32, nb: i32) -> PsAnova2` | Two-way repeated-measures ANOVA, both factors within subject. data is n_subj rows of (na * nb) cell means, row-major within a row: data[s * na * nb + ia * nb + ib]. Each effect gets its own subject-interaction error term, which is the |
| `ps_perm_paired` | `(x: ptr<f64>, y: ptr<f64>, n: i32, iters: i32, seed: u32) -> f64` | Sign-flip permutation test on paired data. Two-tailed p on the mean difference, with the observed arrangement included in the count: p = (1 + #{\|mean*\| >= \|mean_obs\|}) / (1 + iters) which keeps p strictly positive (Phipson & Smyth 2010). |
| `ps_perm_ind` | `(x: ptr<f64>, nx: i32, y: ptr<f64>, ny: i32, iters: i32, seed: u32) -> f64` | Label-shuffling permutation test for two independent groups. |
| `ps_trim_sd` | `(x: ptr<f64>, n: i32, k: f64, out: ptr<f64>) -> PsTrim` | Drop trials more than k SDs from the mean; write survivors to out. The cut is computed once from the full sample (no iteration), which is what "2.5 SD trimming" means in the RT literature and what a reader will assume. |
| `ps_trim_abs` | `(x: ptr<f64>, n: i32, lo: f64, hi: f64, out: ptr<f64>) -> PsTrim` | Drop trials outside an absolute window, the usual 200 ms / 2000 ms cut. |
| `ps_ies` | `(mean_rt: f64, accuracy: f64) -> f64` | Inverse efficiency score: mean correct RT divided by proportion correct (Townsend & Ashby 1983). Undefined at zero accuracy; returns 0 there. |
| `ps_lognormal_fit` | `(x: ptr<f64>, n: i32) -> PsLogNormal` | Maximum-likelihood log-normal fit. For the log-normal the MLE is exactly the mean and (population) SD of the logs, so no search is needed. |
| `ps_psy_p` | `(kind: i32, s: f64, alpha: f64, beta: f64, gamma: f64, lambda: f64) -> f64` | Predicted proportion correct at stimulus level s. logistic: gamma + (1 - gamma - lambda) / (1 + exp(-(s - alpha) / beta)) Weibull:  gamma + (1 - gamma - lambda) * (1 - exp(-(s / alpha)^beta)) alpha is the threshold parameter, beta the width (logistic) or shape |
| `ps_fit` | `(kind: i32, s: ptr<f64>, k: ptr<f64>, m: ptr<f64>, n: i32, gamma: f64, lambda: f64) -> PsFit` | Maximum-likelihood fit of a psychometric function to binomial counts. s[i]  stimulus level of block i k[i]  number correct at that level m[i]  number of trials at that level |
| `ps_fit_logistic` | `(s: ptr<f64>, k: ptr<f64>, m: ptr<f64>, n: i32, gamma: f64, lambda: f64) -> PsFit` | - |
| `ps_fit_weibull` | `(s: ptr<f64>, k: ptr<f64>, m: ptr<f64>, n: i32, gamma: f64, lambda: f64) -> PsFit` | - |
| `ps_fit_boot_ci` | `(kind: i32, s: ptr<f64>, k: ptr<f64>, m: ptr<f64>, n: i32, gamma: f64, lambda: f64, iters: i32, level: f64, seed: u32) -> PsBootCI` | Parametric bootstrap CI on the threshold: resample each level's correct count from Binomial(m[i], p_hat(s[i])) at the fitted parameters, refit, and take the empirical percentile interval. `level` is the two-sided coverage, so 0.95 gives the 2.5th and 97.5th percentiles. |
| `ps_sdt` | `(hits: i32, misses: i32, fas: i32, crs: i32) -> PsSdt` | d-prime and criterion from a 2x2 confusion table. Rates of exactly 0 or 1 make z infinite, so the log-linear correction of Hautus (1995) is applied to the whole table when that happens: add 0.5 to every cell and 1 to both totals. `corrected` says whether it fired. |
| `ps_auc` | `(signal: ptr<f64>, n1: i32, noise: ptr<f64>, n2: i32) -> f64` | Area under the ROC by the Mann-Whitney statistic: the probability that a random signal trial outranks a random noise trial, ties counting a half. Exact, and O(n1 * n2), which is nothing at experiment sizes. |
| `ps_auc_from_dprime` | `(d: f64) -> f64` | The equal-variance Gaussian relationship between d-prime and ROC area. |
| `ps_dprime_from_auc` | `(a: f64) -> f64` | - |

### `python_embed.flow`

Minimal Python embedding interface (extern-backed)

**Structs:** `PythonContext`

**Constants:**

- `PY_OK: i32`
- `PY_ERR_INIT: i32`
- `PY_ERR_PATH: i32`
- `PY_ERR_IMPORT: i32`
- `PY_ERR_CALL: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `python_init_or_print` | `() -> bool` | - |
| `python_add_paths` | `(p1: string, p2: string) -> i32` | - |
| `python_import_or_null` | `(name: string) -> ptr<void>` | - |
| `python_call0_or_print` | `(py_mod: ptr<void>, fn_name: string) -> i32` | - |
| `python_call1_str_or_print` | `(py_mod: ptr<void>, fn_name: string, arg: string) -> i32` | - |
| `python_call1_i32_or_print` | `(py_mod: ptr<void>, fn_name: string, arg: i32) -> i32` | - |
| `python_call1_f32_or_print` | `(py_mod: ptr<void>, fn_name: string, arg: f32) -> i32` | - |
| `python_call1_bool_or_print` | `(py_mod: ptr<void>, fn_name: string, arg: bool) -> i32` | - |
| `python_begin` | `(p1: string, p2: string) -> PythonContext` | - |
| `python_import` | `(ctx: PythonContext, name: string) -> PythonContext` | - |
| `python_call` | `(ctx: PythonContext, fn_name: string) -> PythonContext` | - |
| `python_call_str` | `(ctx: PythonContext, fn_name: string, arg: string) -> PythonContext` | - |
| `python_call_i32` | `(ctx: PythonContext, fn_name: string, arg: i32) -> PythonContext` | - |
| `python_call_f32` | `(ctx: PythonContext, fn_name: string, arg: f32) -> PythonContext` | - |
| `python_call_bool` | `(ctx: PythonContext, fn_name: string, arg: bool) -> PythonContext` | - |
| `python_end` | `() -> void` | - |

### `regex.flow`

Regular expressions: the part of Python's `re` that programs and the repository tools use, with Python's matching rules.

**Structs:** `Regex`, `RxText`, `RxMatch`, `RxStrs`

**Constants:**

- `RX_IGNORECASE: i32`
- `RX_MULTILINE: i32`
- `RX_DOTALL: i32`
- `RX_ASCII: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `rx_decode` | `(s: string, out_len: ptr<i32>) -> ptr<i32>` | Decode `s` into a fresh code point array; the length goes to out_len[0]. |
| `rx_text` | `(s: string) -> ptr<RxText>` | Decode `s` once for repeated matching. |
| `rx_is_space` | `(cp: i32) -> bool` | - |
| `rx_is_digit` | `(cp: i32) -> bool` | - |
| `rx_is_word` | `(cp: i32) -> bool` | - |
| `rx_lower` | `(cp: i32) -> i32` | Simple lower and upper case for ASCII, Latin-1, Greek and Cyrillic. |
| `rx_upper` | `(cp: i32) -> i32` | - |
| `rx_group_index` | `(r: ptr<Regex>, name: string) -> i32` | The number of the group called `name`, or -1. |
| `rx_compile` | `(pattern: string, flags: i32) -> ptr<Regex>` | Compile `pattern` with Python-style `flags`. Check rx_ok or rx_error afterwards: a pattern that does not compile matches nothing. |
| `rx_py_flags` | `() -> i32` | re.MULTILINE \| re.DOTALL, the flag set the repository tools use. |
| `rx_error` | `(r: ptr<Regex>) -> string` | - |
| `rx_ok` | `(r: ptr<Regex>) -> bool` | - |
| `rx_group_count` | `(r: ptr<Regex>) -> i32` | Number of capture groups. |
| `rx_test_cps` | `(r: ptr<Regex>, text: ptr<i32>, tlen: i32) -> bool` | re.search on already-decoded text, as a yes or no. |
| `rx_test` | `(r: ptr<Regex>, text: string) -> bool` | True when the pattern matches anywhere in `text` (re.search as a bool). |
| `rx_search` | `(r: ptr<Regex>, text: string) -> ptr<RxMatch>` | re.search: the first match anywhere in `text`, or null. |
| `rx_search_from` | `(r: ptr<Regex>, text: string, pos: i32) -> ptr<RxMatch>` | pattern.search(text, pos): the first match at or after code point `pos`. ^ and \b still see the text before `pos`. |
| `rx_match` | `(r: ptr<Regex>, text: string) -> ptr<RxMatch>` | re.match: a match that starts at the beginning of `text`, or null. |
| `rx_fullmatch` | `(r: ptr<Regex>, text: string) -> ptr<RxMatch>` | re.fullmatch: a match that covers all of `text`, or null. |
| `rx_next` | `(m: ptr<RxMatch>) -> ptr<RxMatch>` | re.finditer: the match after `m` in the same text, or null. An empty match is followed by a search that may not match empty at the same place. |
| `rx_m_groups` | `(m: ptr<RxMatch>) -> i32` | Number of capture groups (group 0 is the whole match and not counted). |
| `rx_m_matched` | `(m: ptr<RxMatch>, g: i32) -> bool` | True when group g took part in the match. |
| `rx_m_group` | `(m: ptr<RxMatch>, g: i32) -> string` | Text of group g; "" when it did not take part (Python's None). |
| `rx_m_named` | `(m: ptr<RxMatch>, name: string) -> string` | Text of the group called `name`. |
| `rx_m_start` | `(m: ptr<RxMatch>, g: i32) -> i32` | Start and end of group g in code points, as Python's m.start(g) and m.end(g); -1 when the group did not take part. |
| `rx_m_end` | `(m: ptr<RxMatch>, g: i32) -> i32` | - |
| `rx_m_byte_start` | `(m: ptr<RxMatch>, g: i32) -> i32` | Start and end of group g as UTF-8 byte offsets into the Flow string. |
| `rx_m_byte_end` | `(m: ptr<RxMatch>, g: i32) -> i32` | - |
| `rx_strs_len` | `(l: ptr<RxStrs>) -> i32` | - |
| `rx_strs_get` | `(l: ptr<RxStrs>, i: i32) -> string` | - |
| `rx_strs_width` | `(l: ptr<RxStrs>) -> i32` | Strings per match in a findall result: 1, or the group count when the pattern has two or more groups. |
| `rx_findall` | `(r: ptr<Regex>, text: string) -> ptr<RxStrs>` | re.findall. With no groups each item is a whole match, with one group it is that group, and with more the groups of each match follow one another (rx_strs_width per match). A group that did not take part gives "". |
| `rx_m_expand` | `(m: ptr<RxMatch>, tmpl: string) -> string` | m.expand(template): the template with \1, \g<name> and escapes filled in. |
| `rx_sub` | `(r: ptr<Regex>, repl: string, text: string, count: i32) -> string` | re.sub: `text` with the first `count` matches (all when count is 0) replaced by the expansion of `repl`. A bad template leaves `text` as it is and sets rx_error. |
| `rx_split` | `(r: ptr<Regex>, text: string, maxsplit: i32) -> ptr<RxStrs>` | re.split: the pieces of `text` between matches, with the groups of each match in between. At most `maxsplit` splits when it is above 0. |
| `rx_escape` | `(s: string) -> string` | re.escape: `s` with every character that has a meaning in a pattern escaped, so the pattern matches `s` literally. |

### `render3d.flow`

render3d: a software 3D renderer written in Flow.  Everything below runs on the CPU. There is no GPU, no driver, and no shader

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `r3d_clampf` | `(v: f32, lo: f32, hi: f32) -> f32` | Scalar helpers |
| `r3d_minf` | `(a: f32, b: f32) -> f32` | - |
| `r3d_maxf` | `(a: f32, b: f32) -> f32` | - |
| `r3d_lerpf` | `(a: f32, b: f32, t: f32) -> f32` | - |
| `r3d_radians` | `(deg: f32) -> f32` | - |
| `v3` | `(x: f32, y: f32, z: f32) -> V3` | Vector math |
| `v3_add` | `(a: V3, b: V3) -> V3` | - |
| `v3_sub` | `(a: V3, b: V3) -> V3` | - |
| `v3_mul` | `(a: V3, b: V3) -> V3` | - |
| `v3_scale` | `(a: V3, s: f32) -> V3` | - |
| `v3_neg` | `(a: V3) -> V3` | - |
| `v3_dot` | `(a: V3, b: V3) -> f32` | - |
| `v3_cross` | `(a: V3, b: V3) -> V3` | - |
| `v3_len` | `(a: V3) -> f32` | - |
| `v3_len2` | `(a: V3) -> f32` | - |
| `v3_dist` | `(a: V3, b: V3) -> f32` | - |
| `v3_norm` | `(a: V3) -> V3` | Zero-length input returns (0, 0, 0) rather than a NaN. |
| `v3_lerp` | `(a: V3, b: V3, t: f32) -> V3` | - |
| `v3_face_normal` | `(a: V3, b: V3, c: V3) -> V3` | Normal of the triangle a-b-c under counter-clockwise winding. |
| `m4_identity` | `(out: ptr<f32>) -> void` | 4x4 matrices, row-major, applied to column vectors |
| `m4_translation` | `(out: ptr<f32>, x: f32, y: f32, z: f32) -> void` | - |
| `m4_scaling` | `(out: ptr<f32>, sx: f32, sy: f32, sz: f32) -> void` | - |
| `m4_rotation_x` | `(out: ptr<f32>, a: f32) -> void` | - |
| `m4_rotation_y` | `(out: ptr<f32>, a: f32) -> void` | - |
| `m4_rotation_z` | `(out: ptr<f32>, a: f32) -> void` | - |
| `m4_mul` | `(out: ptr<f32>, a: &[f32], b: &[f32]) -> void` | out = a * b. `out` must not alias `a` or `b`. |
| `m4_copy` | `(out: ptr<f32>, src: &[f32]) -> void` | - |
| `m4_perspective` | `(out: ptr<f32>, fovy: f32, aspect: f32, znear: f32, zfar: f32) -> void` | OpenGL-style perspective. fovy is the vertical field of view in radians. clip.w comes out equal to the view-space distance in front of the eye. |
| `m4_look_at` | `(out: ptr<f32>, eye: V3, target: V3, up: V3) -> void` | Right-handed look-at. `up` need not be perpendicular to the view direction. |
| `m4_point` | `(m: &[f32], p: V3) -> V3` | Transform a position (w = 1) and drop the resulting w. |
| `m4_dir` | `(m: &[f32], d: V3) -> V3` | Transform a direction (w = 0): the translation column is ignored. |
| `m4_pointw` | `(m: &[f32], p: V3) -> f32` | The w component of m * (p, 1); needed on its own for clip-space work. |
| `r3d_set_ambient` | `(a: f32) -> void` | Lighting |
| `r3d_ambient_level` | `() -> f32` | - |
| `r3d_lambert` | `(base: V3, normal: V3, to_light: V3) -> V3` | Lambert against a directional light. `to_light` points from the surface towards the light and is normalized here. The ambient term keeps unlit faces visible instead of black. |
| `r3d_set_fog` | `(on: bool, col: V3, start: f32, stop: f32) -> void` | Fog |
| `r3d_apply_fog` | `(col: V3, view_depth: f32) -> V3` | Linear fog on view depth. Returns the colour unchanged when fog is off. |
| `r3d_init` | `(w: i32, h: i32) -> bool` | Allocate every buffer once. Returns false if the resolution exceeds the fixed maximums or if any allocation fails. |
| `r3d_width` | `() -> i32` | - |
| `r3d_height` | `() -> i32` | - |
| `r3d_aspect` | `() -> f32` | - |
| `r3d_pixels` | `() -> ptr<u8>` | - |
| `r3d_set_cull` | `(mode: i32) -> void` | - |
| `r3d_set_near` | `(w: f32) -> void` | - |
| `r3d_clear` | `(col: V3) -> void` | Clear colour and depth, and reset the per-frame counters. |
| `r3d_clear_gradient` | `(top: V3, bottom: V3) -> void` | A vertical gradient background, cleared depth included. Cheaper than a sky mesh and it makes the horizon readable in the outdoor demos. |
| `r3d_put` | `(x: i32, y: i32, col: V3) -> void` | Write one pixel with no depth test. |
| `r3d_put_depth` | `(x: i32, y: i32, z: f32, col: V3) -> void` | Write one pixel if it passes and updates the depth test. |
| `r3d_depth_at` | `(x: i32, y: i32) -> f32` | Read the depth buffer, for tests and for depth-aware effects. |
| `r3d_present` | `(g: Gfx) -> void` | Blit the colour buffer into the window in one call. |
| `r3d_tris_submitted` | `() -> i32` | Statistics and timing |
| `r3d_tris_drawn` | `() -> i32` | - |
| `r3d_tris_clipped` | `() -> i32` | - |
| `r3d_tris_culled` | `() -> i32` | - |
| `r3d_pixels_shaded` | `() -> i32` | - |
| `r3d_tick` | `() -> void` | Call once per frame. Measures process CPU time between calls and keeps an exponential moving average, so the HUD number is the cost of the frame on the machine that is running it rather than a nominal target. |
| `r3d_fps` | `() -> f32` | - |
| `r3d_frame_ms` | `() -> f32` | - |
| `r3d_mesh_reset` | `() -> void` | Mesh building |
| `r3d_mesh_verts` | `() -> i32` | - |
| `r3d_mesh_tris` | `() -> i32` | - |
| `r3d_mesh_vertex` | `(p: V3, n: V3, c: V3) -> i32` | Append a vertex. Returns its index, or -1 when the capacity is exhausted. |
| `r3d_mesh_tri` | `(i0: i32, i1: i32, i2: i32) -> bool` | Append a triangle by vertex index. Counter-clockwise is front-facing. |
| `r3d_mesh_quad` | `(a: V3, b: V3, c: V3, d: V3, col: V3) -> void` | A flat quad a-b-c-d, wound counter-clockwise, with one shared normal. |
| `r3d_mesh_box` | `(centre: V3, half: V3, col: V3) -> void` | An axis-aligned box given its centre and half-extents. Six quads, each with its own normal, so the faces shade separately. |
| `r3d_mesh_box_face` | `(centre: V3, half: V3, face: i32, col: V3) -> void` | One box face by index: 0 +Z, 1 -Z, 2 +X, 3 -X, 4 +Y, 5 -Y. Voxel worlds need faces one at a time so hidden ones can be skipped. |
| `r3d_mesh_sphere` | `(centre: V3, radius: f32, segs: i32, rings: i32, col: V3) -> void` | A UV sphere. `segs` divisions around, `rings` divisions top to bottom. Normals are exact, so this is the mesh to use for Gouraud shading. |
| `r3d_raster_tri` | `(a: SVert, b: SVert, c: SVert) -> void` | Fill one screen-space triangle with a depth test, back/front culling and perspective-correct colour. Coordinates are pixels, z is in [0, 1], iw is 1 / w_clip. |
| `r3d_clip_and_raster` | `(a: V4C, b: V4C, c: V4C) -> void` | Sutherland-Hodgman against w >= r3d_near, then fan-triangulate and raster. Everything in front of the eye survives untouched; a triangle straddling the plane becomes one or two triangles; one entirely behind disappears. |
| `r3d_tri` | `(viewproj: &[f32], pa: V3, pb: V3, pc: V3, ca: V3, cb: V3, cc: V3) -> void` | Immediate-mode triangle: three world positions, three colours, one matrix. |
| `r3d_line` | `(x0: i32, y0: i32, x1: i32, y1: i32, col: V3) -> void` | Bresenham in screen space, no depth test. |
| `r3d_line_depth` | `(x0: i32, y0: i32, z0: f32, x1: i32, y1: i32, z1: f32, col: V3) -> void` | Bresenham with a depth test, interpolating z linearly between the endpoints. |
| `r3d_line_clip` | `(a: V4C, b: V4C, col: V3) -> void` | A clip-space line segment, clipped to the near plane and depth-tested. This is the entry point the wireframe path uses, because the mesh vertices are already in clip space by then and re-transforming them per edge would triple the matrix work. |
| `r3d_line3` | `(viewproj: &[f32], pa: V3, pb: V3, col: V3) -> void` | A world-space line segment, clipped to the near plane and depth-tested. |
| `r3d_sprite` | `(viewproj: &[f32], centre: V3, radius: f32, col: V3) -> void` | A screen-aligned depth-tested disc at a world point, sized by `radius` in world units at the point's distance. This is the billboard primitive: it always faces the camera because it is drawn in screen space. |
| `r3d_sprite_blend` | `(viewproj: &[f32], centre: V3, radius: f32, col: V3, alpha: f32) -> i32` | Alpha-blended billboard. The depth buffer is read but never written, so a translucent sprite is hidden by solid geometry in front of it without occluding the sprites behind it. That makes the result order-dependent: the caller must submit these back to front. Returns the number of pixels touched. |
| `r3d_draw_mesh` | `(model: &[f32], viewproj: &[f32], to_light: V3, mode: i32) -> void` | Transform, light, clip and rasterize the whole current mesh. model     object to world viewproj  world to clip to_light  direction from a surface towards the directional light |
| `r3d_ray_aabb` | `(origin: V3, dir: V3, lo: V3, hi: V3) -> f32` | Slab test against an axis-aligned box. Returns the entry distance along the ray, or -1.0 when there is no hit in front of the origin. |
| `r3d_ray_sphere` | `(origin: V3, dir: V3, centre: V3, radius: f32) -> f32` | Nearest intersection of a ray with a sphere, or -1.0 for a miss. |
| `r3d_forward` | `(yaw: f32, pitch: f32) -> V3` | The view direction for a camera given yaw (around +Y, 0 looks down -Z) and pitch (positive looks up). |
| `r3d_right` | `(yaw: f32) -> V3` | The right vector for the same camera, on the horizontal plane. |

### `result.flow`

Result Type Represents either success (Ok(value)) or failure (Err(error))

*No `export` items found (internal / extern-only module).*

### `rf.flow`

RF / SDR Module - IQ Samples and Rate-Typed Signals  Complex baseband processing primitives for software-defined radio.

**Structs:** `Signal`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `iq` | `(re: f32, im: f32) -> IQ` | IQ constructors |
| `iq_from_real` | `(re: f32) -> IQ` | - |
| `iq_sample` | `(re: f32, im: f32) -> IQSample` | - |
| `iq_sample_from_iq` | `(z: IQ) -> IQSample` | - |
| `signal_new` | `<R>(length: i32, rate: u32) -> Signal<R>` | Create a new signal with the given rate marker and runtime sample rate. The rate parameter populates the runtime field; R provides compile-time safety. |
| `signal_free` | `<R>(s: Signal<R>) -> void` | - |
| `signal_rate` | `<R>(s: Signal<R>) -> u32` | - |
| `signal_length` | `<R>(s: Signal<R>) -> i32` | - |
| `signal_set` | `<R>(s: Signal<R>, index: i32, value: c64) -> void` | Signal operations |
| `signal_get` | `<R>(s: Signal<R>, index: i32) -> c64` | - |
| `signal_mix` | `<R>(a: Signal<R>, b: Signal<R>) -> Signal<R>` | Mix two signals: multiply sample-by-sample. Both signals must have the same rate type R. This is enforced at compile time. |
| `signal_scale` | `<R>(s: Signal<R>, gain: f32) -> void` | Scale a signal by a real scalar (amplitude gain). |
| `signal_magnitude_spectrum` | `<R>(s: Signal<R>, out: ptr<f64>) -> void` | Compute the magnitude spectrum (\|X[k]\|) of a signal. Uses a naive DFT: O(N^2). Fine for small N; use FFT for real work. |

### `rtos.flow`

Real-Time Operating System (RTOS) and scheduler primitives.  Provides deterministic task control, priority-based cooperative scheduling,

**Structs:** `TaskControlBlock`, `RtosScheduler`, `RtosSemaphore`, `RtosMutex`, `RtosRingBuffer`

**Constants:**

- `PRIO_IDLE: i32`
- `PRIO_LOW: i32`
- `PRIO_NORMAL: i32`
- `PRIO_HIGH: i32`
- `PRIO_REALTIME: i32`
- `TASK_STATE_READY: i32`
- `TASK_STATE_RUNNING: i32`
- `TASK_STATE_BLOCKED: i32`
- `TASK_STATE_SUSPENDED: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `scheduler_new` | `() -> RtosScheduler` | - |
| `scheduler_free` | `(sched: ptr<RtosScheduler>) -> void` | - |
| `scheduler_add_task` | `( sched: ptr<RtosScheduler>, id: i32, priority: i32, period_ticks: i64 ) -> bool` | - |
| `scheduler_set_state` | `(sched: ptr<RtosScheduler>, task_id: i32, state: i32) -> bool` | - |
| `scheduler_tick` | `(sched: ptr<RtosScheduler>) -> i32` | Advances scheduler by one tick and returns the task ID of the highest priority ready task. Returns -1 if no task is eligible. |
| `sem_new` | `(initial: i32, max: i32) -> RtosSemaphore` | - |
| `sem_take` | `(sem: ptr<RtosSemaphore>) -> bool` | - |
| `sem_give` | `(sem: ptr<RtosSemaphore>) -> bool` | - |
| `mutex_new` | `() -> RtosMutex` | - |
| `mutex_lock` | `(mtx: ptr<RtosMutex>, task_id: i32) -> bool` | - |
| `mutex_unlock` | `(mtx: ptr<RtosMutex>, task_id: i32) -> bool` | - |
| `ring_buffer_new` | `(capacity: u32) -> RtosRingBuffer` | - |
| `ring_buffer_free` | `(rb: ptr<RtosRingBuffer>) -> void` | - |
| `ring_buffer_is_empty` | `(rb: ptr<RtosRingBuffer>) -> bool` | - |
| `ring_buffer_is_full` | `(rb: ptr<RtosRingBuffer>) -> bool` | - |
| `ring_buffer_count` | `(rb: ptr<RtosRingBuffer>) -> u32` | - |
| `ring_buffer_push` | `(rb: ptr<RtosRingBuffer>, item: i32) -> bool` | - |
| `ring_buffer_pop` | `(rb: ptr<RtosRingBuffer>, out_val: ptr<i32>) -> bool` | - |

### `rtree.flow`

A static R-tree: which of many rectangles touch a given one.  let t: RTree = rtree_new(boxes, n)

**Structs:** `RTree`, `RTreeHits`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `rtree_new` | `(boxes: ptr<f64>, n: i32) -> RTree` | Build the tree over n rectangles. They are copied. |
| `rtree_free` | `(t: ptr<RTree>) -> void` | - |
| `rtree_query` | `(t: ptr<RTree>, x0: f64, y0: f64, x1: f64, y1: f64) -> RTreeHits` | Look for the rectangles that touch this one. rtree_next goes through them, in no order that means something. |
| `rtree_next` | `(h: ptr<RTreeHits>) -> bool` | Go to the next one. False when there is none. |

### `sdl2.flow`

SDL2 bindings (minimal)  This is a deliberately tiny subset needed for simple 2D apps.

*No `export` items found (internal / extern-only module).*

### `simd.flow`

std.simd: 32 bytes at a time.  U8x32 is a block of 32 bytes. Each operation is a fixed loop over the

**Structs:** `U8x32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `u8x32_load` | `(p: ptr<u8>) -> U8x32` | - |
| `u8x32_load` | `(data: span<u8>, at: i32) -> U8x32` | The first and the last byte are read with their checks, so all 32 are inside. |
| `u8x32_store` | `(v: U8x32, p: ptr<u8>) -> void` | - |
| `u8x32_store` | `(v: U8x32, data: span<u8>, at: i32) -> void` | - |
| `u8x32_splat` | `(x: u8) -> U8x32` | - |
| `u8x32_eq` | `(a: U8x32, b: U8x32) -> U8x32` | - |
| `u8x32_lt` | `(a: U8x32, b: U8x32) -> U8x32` | - |
| `u8x32_and` | `(a: U8x32, b: U8x32) -> U8x32` | - |
| `u8x32_or` | `(a: U8x32, b: U8x32) -> U8x32` | - |
| `u8x32_any` | `(m: U8x32) -> bool` | - |
| `u8x32_all` | `(m: U8x32) -> bool` | - |
| `u8x32_count` | `(m: U8x32) -> i32` | - |
| `u8x32_first` | `(m: U8x32) -> i32` | - |
| `u8x32_mask` | `(m: U8x32) -> u32` | One bit for each byte of the block: bit i is the top bit of byte i, so a result of `u8x32_eq` or `u8x32_lt` becomes a 32-bit set of positions. `mask & (mask - 1)` then drops the lowest position, and a count of trailing zeros gives it, which is how a scanner walks the hits of a block |

### `slice.flow`

FLOW Slice Type A slice is a view into a contiguous block of memory (ptr + length)

*No `export` items found (internal / extern-only module).*

### `socket.flow`

TCP sockets that do not block, for macOS and Linux.  let server: i32 = sock_listen("127.0.0.1", 8080)

**Structs:** `SockWait`, `SockLayer`, `SockStream`

**Constants:**

- `SOCK_READ: i32`
- `SOCK_WRITE: i32`
- `SOCK_FAILED: i32`
- `SOCK_CLOSED: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `sock_listen` | `(host: string, port: i32) -> i32` | A socket that takes connections at a numeric address: "127.0.0.1" for this machine, "0.0.0.0" or "::" for every network it is on. Port 0 lets the system choose; sock_port tells which. |
| `sock_port` | `(fd: i32) -> i32` | - |
| `sock_accept` | `(fd: i32) -> i32` | The next connection, or sock_again() when none is waiting. |
| `sock_connect` | `(host: string, port: i32, timeout_ms: i32) -> i32` | Connect to a name or an address. |
| `sock_read` | `(fd: i32, p: ptr<u8>, n: i64) -> i64` | Up to n bytes. 0 is the end of the stream. |
| `sock_write` | `(fd: i32, p: ptr<u8>, n: i64) -> i64` | Returns how many of the n bytes were taken. |
| `sock_finish` | `(fd: i32) -> i32` | Send no more. The other side reads the end of the stream. |
| `sock_close` | `(fd: i32) -> i32` | - |
| `sock_poll` | `(set: ptr<SockWait>, n: i32, timeout_ms: i32) -> i32` | Wait until one of n sockets is ready, or timeout_ms milliseconds pass (-1 waits without end). Returns how many are ready and sets `got` of each. |
| `sock_clock_ms` | `() -> i64` | Milliseconds of a clock that only goes forward, for timeouts. |
| `sock_again` | `() -> i32` | The result of a call that has to wait. |
| `sock_error` | `(e: i32) -> string` | The text of a negative result. |
| `sock_stream` | `(fd: i32, layer: ptr<SockLayer>, name: string) -> SockStream` | The stream has to be closed with sock_stream_close also when it failed to start, which sock_stream_ok tells. |
| `sock_stream_ok` | `(s: ptr<SockStream>) -> bool` | - |
| `sock_stream_read` | `(s: ptr<SockStream>, p: ptr<u8>, n: i64) -> i64` | - |
| `sock_stream_write` | `(s: ptr<SockStream>, p: ptr<u8>, n: i64) -> i64` | - |
| `sock_stream_wants` | `(s: ptr<SockStream>, reading: bool, writing: bool) -> i32` | What to wait for before the next read, the next write, or either. |
| `sock_stream_finish` | `(s: ptr<SockStream>) -> void` | - |
| `sock_stream_close` | `(s: ptr<SockStream>) -> void` | - |
| `sock_stream_error` | `(s: ptr<SockStream>, e: i32) -> string` | The text of a negative result of a read or a write. |

### `sorting/core.flow`

Sorting library: shared core.  Everything the algorithm modules need in common: the element swap, the

**Constants:**

- `SORT_SCRATCH_CAPACITY: i64`
- `SORT_TAG_CAPACITY: i64`
- `SORT_COUNT_CAPACITY: i64`
- `SORT_INSERTION_CUTOFF: i64`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `sort_scratch` | `(n: i64) -> span<mut i32>` | A mutable view of the first `n` elements of the merge scratch. Returns a zero-length span when `n` exceeds the documented capacity, which every caller checks before relying on it. |
| `sort_tags` | `(n: i64) -> span<mut i32>` | A mutable view of the first `n` elements of the tag scratch. |
| `sort_counts` | `(k: i64) -> span<mut i32>` | A mutable view of the first `k` histogram slots, zeroed. |
| `sort_swap` | `(xs: &mut [i32], i: i64, j: i64) -> void` | - |
| `sort_reverse` | `(xs: &mut [i32]) -> void` | Reverse in place. Used by the descending wrappers and by the adversarial input generators in the test harness. |
| `sort_copy` | `(dst: &mut [i32], src: &[i32]) -> void` | Copy `src` over `dst`, element for element. Both are spans, so the lengths travel with the data and the shorter one bounds the copy. |
| `is_sorted` | `(xs: &[i32]) -> bool` | True when `xs` is in non-decreasing order. O(n), no allocation. |
| `is_sorted_descending` | `(xs: &[i32]) -> bool` | True when `xs` is in non-increasing order. |
| `is_strictly_increasing` | `(xs: &[i32]) -> bool` | True when `xs` is strictly increasing (no duplicates). |
| `is_sorted_by` | `(xs: &[i32], le: (i32, i32) -> bool) -> bool` | True when every adjacent pair satisfies `le`. The comparator is a first-class `(i32, i32) -> bool`. One caller-side note: a lambda written directly at the call site is not wrapped into the closure struct by the current C backend, so bind it to an annotated local first: |
| `spans_equal` | `(a: &[i32], b: &[i32]) -> bool` | Do two spans hold the same elements in the same order? |
| `span_min` | `(xs: &[i32]) -> i32` | Smallest and largest element. Returns 0 for an empty span; callers that care check `.len` first. |
| `span_max` | `(xs: &[i32]) -> i32` | - |
| `rng_seed` | `(seed: i64) -> void` | - |
| `rng_next` | `() -> i32` | Next value in [0, 2^31 - 1). |
| `rng_below` | `(bound: i32) -> i32` | Next value in [0, bound). Returns 0 for a non-positive bound. |
| `shuffle` | `(xs: &mut [i32]) -> void` | Fisher-Yates over a span, drawing from the LCG above. |
| `ord_key_f64` | `(x: f64) -> i64` | - |
| `ord_cmp_f64` | `(a: f64, b: f64) -> i32` | - |
| `is_sorted_total_f64` | `(xs: &[f64]) -> bool` | True when `xs` is in non-decreasing totalOrder. Unlike a check built from `<=`, this is correct in the presence of NaN and signed zero. |

### `sorting/gapped.flow`

Sorting library: gap sequence sorts.  Shell sort and comb sort are the same idea applied to two different

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `shell_sort` | `(xs: &mut [i32]) -> void` | - |
| `comb_sort` | `(xs: &mut [i32]) -> void` | comb_sort NOT stable best O(n log n)   average ~O(n^2 / 2^p) empirically near O(n log n) worst O(n^2)      extra space O(1) |

### `sorting/heap.flow`

Sorting library: the heap family.  A binary max-heap laid out in the span itself: the children of `i` live at

**Constants:**

- `TOURNAMENT_CAPACITY: i64`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `heapify` | `(xs: &mut [i32]) -> void` | Turn a span into a max-heap. Floyd's bottom-up construction: O(n), not O(n log n), because most nodes are near the leaves and sift down barely at all. |
| `heap_sort` | `(xs: &mut [i32]) -> void` | heap_sort NOT stable (the root/last swap reorders equal keys arbitrarily) best O(n log n)   average O(n log n)   worst O(n log n) extra space O(1) |
| `partial_sort` | `(xs: &mut [i32], k: i64) -> void` | partial_sort NOT stable O(n + k log n) with a full heapify, or O(n log k) via the bounded heap below, whichever the caller asks for. |
| `top_k_descending` | `(xs: &mut [i32], k: i64) -> void` | top_k_descending NOT stable O(n log k)   extra space O(1) Leaves the k largest elements in `xs[0..k]`, largest first. Same machinery |
| `tournament_sort` | `(xs: &mut [i32]) -> void` | - |

### `sorting/merge.flow`

Sorting library: the merge family.  Four ways to spend O(n) scratch to buy stability and an n log n worst case.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `merge_sort` | `(xs: &mut [i32]) -> void` | merge_sort (top-down) stable best O(n log n)   average O(n log n)   worst O(n log n) extra space O(n) from the shared scratch pool |
| `bottom_up_merge_sort` | `(xs: &mut [i32]) -> void` | bottom_up_merge_sort stable best O(n log n)   average O(n log n)   worst O(n log n) extra space O(n) |
| `natural_merge_sort` | `(xs: &mut [i32]) -> void` | natural_merge_sort stable best O(n) on an input that is already one run average O(n log r) where r is the number of runs |
| `tim_sort` | `(xs: &mut [i32]) -> void` | - |

### `sorting/quadratic.flow`

Sorting library: the quadratic family.  Six algorithms that all do O(n^2) work in the general case. Two of them

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `insertion_sort` | `(xs: &mut [i32]) -> void` | insertion_sort stable best O(n)   average O(n^2)   worst O(n^2)   extra space O(1) Pick it when: n is under ~32, or the input is nearly ordered. It is the |
| `binary_insertion_sort` | `(xs: &mut [i32]) -> void` | binary_insertion_sort stable best O(n log n) comparisons / O(n) moves average O(n^2) moves   worst O(n^2) moves   extra space O(1) |
| `selection_sort` | `(xs: &mut [i32]) -> void` | selection_sort NOT stable (the long-range swap jumps an equal element over its peers) best O(n^2)   average O(n^2)   worst O(n^2)   extra space O(1) moves: exactly n - 1 swaps, which is its one virtue. |
| `double_selection_sort` | `(xs: &mut [i32]) -> void` | double_selection_sort NOT stable best O(n^2)   average O(n^2)   worst O(n^2)   extra space O(1) Finds the minimum and the maximum in one pass, so it halves the number of |
| `bubble_sort` | `(xs: &mut [i32]) -> void` | bubble_sort stable best O(n) with the early-exit flag   average O(n^2)   worst O(n^2) extra space O(1) |
| `cocktail_shaker_sort` | `(xs: &mut [i32]) -> void` | cocktail_shaker_sort stable best O(n)   average O(n^2)   worst O(n^2)   extra space O(1) Bubble sort that alternates direction. It fixes bubble sort's one |
| `gnome_sort` | `(xs: &mut [i32]) -> void` | gnome_sort stable best O(n)   average O(n^2)   worst O(n^2)   extra space O(1) Insertion sort written as a single loop with one index that walks |
| `odd_even_sort` | `(xs: &mut [i32]) -> void` | odd_even_sort (brick sort) stable best O(n)   average O(n^2)   worst O(n^2)   extra space O(1) A bubble sort split into two independent phases. Every compare-exchange |

### `sorting/quick.flow`

Sorting library: the partitioning family.  Quicksort and its relatives. Everything here recurses by *slicing the span*:

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `quick_sort` | `(xs: &mut [i32]) -> void` | quick_sort NOT stable best O(n log n)   average O(n log n)   worst O(n^2) extra space O(log n) stack, from the recursion on the smaller half only |
| `dual_pivot_quick_sort` | `(xs: &mut [i32]) -> void` | dual_pivot_quick_sort NOT stable best O(n log n)   average O(n log n)   worst O(n^2) extra space O(log n) stack |
| `intro_sort` | `(xs: &mut [i32]) -> void` | intro_sort NOT stable best O(n log n)   average O(n log n)   worst O(n log n) extra space O(log n) stack |
| `random_pivot_quick_sort` | `(xs: &mut [i32]) -> void` | random_pivot_quick_sort NOT stable best O(n log n)   average O(n log n) expected   worst O(n^2) with probability that vanishes in n |
| `quickselect` | `(xs: &mut [i32], k: i64) -> i32` | quickselect NOT stable, and it permutes the input best O(n)   average O(n)   worst O(n^2) extra space O(1): the recursion is eliminated entirely |
| `median` | `(xs: &mut [i32]) -> i32` | The median. For an even length this is the lower of the two middle values, which is the convention that needs no arithmetic on the elements and so works for any orderable type. |
| `three_way_quick_sort` | `(xs: &mut [i32]) -> void` | three_way_quick_sort (Dutch national flag) NOT stable best O(n)   average O(n log n)   worst O(n^2) extra space O(log n) stack |

### `spice.flow`

SPICE NETLIST FRONT END: a subset parser that builds stdlib/circuit.flow structures.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `spice_node` | `(name: string) -> i32` | Look up a node by name from outside the parser. |
| `spice_node_count` | `() -> i32` | - |
| `spice_source` | `(name: string) -> i32` | Element index of a named source, or -1. |
| `spice_load` | `(path: string) -> bool` | Read a deck from disk. Returns false if the file is missing or larger than SPICE_MAX_TEXT. |
| `spice_parse` | `() -> bool` | Parse the loaded deck into stdlib/circuit.flow, then finalize it. The first non-blank line is the title, as SPICE requires. |
| `spice_error_line` | `() -> i32` | - |
| `spice_skipped` | `() -> i32` | - |
| `spice_has_tran` | `() -> bool` | - |
| `spice_tstep` | `() -> f64` | - |
| `spice_tstop` | `() -> f64` | - |
| `spice_uic` | `() -> bool` | - |
| `spice_has_dc` | `() -> bool` | - |
| `spice_dc_source` | `() -> i32` | - |
| `spice_dc_start` | `() -> f64` | - |
| `spice_dc_stop` | `() -> f64` | - |
| `spice_dc_step` | `() -> f64` | - |
| `spice_has_op` | `() -> bool` | - |

### `srir.flow`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `rect` | `(x: f32, y: f32, w: f32, h: f32, r: i32, g: i32, b: i32, a: i32) -> void` | - |
| `circle` | `(x: f32, y: f32, radius: f32, r: i32, g: i32, b: i32, a: i32) -> void` | - |
| `group` | `() -> void` | - |
| `end_group` | `() -> void` | - |
| `transform` | `(tx: f32, ty: f32, sx: f32, sy: f32, rot: f32) -> void` | - |
| `end_transform` | `() -> void` | - |
| `render` | `(filename: string, width: i32, height: i32) -> void` | - |

### `stable_kl.flow`

Initial scalar KL research implementation (Yang et al., arXiv:2611.30835). Positive finite f32 rates/scales; finite f32 means. f64 value and gradients refer to the exact supplied f32 parameters. No allocation or clamping.

**Structs:** `StableKLScalar`, `StableKLNormal`, `StableKLPoissonBoundary`, `StableKLCategorical`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `stable_kl_exponential` | `(rate_p: f32, rate_q: f32) -> StableKLScalar` | D(Exp(rate_p) \|\| Exp(rate_q)). |
| `stable_kl_poisson` | `(rate_p: f32, rate_q: f32) -> StableKLScalar` | D(Poisson(rate_p) \|\| Poisson(rate_q)). Zero rates deferred to boundary API. |
| `stable_kl_normal` | `(mean_p: f32, scale_p: f32, mean_q: f32, scale_q: f32) -> StableKLNormal` | D(N(mean_p, scale_p^2) \|\| N(mean_q, scale_q^2)). Scale contribution = (r-1)^2/2 + (r-1)-log(r). |
| `stable_kl_poisson_boundary` | `(rate_p: f32, rate_q: f32) -> StableKLPoissonBoundary` | - |
| `stable_kl_logits` | `(p: span<f64>, q: span<f64>) -> StableKLCategorical` | KL(softmax(p) \|\| softmax(q)) for raw logits. |
| `stable_kl_logits_grad` | `(p: span<f64>, q: span<f64>, grad_p: span<mut f64>, grad_q: span<mut f64>) -> StableKLCategorical` | KL(softmax(p) \|\| softmax(q)) with analytic gradients in grad_p and grad_q. grad_q = softmax(q) - softmax(p). grad_p[i] = P_i (w_i - E_P[w]) with w = log P - log Q. Outputs have the length of p. They are zeroed when the result is invalid or infinite, and untouched when their length is wrong. |
| `stable_kl_logits_f32` | `(p: span<f32>, q: span<f32>, scratch: span<mut f64>) -> StableKLCategorical` | - |
| `stable_kl_logits_grad_f32` | `(p: span<f32>, q: span<f32>, grad_p: span<mut f32>, grad_q: span<mut f32>, scratch: span<mut f64>) -> StableKLCategorical` | - |

### `string.flow`

FLOW String Utilities  Linear scans stay on the caller's buffer: parse, format and line walking

**Structs:** `ParseI64`, `ParseF64`, `Word`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `str_is_ascii_ws` | `(c: u8) -> bool` | ASCII whitespace that Python's int() accepts: space, tab, LF, VT, FF, CR. |
| `str_is_ascii_digit` | `(c: u8) -> bool` | - |
| `str_line_end` | `(s: string, start: i32) -> i32` | Exclusive end of the line starting at `start`: the index of the first LF or CR, or the length, without allocating. `start` past the end yields the length. str_line_next skips CRLF as one terminator. |
| `str_line_next` | `(s: string, end: i32) -> i32` | Start of the next line after a line that ended at `end`, or -1 if done. LF or CR advances one byte; CRLF advances two bytes. |
| `str_parse_i64_at` | `(s: string, start: i32) -> ParseI64` | Parse one signed decimal token starting at `start`. Leading ASCII whitespace is skipped, matching Python int(). The token is an optional sign and one or more digits. Overflow of i64 is an error (ok = false); the value never wraps. Trailing junk is left in `end` for the caller to |
| `str_parse_i64` | `(s: string) -> ParseI64` | Parse `s` as a whole, like Python int() on ASCII: leading and trailing whitespace allowed, anything else is an error. |
| `str_parse_i32` | `(s: string) -> ParseI64` | - |
| `str_format_i64` | `(buf: ptr<u8>, cap: i32, v: i64) -> i32` | Write decimal `v` into `buf[0 .. cap)` as a NUL-terminated string. Returns the number of characters written (excluding NUL), or -1 if `cap` is too small. No heap allocation. |
| `str_format_i32` | `(buf: ptr<u8>, cap: i32, v: i32) -> i32` | - |
| `str_parse_f64_at` | `(s: string, start: i32) -> ParseF64` | Parse one decimal float token starting at `start`, like Python float() on ASCII: optional sign, digits with an optional fraction, optional exponent, or inf/infinity/nan (case-insensitive). Underscores between digits are accepted. Hex floats are rejected. No heap allocation on the |
| `str_parse_f64` | `(s: string) -> ParseF64` | Parse `s` as a whole, like Python float() on ASCII: leading and trailing whitespace allowed, anything else is an error. |
| `str_utf8_next` | `(s: string, i: i32) -> i32` | Byte length of the well-formed UTF-8 sequence at `s[i]`, or 0 when the bytes there are not valid UTF-8. Rejects overlong encodings, surrogates and values above U+10FFFF. Does not allocate. |
| `str_utf8_valid` | `(s: string) -> bool` | True when `s` is well-formed UTF-8 (including the empty string). Linear scan; no heap. Invalid bytes fail closed. |
| `str_utf8_at` | `(s: string, i: i32) -> i32` | The code point of the UTF-8 sequence at `s[i]`, or -1 when the bytes there are not valid UTF-8. |
| `str_is_unicode_ws` | `(c: i32) -> bool` | True for the 25 code points that Unicode gives the White_Space property. |
| `str_next_word` | `(s: string, from: i32) -> Word` | The first word at or after byte `from`. Words are separated by Unicode white space. Bytes that are not valid UTF-8 belong to a word. let mut w: Word = str_next_word(line, 0) while w.found { |

### `strings.flow`

@module stdlib.strings @means  Everyday work with text: slices, searches, case, padding and `Text`, a buffer that builds a string piece by piece.

**Structs:** `Text`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `length` | `(s: string) -> i32` | - |
| `byte_at` | `(s: string, i: i32) -> i32` | The byte at i. |
| `text_of` | `(p: ptr<u8>, n: i32) -> string` | A new string of n bytes at p. |
| `to_int` | `(s: string) -> Option<i64>` | The whole number that s spells, or None. Space around it is allowed. |
| `to_float` | `(s: string) -> Option<f64>` | The number that s spells, or None: `2`, `-0.5`, `1e9`. |
| `slice` | `(s: string, start: i32, end: i32) -> string` | The bytes from `start` up to `end`. Positions outside s mean its ends. |
| `find_from` | `(s: string, part: string, start: i32) -> i32` | Where `part` first starts at or after `start`, or -1. |
| `find` | `(s: string, part: string) -> i32` | - |
| `contains` | `(s: string, part: string) -> bool` | - |
| `starts_with` | `(s: string, part: string) -> bool` | - |
| `ends_with` | `(s: string, part: string) -> bool` | - |
| `is_space` | `(c: i32) -> bool` | - |
| `is_digit` | `(c: i32) -> bool` | - |
| `is_letter` | `(c: i32) -> bool` | - |
| `trim` | `(s: string) -> string` | s without the spaces at its ends. |
| `upper` | `(s: string) -> string` | - |
| `lower` | `(s: string) -> string` | - |
| `same_word` | `(a: string, b: string) -> bool` | True when a and b differ at most in the case of ASCII letters. |
| `compare` | `(a: string, b: string) -> i32` | Below 0 when a sorts before b by bytes, 0 when equal, above 0 after. |
| `split` | `(s: string, by: string) -> List<string>` | The parts of s between the separators, empty ones too. The list and its strings are the caller's. |
| `lines` | `(s: string) -> List<string>` | The lines of s, without their ends. A last newline starts no line. |
| `join` | `(parts: List<string>, by: string) -> string` | The parts with `by` between each pair. |
| `repeat` | `(s: string, times: i32) -> string` | - |
| `pad_right` | `(s: string, width: i32) -> string` | s with spaces after it, or before it, to fill `width` bytes. |
| `pad_left` | `(s: string, width: i32) -> string` | - |
| `text_new` | `() -> Text` | - |
| `text_reserve` | `(self: ptr<Text>, more: i32) -> void` | - |
| `text_add_bytes` | `(self: ptr<Text>, p: ptr<u8>, n: i32) -> void` | - |
| `text_add` | `(self: ptr<Text>, s: string) -> void` | - |
| `text_add_byte` | `(self: ptr<Text>, c: i32) -> void` | - |
| `text_fill` | `(self: ptr<Text>, c: i32, n: i32) -> void` | n times the byte c. Nothing when n is not above 0. |
| `text_add_int` | `(self: ptr<Text>, v: i64) -> void` | - |
| `text_add_float` | `(self: ptr<Text>, v: f64, digits: i32) -> void` | v with `digits` significant digits at most, as C's %g. |
| `text_clear` | `(self: ptr<Text>) -> void` | - |
| `text_view` | `(self: Text) -> string` | The text so far. It is valid until the next change. |
| `text_copy` | `(self: Text) -> string` | The text so far as a string of its own. |
| `text_release` | `(self: ptr<Text>) -> void` | - |

### `sum.flow`

Flow Standard Library: Option and Result  Two sum types with type parameters, and the functions most programs want

**Enums:** `Option`, `Result`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `is_some` | `<T>(o: Option<T>) -> bool` | True when the option holds a value. |
| `is_none` | `<T>(o: Option<T>) -> bool` | True when the option is empty. |
| `unwrap_or` | `<T>(o: Option<T>, fallback: T) -> T` | The held value, or `fallback` when the option is empty. |
| `is_ok` | `<T, E>(r: Result<T, E>) -> bool` | True when the result is Ok. |
| `is_err` | `<T, E>(r: Result<T, E>) -> bool` | True when the result is Err. |
| `ok_or` | `<T, E>(r: Result<T, E>, fallback: T) -> T` | The Ok value, or `fallback` when the result is Err. |
| `to_option` | `<T, E>(r: Result<T, E>) -> Option<T>` | The Ok value as an option. An Err becomes None. |
| `to_result` | `<T, E>(o: Option<T>, error: E) -> Result<T, E>` | The held value as a result. An empty option becomes Err(error). |

### `sys.flow`

std.sys: the file system and the clock as effects, with handlers for memory, for a disk that fails on request, and for the real machine.

**Effects:** `Fs`, `Clock`, `Stdio`

**Capabilities:** `MemFs`, `SimFs`, `SystemFs`, `FixedClock`, `SystemClock`, `SystemStdio`, `CaptureStdio`

**Constants:**

- `IO_OK: i32`
- `IO_ERROR: i32`
- `NO_SPACE: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `disk_faults` | `(eio_at: i32, space: i32) -> void` | Change the faults of the SimFs that is installed. Writes are still counted from its install. |
| `stdio_captured` | `() -> string` | Everything written through the CaptureStdio that is installed. |

### `sys_info.flow`

System information helpers (extern-backed)

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `os_name` | `() -> string` | - |
| `cpu_name` | `() -> string` | - |
| `cpu_arch` | `() -> string` | - |
| `cpu_cores` | `() -> i32` | - |
| `cpu_features_string` | `() -> string` | - |

### `tasks.flow`

Structured concurrency on a virtual clock.  A task is a call of a function that returns TASK_OK or TASK_FAILED. It

**Structs:** `GroupResult`

**Constants:**

- `GROUP_ALL: i32`
- `GROUP_RACE: i32`
- `GROUP_RACE_OK: i32`
- `GROUP_SCOPE: i32`
- `TASK_OK: i32`
- `TASK_FAILED: i32`
- `TASK_CANCELLED: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `tasks_reset_clock` | `() -> void` | Start the clock again from 0. |
| `tasks_now_ms` | `() -> i64` | Milliseconds since the last tasks_reset_clock(). |
| `tasks_real_time` | `(on: bool) -> void` | Choose the clock, and start it from 0. On the real clock a sleep takes real time, and the time a task spends computing counts. The rules of the groups are the same on both. The virtual clock is the default. |
| `task_sleep` | `(ms: i64) -> bool` | Sleep for `ms`. Returns true after the full sleep, and false when the task was cancelled before or during it. Outside a task it moves the clock forward. |
| `task_pause` | `(ms: i64) -> void` | Sleep for `ms` whether or not the task is cancelled. For cleanup that takes time. |
| `task_cancelled` | `() -> bool` | True once the task's group has settled without it. |
| `task_index` | `() -> i32` | The task's place in its group, counted from 0. Outside a task, -1. |
| `task_set_value` | `(v: i64) -> void` | Leave a value for the group's result: GroupResult.values[task_index()]. |
| `group_new` | `(mode: i32, limit: i32) -> i32` | A new, empty group. `mode` is one of the GROUP_ constants. `limit` is the most tasks that run at once, or 0 for no limit. |
| `group_add` | `(g: i32, body: ptr<void>, arg: i32) -> i32` | Add the task `body(arg)` to group g. `body` is a function from i32 to i32, passed as `name as ptr<void>`. Returns g, so calls chain. |
| `group_add_job` | `(g: i32, job: () -> i32) -> i32` | Add the task `job` to group g: a closure that takes nothing and returns a TASK_ status. `all { fetch(EAST, 3) }` adds `\|\| -> i32 { return fetch(EAST, 3) }`, so a task is any call. The locals it names are copied when the closure is made. Returns g, so calls chain. |
| `group_join` | `(g: i32) -> GroupResult` | Run group g and return when every task in it has finished. |

### `tensor.flow`

Tensor: N-dimensional array type for neural networks (stdlib) Import: import "stdlib/tensor.flow" MLIR-first ML workloads: use with `flow ml` or `flow mlir-run`

*No `export` items found (internal / extern-only module).*

### `text.flow`

Text drawing for the gfx backends: blits stdlib/font.flow glyphs as rects.  Games used to hand-roll seven-segment digits out of rectangles. This draws

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `gfx_draw_char` | `(g: Gfx, x: i32, y: i32, ch: i32, scale: i32, r: i32, gr: i32, b: i32) -> i32` | One character. Returns the x advance so callers can chain. |
| `gfx_draw_text` | `(g: Gfx, x: i32, y: i32, s: string, scale: i32, r: i32, gr: i32, b: i32) -> i32` | - |
| `gfx_draw_text_centered` | `(g: Gfx, cx: i32, y: i32, s: string, scale: i32, r: i32, gr: i32, b: i32) -> i32` | Centered on `cx`. |
| `gfx_draw_text_right` | `(g: Gfx, rx: i32, y: i32, s: string, scale: i32, r: i32, gr: i32, b: i32) -> i32` | Right edge at `rx`. |
| `gfx_draw_int` | `(g: Gfx, x: i32, y: i32, n: i32, scale: i32, r: i32, gr: i32, b: i32) -> i32` | Integers without going through string formatting: draw digits directly so callers need no scratch buffer. |
| `gfx_draw_int_right` | `(g: Gfx, rx: i32, y: i32, n: i32, scale: i32, r: i32, gr: i32, b: i32) -> i32` | - |
| `gfx_draw_int_padded` | `(g: Gfx, x: i32, y: i32, n: i32, width: i32, scale: i32, r: i32, gr: i32, b: i32) -> i32` | Zero-padded to `width` digits (clock and score displays). |
| `gfx_draw_fixed` | `(g: Gfx, x: i32, y: i32, value: f64, decimals: i32, scale: i32, r: i32, gr: i32, b: i32) -> i32` | Fixed-point float with `decimals` places (no printf, no allocation). |

### `time.flow`

The monotonic clock. The UTC calendar clock is `std.utc`.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `get_time` | `() -> f64` | - |

### `tls.flow`

TLS as a layer over a socket: a SockLayer for std.socket's streams, for a program that speaks a protocol of its own. std.https has it ready for HTTP.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `tls_client` | `() -> ptr<SockLayer>` | For connecting to servers that the system trusts. Null when it cannot be set up, and tls_error says why. |
| `tls_client_trusting` | `(ca_file: string) -> ptr<SockLayer>` | For connecting to servers whose certificate is in ca_file, or signed by one that is. The file is PEM. No other certificate is trusted. |
| `tls_server` | `(cert_file: string, key_file: string) -> ptr<SockLayer>` | For accepting connections, with a certificate chain and its key in PEM files. |
| `tls_error` | `() -> string` | Why the last of the three calls above gave null. |
| `tls_free` | `(layer: ptr<SockLayer>) -> void` | Every stream with this layer has to be closed first. |
| `tls_self_signed` | `(cert_file: string, key_file: string, host: string) -> bool` | Write a key and a certificate for `host` that is signed by itself and good for 30 days, for development. Only its owner can read the key file. |

### `tuple.flow`

Flow Standard Library: tuples  `import std.tuple` lets a file write a tuple of 2 to 6 values:

**Structs:** `Tuple2`, `Tuple3`, `Tuple4`, `Tuple5`, `Tuple6`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `tuple2` | `<A, B>(a: A, b: B) -> Tuple2<A, B>` | - |
| `tuple3` | `<A, B, C>(a: A, b: B, c: C) -> Tuple3<A, B, C>` | - |
| `tuple4` | `<A, B, C, D>(a: A, b: B, c: C, d: D) -> Tuple4<A, B, C, D>` | - |
| `tuple5` | `<A, B, C, D, E>(a: A, b: B, c: C, d: D, e: E) -> Tuple5<A, B, C, D, E>` | - |
| `tuple6` | `<A, B, C, D, E, F>(a: A, b: B, c: C, d: D, e: E, f: F) -> Tuple6<A, B, C, D, E, F>` | - |

### `ui.flow`

FLOW Terminal UI Helpers  Minimal, dependency-free helpers for building text UIs.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `ui_clear` | `() -> void` | ANSI escape helpers --------------------------------------------------------- |
| `ui_hide_cursor` | `() -> void` | - |
| `ui_show_cursor` | `() -> void` | - |
| `ui_reset_style` | `() -> void` | - |
| `ui_bold_on` | `() -> void` | - |
| `ui_dim_on` | `() -> void` | - |
| `ui_fg` | `(code: i32) -> void` | - |
| `ui_bg` | `(code: i32) -> void` | - |
| `ui_newline` | `() -> void` | - |
| `ui_flush` | `() -> void` | - |
| `ui_print_spaces` | `(n: i32) -> void` | - |
| `ui_read_char` | `() -> i32` | Input helpers --------------------------------------------------------------- |
| `ui_read_non_newline_char` | `() -> i32` | - |
| `ui_consume_line` | `() -> void` | - |

### `ui2d.flow`

UI2D: tiny immediate-mode 2D drawing on SDL2  This is "graphics library written in FLOW": rectangles + a built-in bitmap

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `ui2d_init` | `(title: string, w: i32, h: i32) -> Ui2D` | - |
| `ui2d_shutdown` | `(ui: Ui2D) -> void` | - |
| `ui2d_poll` | `(ui: Ui2D) -> Ui2D` | - |
| `ui2d_key_down` | `(scancode: i32) -> bool` | - |
| `ui2d_begin` | `(ui: Ui2D, clear: Color) -> void` | - |
| `ui2d_end` | `(ui: Ui2D) -> void` | - |
| `ui2d_fill_rect` | `(ui: Ui2D, x: i32, y: i32, w: i32, h: i32, c: Color) -> void` | - |
| `ui2d_draw_digit` | `(ui: Ui2D, x: i32, y: i32, d: i32, scale: i32, c: Color) -> void` | - |
| `ui2d_draw_number` | `(ui: Ui2D, x: i32, y: i32, n: i32, scale: i32, c: Color) -> void` | - |

### `ui_layout.flow`

Simple UI layout helpers for DSL blocks

**Structs:** `UiRect`, `UiLayoutFrame`, `UiLayoutState`

**Constants:**

- `UI_JUSTIFY_START: i32`
- `UI_JUSTIFY_CENTER: i32`
- `UI_JUSTIFY_END: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `ui_layout_set_view` | `(state: ptr<UiLayoutState>, win_w: f32, win_h: f32) -> void` | - |
| `ui_next_rect` | `(state: ptr<UiLayoutState>) -> UiRect` | - |
| `ui_layout_begin` | `(state: ptr<UiLayoutState>, cols: i32, rows: i32, pad: i32) -> void` | - |
| `ui_layout_end` | `(state: ptr<UiLayoutState>) -> void` | - |
| `ui_row_begin` | `(state: ptr<UiLayoutState>, cols: i32, gap: i32, pad: i32, justify: i32) -> void` | - |
| `ui_row_end` | `(state: ptr<UiLayoutState>) -> void` | - |
| `ui_column_begin` | `(state: ptr<UiLayoutState>, rows: i32, gap: i32, pad: i32, justify: i32) -> void` | - |
| `ui_column_end` | `(state: ptr<UiLayoutState>) -> void` | - |
| `ui_grid_begin` | `(state: ptr<UiLayoutState>, cols: i32, rows: i32, gap: i32, pad: i32, justify_x: i32, justify_y: i32) -> void` | - |
| `ui_grid_end` | `(state: ptr<UiLayoutState>) -> void` | - |
| `ui_stack_begin` | `(state: ptr<UiLayoutState>) -> void` | - |
| `ui_stack_end` | `(state: ptr<UiLayoutState>) -> void` | - |
| `ui_box` | `(state: ptr<UiLayoutState>) -> UiRect` | - |
| `ui_layout_unit` | `(state: ptr<UiLayoutState>) -> f32` | - |

### `units_si.flow`

SI Units Module - Base dimensions and SI-prefixed units  Provides base SI dimensions and common derived units with SI prefixes.

*No `export` items found (internal / extern-only module).*

### `utc.flow`

Flow stdlib: the UTC calendar clock, for tools as well as programs.

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `utc_now_iso8601` | `() -> string` | The current UTC calendar time as `YYYY-MM-DDTHH:MM:SSZ`, seconds resolution, for example `2026-12-09T13:20:00Z`. Always UTC with the `Z` suffix, so values of this shape sort in time order as strings. "" when the system clock or the formatting fails. |

### `vec.flow`

Flow Standard Library: Vector Types Built-in Vec2/Vec3 with operator overloading

*No `export` items found (internal / extern-only module).*

### `vulkan.flow`

Vulkan Flow wrapper (macOS + MoltenVK demo bridge)

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `vulkan_run_basic` | `(opts: VulkanOptions) -> i32` | - |
| `vulkan_run_advanced` | `(opts: VulkanOptions) -> i32` | - |
| `vulkan_run_basic_with_config` | `(opts: VulkanOptions, cfg: VulkanConfig) -> i32` | - |
| `vulkan_run_advanced_with_config` | `(opts: VulkanOptions, cfg: VulkanConfig) -> i32` | - |

### `vulkan_abi_renderer.flow`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `abi_renderer_init` | `() -> AbiRenderer` | - |
| `abi_renderer_begin_frame` | `(r: AbiRenderer) -> i32` | - |
| `abi_renderer_end_frame` | `(r: AbiRenderer) -> void` | - |
| `abi_renderer_create_instance_buffer` | `(r: AbiRenderer, capacity: i32) -> i32` | - |
| `abi_renderer_update_instance_buffer` | `(r: AbiRenderer, buf: i32, instance_data: ptr<f32>, count: i32) -> void` | - |
| `abi_renderer_draw_instance_buffer` | `(r: AbiRenderer, buf: i32, count: i32) -> void` | - |
| `abi_renderer_create_texture` | `(r: AbiRenderer, width: i32, height: i32) -> i32` | - |
| `abi_renderer_update_texture` | `(r: AbiRenderer, tex: i32, pixels: ptr<u8>, width: i32, height: i32) -> void` | - |
| `abi_renderer_upload_mesh` | `(r: AbiRenderer, vertices: ptr<f32>, vertex_count: i32, indices: ptr<u16>, index_count: i32) -> void` | - |
| `abi_renderer_set_clear` | `(r: AbiRenderer, r_col: f32, g_col: f32, b_col: f32) -> void` | - |
| `abi_renderer_set_camera` | `(r: AbiRenderer, distance: f32, pitch: f32, yaw: f32) -> void` | - |
| `abi_renderer_set_viewport` | `(r: AbiRenderer, width: i32, height: i32) -> void` | - |
| `abi_renderer_set_window_scale` | `(r: AbiRenderer, scale: f32, force_square: bool) -> void` | - |

### `vulkan_renderer.flow`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `renderer_basic` | `() -> Renderer` | - |
| `renderer_advanced` | `() -> Renderer` | - |
| `renderer_set_clear` | `(r: Renderer, r_col: f32, g_col: f32, b_col: f32) -> Renderer` | - |
| `renderer_set_window` | `(r: Renderer, w: i32, h: i32, title: string) -> Renderer` | - |
| `renderer_set_texture` | `(r: Renderer, path: string) -> Renderer` | - |
| `renderer_set_texture2` | `(r: Renderer, path: string) -> Renderer` | - |
| `renderer_pick_texture` | `(r: Renderer) -> Renderer` | - |
| `renderer_pick_texture2` | `(r: Renderer) -> Renderer` | - |
| `renderer_set_camera` | `(r: Renderer, distance: f32, pitch: f32, yaw: f32) -> Renderer` | - |
| `renderer_set_camera_speed` | `(r: Renderer, move_speed: f32, mouse_sensitivity: f32) -> Renderer` | - |
| `renderer_set_camera_smoothing` | `(r: Renderer, smoothing: f32) -> Renderer` | - |
| `renderer_set_material1` | `(r: Renderer, r_col: f32, g_col: f32, b_col: f32) -> Renderer` | - |
| `renderer_set_material2` | `(r: Renderer, r_col: f32, g_col: f32, b_col: f32) -> Renderer` | - |
| `renderer_set_instances` | `(r: Renderer, count: i32) -> Renderer` | - |
| `renderer_set_trace` | `(r: Renderer, trace_on: bool) -> Renderer` | - |
| `renderer_set_validation` | `(r: Renderer, validation_on: bool) -> Renderer` | - |
| `renderer_run` | `(r: Renderer) -> i32` | - |

### `widgets.flow`

std.widgets: labels, buttons, sliders, text fields and lists for a native window, on the rectangles of std.ui_layout.

**Structs:** `WidgetInput`, `WidgetDraw`, `Widgets`

**Constants:**

- `WIDGET_RECT: i32`
- `WIDGET_TEXT: i32`
- `WIDGET_BACKSPACE: i32`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `widgets_new` | `() -> Widgets` | - |
| `widgets_begin` | `(ui: ptr<Widgets>, input: WidgetInput) -> void` | - |
| `widgets_end` | `(ui: ptr<Widgets>) -> void` | - |
| `widgets_inside` | `(r: UiRect, x: i32, y: i32) -> bool` | True when (x, y) is in the rectangle. |
| `widgets_label` | `(ui: ptr<Widgets>, r: UiRect, text: string) -> void` | - |
| `widgets_button` | `(ui: ptr<Widgets>, id: i32, r: UiRect, label: string) -> bool` | True in the frame the pointer is let go over the button it was pressed on. |
| `widgets_slider` | `(ui: ptr<Widgets>, id: i32, r: UiRect, value: ptr<f32>) -> bool` | A value from 0 to 1, set by a press and a drag. True when it changed. |
| `widgets_field` | `(ui: ptr<Widgets>, id: i32, r: UiRect, buf: span<mut u8>) -> bool` | A line of UTF-8 text in `buf`, which is kept ended by a zero byte. A press in the rectangle gives it the keys. True when the text changed. |
| `widgets_list` | `(ui: ptr<Widgets>, id: i32, r: UiRect, items: span<string>, row: i32, top: ptr<i32>, selected: ptr<i32>) -> bool` | Rows of `row` pixels. `top` is the first item shown, which the wheel moves while the pointer is over the list. Rows that do not fit whole are not drawn. A press on a row selects it. True when the selection changed. |

### `widgets_window.flow`

std.widgets_window: a gfx window for std.widgets. It reads the pointer and the keys of the window and paints the list of a frame.

**Structs:** `WidgetWindow`

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `widgets_window_new` | `() -> WidgetWindow` | - |
| `widgets_window_input` | `(g: Gfx, w: ptr<WidgetWindow>) -> WidgetInput` | The input of this frame. The text lasts until the next call. |
| `widgets_window_paint` | `(g: Gfx, ui: ptr<Widgets>) -> void` | - |

### `wire.flow`

Whole arrays of numbers as bytes, for files and networks.  wire_put_f32(out, samples, n)       # 4 * n bytes, lowest byte first

**Functions:**

| Name | Signature | Docs |
|------|-----------|------|
| `wire_put_f32` | `(out: ptr<u8>, src: ptr<f32>, n: i64) -> void` | - |
| `wire_get_f32` | `(out: ptr<f32>, src: ptr<u8>, n: i64) -> void` | - |
| `wire_put_f64` | `(out: ptr<u8>, src: ptr<f64>, n: i64) -> void` | - |
| `wire_get_f64` | `(out: ptr<f64>, src: ptr<u8>, n: i64) -> void` | - |
| `wire_put_i32` | `(out: ptr<u8>, src: ptr<i32>, n: i64) -> void` | - |
| `wire_get_i32` | `(out: ptr<i32>, src: ptr<u8>, n: i64) -> void` | - |
| `wire_put_f32_be` | `(out: ptr<u8>, src: ptr<f32>, n: i64) -> void` | - |
| `wire_get_f32_be` | `(out: ptr<f32>, src: ptr<u8>, n: i64) -> void` | - |
| `wire_put_f64_be` | `(out: ptr<u8>, src: ptr<f64>, n: i64) -> void` | - |
| `wire_get_f64_be` | `(out: ptr<f64>, src: ptr<u8>, n: i64) -> void` | - |
| `wire_put_i32_be` | `(out: ptr<u8>, src: ptr<i32>, n: i64) -> void` | - |
| `wire_get_i32_be` | `(out: ptr<i32>, src: ptr<u8>, n: i64) -> void` | - |

