# Filters

`@fir` and `@biquad` on a function with an empty body declare a streaming
filter. The program states the filter. The compiler writes the storage and the
loops, once, for both the C and the MLIR backend.

```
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
| `fft` | Overlap-save. `relaxed` only, up to 1024 taps. |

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

The choice depends only on the tap count and the options. It reads no target
information. `form=` forces a form and `form=plain` opts out.
`FLOW_FIR_REMARKS=1` prints the choice and why.

### Recognised loops

`@fir(auto)` above a hand written loop of exactly this shape lowers it as
`@fir(taps=h, count=T)`, with the same results also when buffers overlap:

```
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

`form=` is the structure. It fixes the rounding and the meaning of the state,
so the compiler does not change it: `df2t` (default, `s1, s2` a section),
`df1` (`x1, x2, y1, y2`) or `df2` (`w1, w2`). Nothing checks that a filter is
stable.

`order=sample` passes each sample through every section. `order=section` runs
each section over the block, and falls back to `sample` when `x` and `y`
partly overlap. The results are equal. The default is `sample` up to 4
sections.

## Rounding

The default is strict: no reassociation and no removed terms. The C build may
fuse a multiply and an add, as it does for a hand written loop.

`relaxed` allows three changes to a FIR filter. Equal or opposite mirrored
literal taps share one multiply, and zero taps are dropped (straight line
kernels, up to 64 taps). `fft` becomes available. Results may differ in
rounding, and for NaN, infinity and signed zero. An `fft` filter spreads a
non-finite input over its whole transform.

## Limits

Mono only. No fixed point, no FFT as an operation of its own, no oscillators.
See `docs/project/dsp-lowering-inventory.md`, and
`docs/project/adding-a-dsp-operation.md` to add a form.
