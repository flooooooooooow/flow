# FIR filters

`@fir` on a function with an empty body declares a streaming FIR filter. The
program states the filter. The compiler picks the storage and the loops.

```
@fir(0.25, 0.5, 0.25)
function smooth(z: ptr<f32>, x: ptr<f32>, y: ptr<f32>, n: i32) {}

@fir(taps=h, count=64)
function filter(h: ptr<f32>, z: ptr<f32>, x: ptr<f32>, y: ptr<f32>, n: i32) {}
```

## Meaning

For `T` taps and each `i` from 0 to `n`:

`y[i] = h[0]*x[i] + h[1]*x[i-1] + ... + h[T-1]*x[i-T+1]`

The products are added from `h[0]` upward. `x[-j]` is `z[j-1]`. After the call
`z[j]` holds `x[n-1-j]`, or the older entry when the block was shorter. Nothing
happens when `n <= 0`.

- `z` has `T-1` elements. Zeroing it resets the filter.
- Cutting a signal into blocks does not change the output.
- The last four parameters are the state, input, output and count. The first
  three are `ptr<f32>`, or all `ptr<f64>`. The count is `i32`.
- `z` must not overlap `x`, `y` or the taps. This is not checked.
- `x` and `y` may be the same buffer.
- Taps are float literals, or `taps=` an array or pointer with `count=`. Taps
  passed in a pointer may change between calls.
- At most 4096 taps. The delay line lives on the stack. Nothing is allocated
  and nothing locks.

## Forms

| Form | Storage and loop |
| --- | --- |
| `plain` | State shifted by one for every sample. The reference. |
| `ring` | Circular state, a wrap test for every tap. |
| `split` | Circular state read as two contiguous spans. |
| `mirror` | Doubled circular state read as one contiguous span. |
| `block` | Taps read `x` directly. Four outputs a step. No delay line. |

All forms add the same products in the same order. Their results are equal.

## Choice

The default is `block`. It moves and stores no state for each sample and keeps
four independent sums. It needs `y` apart from `x` and from pointer taps. This
is tested when the function runs. When they overlap, filters of up to 8 taps
run `plain` and longer ones run `mirror`.

Kernels of up to 16 taps are written as straight lines. Longer ones loop.

The choice depends only on the tap count and the options. It uses no timing
and no target information. `form=ring`, and the other names, force a form.
`form=plain` opts out. `FLOW_FIR_REMARKS=1` prints the choice and why.

## Rounding

The default is strict: no reassociation and no removed terms. The C build may
fuse a multiply and an add, as it does for a hand written loop.

`relaxed` allows two changes for literal taps in a straight line kernel (up to
64 taps): equal or opposite mirrored taps share one multiply, and zero taps are
dropped. Results may differ in rounding, and for NaN, infinity and signed zero.

## Limits

No FFT convolution, IIR, resampling, multichannel form or explicit vector
code. See `docs/project/dsp-lowering-inventory.md`.

## Adding a form

Forms live in `compiler/src/fir_lower.flow`. Add a constant, an emitter beside
`fir_emit_line`, its name in `fir_item`, its reason in `fir_remark`, and the
form to `tests/lang/test_fir_lower.flow`, which compares bits with the plain
loop.
