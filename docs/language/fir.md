# Filters

`@fir` and `@biquad` on a function with an empty body declare a streaming
filter. The program states the filter. The compiler writes the storage and the
loops, once, for both the C and the MLIR backend.

```flow
@fir(0.25, 0.5, 0.25)
function smooth(z: ptr<f32>, x: ptr<f32>, y: ptr<f32>, n: i32) {}

@fir(taps=h, count=64)
function filter(h: ptr<f32>, z: ptr<f32>, x: ptr<f32>, y: ptr<f32>, n: i32) {}

@biquad(0.2, 0.4, 0.2, -0.5, 0.25)
function lowpass(z: ptr<f32>, x: ptr<f32>, y: ptr<f32>, n: i32) {}
```

The last four parameters are the state, input, output and count. The first
three are `ptr<f32>`, or all `ptr<f64>`. The count is `i32`. Nothing happens
when `n <= 0`. Nothing is allocated and nothing locks. State is zeroed to
reset a filter. Cutting a signal into blocks does not change the output of a
strict filter.

The state must not overlap the input, output or coefficients.

A buffer needs no alignment beyond that of its element type. The vector loads
are unaligned, and no form asserts an alignment to the compiler behind it.

## FIR

For `T` taps and each `i` from 0 to `n`:

`y[i] = h[0]*x[i] + h[1]*x[i-1] + ... + h[T-1]*x[i-T+1]`

The products are added from `h[0]` upward. `x[-j]` is `z[j-1]`. After the call
`z[j]` holds `x[n-1-j]`, or the older entry when the block was shorter. `z`
has `T-1` elements. `x` and `y` may be the same buffer.

Taps are float literals, or `taps=` an array or pointer with `count=`. Taps
passed in a pointer may change between calls. At most 4096.

### Rates

`decimate=M`: `n` counts outputs. `x` holds `n*M` inputs and `y[j]` is the
filter's output at input `j*M`. The state has `T-1` elements.

`interpolate=L`: `n` counts inputs. `y` holds `n*L` outputs and `y[j*L+p]`
sums `h[p+k*L]*x[j-k]` over `k`. No gain is applied. The state has
`ceil(T/L)-1` elements. `T >= L`.

`M` and `L` are 2 to 64. Only kept outputs and given inputs are multiplied.

### Forms

| Form | Storage and loop |
| --- | --- |
| `plain` | State shifted by one for every sample. The reference. |
| `ring` | Circular state, a wrap test for every tap. |
| `split` | Circular state read as two contiguous spans. |
| `mirror` | Doubled circular state read as one contiguous span. |
| `block` | Taps read `x` directly. No delay line. |
| `mask` | Circular state of a power of two length, the index masked. Never chosen. |
| `reversed` | `block` with the taps copied in reverse. Strict adds in the plain order. `relaxed` walks both arrays upward. Never chosen. |
| `fft` | Overlap-save on real input, two blocks to a transform. `relaxed` only, up to 1024 taps. |
| `ola` | Overlap-add. `relaxed` only, up to 1024 taps. Never chosen. |
| `transposed` | The state of the loop is the partial sums. `relaxed` only. Never chosen. |

The twiddles of `fft` and `ola` are computed by the compiler and kept as
tables in the program. In every form `z` holds past inputs, so the forms can
be swapped between builds.

In `block` at rate 1, a step computes `4*sums` outputs as the lanes of `sums`
vectors of four. Every lane adds its taps in the plain order. `sums=` is 1 to
4. Decimators compute four scalar outputs a step. Rates have the forms `plain`
and `block`.

### Choice

The default is `block`. It needs the buffers apart. This is tested when the
function runs. When they overlap, filters of up to 8 taps, rate filters and
recognised loops run `plain`, and longer ones run `mirror`.

A `relaxed` filter of 1024 taps at rate 1 takes `fft`. Calls shorter
than half the transform length run `block`.

Kernels of up to 16 taps are written as straight lines. Longer ones loop.

A step holds two vectors below 16 taps and four from 16. The measured costs
are in `docs/project/dsp-lowering-benchmarks.md`.

The choice depends only on the tap count and the options. The compiler reads
no information about the target. `form=` forces a form and `form=plain` opts
out.

A call of fewer than 65 samples lays the history and the input in one window
and runs the same kernels over it, in a helper of its own. The bits are the
same.

The constants of the choice have a column for x86-64 and one for AArch64,
equal today. `target=x86_64` or `target=aarch64`, or `FLOW_FIR_TARGET`, picks
the column. `FLOW_FIR_COSTS=name=value,...` replaces a constant while
calibrating: `wide_taps`, `narrow_call` (the short call limit), `fft_taps`,
`fft_long_taps`, `fft_call`.

Two options describe the program's use, and change the choice:

- `block=N`, the samples a call usually has. From 4096 a relaxed filter of 256
  taps or more takes `fft`. Below 4096 it stays on `block`. At 64 or less a
  step holds two vectors.
- `memory=B`, the most stack in bytes the filter may use. A form whose buffers
  do not fit is passed over, down to `plain`.

`FLOW_FIR_REMARKS=1` prints the choice, why, and the bytes of state and stack.
`FLOW_FIR_REMARKS=all` adds a line for each form: the multiplies an output,
state, stack, rounding and whether the buffers must be apart, or why the form
is refused. In every form `z[j]` is `x[n-1-j]` after a call, and no form adds
latency.
`FLOW_DSP_DUMP=1` prints the Flow the declarations became.

### Recognised loops

`@fir(auto)` above a hand written loop of exactly this shape lowers it as
`@fir(taps=h, count=T)`, with the same results also when buffers overlap:

```flow-pseudocode
for i in 0 to n {
    let s: f32 = x[i]
    let mut acc: f32 = h[0] * s
    for k in 1 to T {
        acc = acc + h[k] * z[k - 1]
    }
    let mut j: i32 = T-2
    while j > 0 {
        z[j] = z[j - 1]
        j = j - 1
    }
    z[0] = s
    y[i] = acc
}
```

The local names are free. `T` and `T-2` are literals and `T >= 2`. Anything
else is compiled as written, and the remarks name the first line that differs.

## Biquad cascades

Each section has `b0, b1, b2, a1, a2`, with `a0 = 1`, and feeds the next:

`y = b0*x + b1*x1 + b2*x2 - a1*y1 - a2*y2`

Give five literals a section, or `coeffs=` with `sections=`. At most 64.
Coefficients in a pointer are read once for each call.

Literal sections must be stable: both poles inside the unit circle, which is
`|a2| < 1` and `|a1| < 1 + a2`. `unstable` accepts one that is not.
Coefficients in a pointer are not checked.

`form=` is the structure. It fixes the rounding and the meaning of the state,
so the compiler does not change it: `df2t` (default, `s1, s2` a section),
`df1` (`x1, x2, y1, y2`) or `df2` (`w1, w2`).

`order=sample` passes each sample through every section. `order=section` runs
each section over the block, and falls back to `sample` when `x` and `y`
partly overlap. The results are equal. The default is `sample` up to 4
sections.

## Spans

The state, input and output of `@fir` and `@biquad` may be `span<f32>` or
`span<f64>`. A call with `n > 0` reads the last element it needs of each, once,
so a short span traps before any output. The loops then use pointers.
Coefficients in a pointer are not checked.

## Sample rates and channels

A signal can have a type of its own for each rate and channel count:

```flow
distinct type Mono48 = span<f32>
distinct type Mono24 = span<f32>

@fir(0.5, 0.5, decimate=2)
function halve(z: span<f32>, x: Mono48, y: Mono24, n: i32) {}
```

Banks and chains take these types too, and plain spans. A chain over spans
checks the length of `x` and `y`, and each filter checks its state. A chain of
two filters for different types does not type check.

A `Mono24` buffer passed as `x` does not type check. A filter that keeps the
rate takes one type for input and output. Cast a plain span at the place where
its rate is known, with `s as Mono48`.

The compiler does not know what the name means. `Mono48` holds 48 kHz mono
because the program says so, and `hz=` is not checked against it. The
`distinct type` has to be in the file that declares the filter. A distinct span
has no `.len` of its own: cast it back with `x as span<f32>`.

A generic struct of your own can carry the number itself. `Stream<f32, 48000>`
and `Stream<f32, 44100>` are different types. Filters do not take such a struct
as a signal yet.

## Banks

`@fir_bank(channels=C, ...)` and `@biquad_bank(channels=C, ...)` run one
filter on `C` interleaved channels, 2 to 64: sample `i` of channel `c` is
`x[i*C + c]`, and `n` counts samples of each channel. Four channels are the
lanes of one vector. Each channel has the bits of the mono filter. `x` and `y`
are the same buffer or apart.

A FIR bank's state holds `(T-1)*C` elements, entry `j` of channel `c` at
`j*C + c`. A biquad bank's holds element `j` of section `s` at
`(s*m + j)*C + c`, where `m` is the elements a section has.

## Fixed point

`@fir_fixed(q=15, ...)` takes `ptr<i16>` state, input and output, and `q=31`
takes `ptr<i32>`. Taps are literals from -1.0 to 1.0, rounded to the nearest
multiple of `2^-q`. The sum is kept in `i64`, rounded to nearest once and
saturated. `q=15` products are exact. `q=31` drops the low 16 bits of each.

Against the same filter in real arithmetic, the error in output steps is at
most `0.5`, plus half a step for each tap from rounding the taps, plus
`T/32768` for `q=31`.

## Oscillator

```flow
@oscillator
function tone(z: ptr<f32>, x: ptr<f32>, y: ptr<f32>, n: i32) {}
```

`x[i]` is the frequency in cycles a sample, below 2^62 in size. `z[0]` is the
phase in cycles. `y[i] = sin(2*pi*phase)`, then the phase advances and wraps.
`@oscillator(relaxed)` uses a polynomial of degree 11 in place of `sin`,
within `3e-7` of it for `f32` and `6e-8` for `f64`. `@oscillator(table)`
interpolates in 1024 points of a cycle, within `4.8e-6`.

## Chains

```flow
@fir(0.25, 0.5, 0.25)
function first(z: ptr<f32>, x: ptr<f32>, y: ptr<f32>, n: i32) {}

@biquad(0.2, 0.4, 0.2, -0.5, 0.25)
function second(z: ptr<f32>, x: ptr<f32>, y: ptr<f32>, n: i32) {}

@chain(first, second)
function both(za: ptr<f32>, zb: ptr<f32>, x: ptr<f32>, y: ptr<f32>, n: i32) {}
```

The result is `second(first(x))`. Both are filters of the shape
`(z, x, y, n)`. With strict filters the bits are those of the two calls.

Two `@biquad` filters of one literal section each, with the same `form=`, are
written as one loop. `x` and `y` are then the same buffer or apart. Any other
chain runs 256 samples at a time through a stack buffer.

`@fir` and `@biquad` take `hz=`, the sample rate of the input. A chain of two
different declared rates is refused, and so is a chain with a bank or a
decimating or interpolating filter, whose buffers have other lengths.

## Rounding

The default is strict. Every product and every sum is rounded on its own, no
sum is reordered and no term is removed. The compiler names each product so
that no C compiler and no backend fuses it with a sum. The forms then give the
same bits, and so do x86-64 and AArch64, C and MLIR. Building the C with
`-ffp-contract=fast` or `-ffast-math` gives this up. GCC in its default GNU
mode is such a build on AArch64. `flow` passes `-std=c11`.

A recognised loop keeps the bits of the loop as written. The generated code
tests at run time whether the build fuses a product with a sum. Where it does,
the loop runs as written and nothing is rewritten. An infinite or NaN first
sample also takes the loop.

A relaxed filter may be fused and reordered. For inputs in `[-1, 1]` the
tests hold the `transposed` form within `T * 1.2e-7 * sum|h|` of `plain`, and
`fft` and `ola` within `64 * 1.2e-7 * sum|h|`, for `f32` at 33 taps. These are
measured budgets for that case and are no proof for other lengths.

`relaxed` allows more to a FIR filter, the phases of an interpolator included. Equal or opposite mirrored
literal taps share one multiply, and zero taps are dropped (straight line
kernels, up to 64 taps). `fft` becomes available. Results may differ in
rounding, and for NaN, infinity and signed zero. An `fft` filter spreads a
non-finite input over its whole transform.

## Capability matrix

Implemented and tested:

- `@fir` forms `plain`, `ring`, `split`, `mirror`, `block`, `mask`,
  `reversed`, `fft`, `ola`, `transposed`, on C and MLIR.
- Decimation and interpolation, `@biquad` cascades, banks, fixed point FIR,
  oscillators, span signatures.
- A recognised loop, automatic choice, remarks, opt out.

Experimental:

- `@chain`: one loop for two literal biquad sections only.
- Per target cost columns: equal today.
- The FIR-G graph tools: analysis only, they rewrite nothing.

Unsupported:

- Typed sample rates and channels: they are integers on a declaration, and the
  type system has no place for them yet.
- Domain operations in the production IR: filters are expanded to source
  before parsing.
- Dead channel removal: it needs every use of an output, which no pass tracks.
- Instruction, register and cache model: the choice uses measured thresholds.
- Alignment metadata: Flow source cannot state an alignment.
- Proofs: equivalence is checked by test.
- Memory and hardware counters: the harness reads time and symbol size.

To add a form, see `docs/project/adding-a-dsp-operation.md`.
