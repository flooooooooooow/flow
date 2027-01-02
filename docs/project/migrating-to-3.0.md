# Moving a program from Flow 2.1 to 3.0

Build with 3.0 and fix what it reports. Then check the two changes that no message reports:
`${...}` in strings and unsigned arithmetic.

## Type errors stop the build

`flow run`, `flow compile`, `flow build` and project tests used to warn and go on. Fix the error. To
keep the old behaviour while you work, use `--lenient`, set `FLOWC_LENIENT=1`, or put
`# flow:lenient - reason` in the first five lines of the file.

## Underscore paths are errors

| 2.1 | 3.0 |
|---|---|
| `Color_Red` | `Color.Red` |
| `Point_new(1, 2)` | `Point.new(1, 2)` |
| `first_i32(xs)` | `first<i32>(xs)` |
| `Sq_Shape_area(s)` | `Shape.area(s)` |

`flow tool path_migrate --write --dir DIR` rewrites the first. Add `--functions` for the second.
Both change only the files that git tracks. A function declared in `extern` keeps its C name.

## `${...}` in a string is evaluated

No message reports this. Search your sources for `${`. Write `$${` where you want the text itself.

```flow
let x: i32 = 5
println("${x}")     # 2.1 printed ${x}. 3.0 prints 5.
println("$${x}")    # prints ${x}
```

Text that is not an expression, such as `${TMPDIR:-/tmp}`, stays as written.

## Unsigned arithmetic wraps in its own type

No message reports this. A `u8` or `u16` result is now cut to its type before it is compared,
shifted right, divided, printed, returned or passed on.

| Code, with `a: u8 = 200` and `b: u8 = 100` | 3.0 |
|---|---|
| `a + b > 250` | false |
| `(hi << 8) \| lo` on two `u8` values | gives `lo`. Write `(hi as u32) << 8`. |

The MLIR backend also changes the same operations on `u32` and `u64`, to match C.

## Other new errors

- A function that can end without a `return`.
- A `match` arm that names a variant the enum does not have.
- An array literal with elements of different types.
- A read after `free`, or a second `free`, in straight line code.
- Two streams whose type numbers differ, such as `Stream<f32, 44100>` and `Stream<f32, 48000>`.

## Command exit codes

An unknown command exits 2. `flow add`, `install`, `info` and the project commands exit 1 when they
fail.
