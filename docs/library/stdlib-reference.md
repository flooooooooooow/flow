# Standard library guides

These guides cover selected modules. Use the [standard library API](stdlib-api.md) to look up all generated signatures.

## Modules

1. [math.flow](#mathflow)
2. [string.flow](#stringflow)
3. [collections.flow](#collectionsflow)
4. [option.flow](#optionflow)
5. [result.flow](#resultflow)
6. [posix.flow](#posixflow)
7. [net.flow](#netflow)
8. [concurrent.flow](#concurrentflow)
9. [async.flow](#asyncflow)
10. [autodiff.flow](#autodiffflow)
11. [gif.flow](#gifflow)

---

## math.flow

Import individual functions from `std.math` to make the names available in your program. Many of the floating-point helpers take `f32` arguments. Check the [module signatures](stdlib-api.md#mathflow) when calling them from code that uses `f64`.

### Reduce a fraction

```flow
import std.math { gcd }

function main() -> i32 {
    let numerator: i32 = 18
    let denominator: i32 = 24
    let divisor: i32 = gcd(numerator, denominator)
    printf("%d/%d\n", numerator / divisor, denominator / divisor)
    return 0
}
```

The greatest common divisor is 6. Dividing both integers by 6 gives `3/4`.

### Arithmetic

| Function | Signature | Description |
|----------|-----------|-------------|
| `add` / `subtract` / `multiply` / `divide` | `(f32, f32) -> f32` | Basic ops |
| `power` | `(f32, f32) -> f32` | Integer-ish power via loop |
| `abs` / `fabs` | `(f32) -> f32` | Absolute value |

### Trig / exp / log / root

| Function | Signature | Description |
|----------|-----------|-------------|
| `sin` / `cos` / `tan` | `(f32) -> f32` | Trig (`sin`/`cos` are MLIR intrinsics / C-backed) |
| `sqrt` | `(f32) -> f32` | Square root |
| `log` | `(f32) -> f32` | Natural log (Newton) |
| `exp` | `(f32) -> f32` | e^x (Taylor) |

### Integer helpers

| Function | Signature | Description |
|----------|-----------|-------------|
| `fibonacci` | `(i32) -> i32` | Fibonacci |
| `gcd` / `lcm` | `(i32, i32) -> i32` | GCD / LCM |
| `is_prime` | `(i32) -> bool` | Primality |
| `factorial_big` | `(i32) -> i64` | Factorial |

### Constants

| Constant | Type | Description |
|----------|------|-------------|
| `PI` | `f32` | π |
| `E` | `f32` | Euler's number |
| `GOLDEN_RATIO` | `f32` | φ |

---

## string.flow

See [strings and text I/O](strings.md) for encoding and allocation rules. The [module signatures](stdlib-api.md#stringflow) list the parsing and formatting functions.

### Parse a number

```flow
import std.string { ParseF64, str_parse_f64 }

function main() -> i32 {
    let parsed: ParseF64 = str_parse_f64("2.5e1")
    if parsed.ok == false { return 1 }
    printf("%.1f\n", parsed.value)
    if str_parse_f64("25ms").ok { return 2 }
    return 0
}
```

The first input prints `25.0`. The second fails because `str_parse_f64` expects the entire input to represent a number. Check `ok` before using `value`. See the [parser tests](../../tests/lang/test_parse_float.flow) for more inputs.

### C String Functions

| Function | Signature | Description |
|----------|-----------|-------------|
| `strlen` | `(string) -> i32` | String length |
| `strcmp` | `(string, string) -> i32` | Compare strings |
| `strcpy` | `(ptr<i8>, string) -> ptr<i8>` | Copy string |
| `strcat` | `(ptr<i8>, string) -> ptr<i8>` | Concatenate |
| `strchr` | `(string, i32) -> ptr<i8>` | Find character |
| `strstr` | `(string, string) -> ptr<i8>` | Find substring |

### High-Level Functions

| Function | Signature | Description |
|----------|-----------|-------------|
| `str_equals` | `(string, string) -> bool` | Check equality |
| `str_less_than` | `(string, string) -> bool` | Lexicographic less |
| `str_len` | `(string) -> i32` | Get length |
| `str_is_empty` | `(string) -> bool` | Check if empty |

### Character Classification

| Function | Signature | Description |
|----------|-----------|-------------|
| `is_digit` | `(i32) -> bool` | Is 0-9 |
| `is_alpha` | `(i32) -> bool` | Is a-z or A-Z |
| `is_alnum` | `(i32) -> bool` | Is alphanumeric |
| `is_space` | `(i32) -> bool` | Is whitespace |
| `is_upper` | `(i32) -> bool` | Is uppercase |
| `is_lower` | `(i32) -> bool` | Is lowercase |
| `to_upper` | `(i32) -> i32` | Convert to uppercase |
| `to_lower` | `(i32) -> i32` | Convert to lowercase |

### Parsing and formatting

Integer and float parse stay on the caller's buffer: no per-character or
per-token heap. `ParseI64.ok` / `ParseF64.ok` is false on empty input, a
lone sign, trailing junk (full-string parse), or overflow. These are the cases
Python's `int()` / `float()` reject on ASCII, without wrapping. Encoding
rules live in [strings.md](strings.md).

| Function | Signature | Description |
|----------|-----------|-------------|
| `str_parse_i64` | `(string) -> ParseI64` | Parse a whole string like Python `int()` |
| `str_parse_i64_at` | `(string, i32) -> ParseI64` | Parse one token from a byte offset |
| `str_parse_i32` | `(string) -> ParseI64` | Same, then reject values outside i32 |
| `str_parse_f64` | `(string) -> ParseF64` | Parse a whole string like Python `float()` |
| `str_parse_f64_at` | `(string, i32) -> ParseF64` | Parse one float token from a byte offset |
| `str_format_i64` | `(ptr<u8>, i32, i64) -> i32` | Write decimal into a caller buffer |
| `str_line_end` / `str_line_next` | `(string, i32) -> i32` | Walk lines without allocating |
| `str_utf8_valid` / `str_utf8_next` | well-formed UTF-8 scan | Fail closed; no allocation |

Buffered file I/O lives in `io.flow`: `io_read_file` (bytes as stored),
`io_read_text` (UTF-8, `ok = false` on invalid sequences), `io_write_file`,
`io_write_bytes`, `io_read_into`. A missing file is `ok = false`, matching
Python `open()`.

---

## collections.flow

Data structures.

### Vector_i32

Dynamic array of integers.

```flow
struct Vector_i32 {
    data: ptr<i32>,
    len: i32,
    capacity: i32
}
```

| Function | Signature | Description |
|----------|-----------|-------------|
| `vector_i32_new` | `() -> Vector_i32` | Create empty vector |
| `vector_i32_len` | `(Vector_i32) -> i32` | Get length |
| `vector_i32_is_empty` | `(Vector_i32) -> bool` | Check if empty |

### Stack_i32

LIFO stack.

```flow
struct Stack_i32 {
    data: ptr<i32>,
    top: i32,
    capacity: i32
}
```

| Function | Signature | Description |
|----------|-----------|-------------|
| `stack_i32_new` | `(i32) -> Stack_i32` | Create with capacity |
| `stack_i32_is_empty` | `(Stack_i32) -> bool` | Check if empty |
| `stack_i32_is_full` | `(Stack_i32) -> bool` | Check if full |

### Queue_i32

FIFO queue.

```flow
struct Queue_i32 {
    data: ptr<i32>,
    front: i32,
    rear: i32,
    size: i32,
    capacity: i32
}
```

| Function | Signature | Description |
|----------|-----------|-------------|
| `queue_i32_new` | `(i32) -> Queue_i32` | Create with capacity |
| `queue_i32_is_empty` | `(Queue_i32) -> bool` | Check if empty |
| `queue_i32_is_full` | `(Queue_i32) -> bool` | Check if full |
| `queue_i32_len` | `(Queue_i32) -> i32` | Get size |

### HashMap_string_i32

Open-addressed `string -> i32` map with linear probing. Keys are **borrowed
immutable strings**: insert stores the pointer without copying bytes, so the
caller must keep every inserted key alive and unchanged until the map is
freed. Overwriting an equal key updates only the value and retains the
original stored key pointer. The table doubles before load factor 1/2.

```flow-pseudocode
struct HashMap_string_i32 {
    buckets: ptr<HashEntry_string_i32>,
    size: i32,
    capacity: i32
}
```

| Function | Signature | Description |
|----------|-----------|-------------|
| `hashmap_string_i32_new` | `(i32) -> HashMap_string_i32` | Create with capacity (minimum 8) |
| `hashmap_string_i32_len` | `(HashMap_string_i32) -> i32` | Occupied entries |
| `hashmap_string_i32_is_empty` | `(HashMap_string_i32) -> bool` | Check if empty |
| `hashmap_string_i32_contains` | `(HashMap_string_i32, string) -> bool` | Probe by string contents |
| `hashmap_string_i32_get` | `(HashMap_string_i32, string, i32) -> i32` | Lookup, or the default |
| `hashmap_string_i32_insert` | `(HashMap_string_i32, string, i32) -> HashMap_string_i32` | Insert/overwrite borrowed key; may grow |
| `hashmap_string_i32_free` | `(HashMap_string_i32) -> void` | Release buckets; does not free borrowed keys |
| `hash_string` | `(string) -> i32` | djb2 over the C-string bytes |

### HashMap_i64_i64

Open-addressed `i64 -> i64` map with linear probing. Insert doubles the table
before load factor 1/2 so lookup stays expected O(1).

| Function | Signature | Description |
|----------|-----------|-------------|
| `hashmap_i64_i64_new` | `(i32) -> HashMap_i64_i64` | Create with capacity (minimum 8) |
| `hashmap_i64_i64_len` | `(HashMap_i64_i64) -> i32` | Occupied entries |
| `hashmap_i64_i64_contains` | `(HashMap_i64_i64, i64) -> bool` | Probe for a key |
| `hashmap_i64_i64_get` | `(HashMap_i64_i64, i64, i64) -> i64` | Lookup, or the default |
| `hashmap_i64_i64_insert` | `(HashMap_i64_i64, i64, i64) -> HashMap_i64_i64` | Insert or overwrite; may grow |
| `hashmap_i64_i64_free` | `(HashMap_i64_i64) -> void` | Release the three buffers |
| `hash_i64` | `(i64) -> i32` | fmix-style 32-bit mix |

### Set_i32

Set of unique integers.

| Function | Signature | Description |
|----------|-----------|-------------|
| `set_i32_new` | `(i32) -> Set_i32` | Create with capacity |
| `set_i32_len` | `(Set_i32) -> i32` | Get size |
| `set_i32_is_empty` | `(Set_i32) -> bool` | Check if empty |

### LinkedList_i32

Doubly-linked list.

| Function | Signature | Description |
|----------|-----------|-------------|
| `linkedlist_i32_new` | `() -> LinkedList_i32` | Create empty list |
| `linkedlist_i32_len` | `(LinkedList_i32) -> i32` | Get length |
| `linkedlist_i32_is_empty` | `(LinkedList_i32) -> bool` | Check if empty |

### PriorityQueue_i32

Min-heap priority queue.

| Function | Signature | Description |
|----------|-----------|-------------|
| `pq_i32_new` | `(i32) -> PriorityQueue_i32` | Create with capacity |
| `pq_i32_is_empty` | `(PriorityQueue_i32) -> bool` | Check if empty |
| `pq_i32_len` | `(PriorityQueue_i32) -> i32` | Get size |

### Pair and Triple

```flow
struct Pair_i32_i32 { first: i32, second: i32 }
struct Triple_i32_i32_i32 { first: i32, second: i32, third: i32 }
```

| Function | Signature | Description |
|----------|-----------|-------------|
| `pair_i32_i32_new` | `(i32, i32) -> Pair_i32_i32` | Create pair |
| `triple_new` | `(i32, i32, i32) -> Triple_i32_i32_i32` | Create triple |

---

## option.flow

Optional values.

### Option_i32

```flow
struct Option_i32 {
    has_value: bool,
    value: i32
}
```

| Function | Signature | Description |
|----------|-----------|-------------|
| `some_i32` | `(i32) -> Option_i32` | Create Some |
| `none_i32` | `() -> Option_i32` | Create None |
| `is_some_i32` | `(Option_i32) -> bool` | Check if Some |
| `is_none_i32` | `(Option_i32) -> bool` | Check if None |
| `unwrap_i32` | `(Option_i32) -> i32` | Get value (panics if None) |
| `unwrap_or_i32` | `(Option_i32, i32) -> i32` | Get value or default |

Also available: `Option_f32`, `Option_f64`, `Option_bool`

---

## result.flow

Error handling.

### Result_i32_string

```flow
struct Result_i32_string {
    is_ok: bool,
    value: i32,
    error: string
}
```

| Function | Signature | Description |
|----------|-----------|-------------|
| `ok_i32_string` | `(i32) -> Result_i32_string` | Create Ok |
| `err_i32_string` | `(string) -> Result_i32_string` | Create Err |
| `is_ok_i32_string` | `(Result_i32_string) -> bool` | Check if Ok |
| `is_err_i32_string` | `(Result_i32_string) -> bool` | Check if Err |
| `unwrap_i32_string` | `(Result_i32_string) -> i32` | Get value |
| `unwrap_err_i32_string` | `(Result_i32_string) -> string` | Get error |

Also available: `Result_f32_string`, `Result_f64_string`

---

## posix.flow

POSIX system calls.

### File Operations

| Function | Signature | Description |
|----------|-----------|-------------|
| `open` | `(string, i32, i32) -> i32` | Open file |
| `close` | `(i32) -> i32` | Close file |
| `read` | `(i32, ptr<i8>, i32) -> i32` | Read from file |
| `write` | `(i32, ptr<i8>, i32) -> i32` | Write to file |
| `lseek` | `(i32, i64, i32) -> i64` | Seek in file |

### Constants

`O_RDONLY`, `O_WRONLY`, `O_RDWR`, `O_CREAT`, `O_TRUNC`, `O_APPEND`,
`SEEK_SET`, `SEEK_CUR` and `SEEK_END` arrive with the import. They are read
from the system headers rather than written out here, because the values
differ: `O_CREAT` is `0x200` on macOS and `0x40` on Linux, so any number in
this table would be wrong on one of them.

```flow
import "stdlib/posix.flow"

function main() -> i32 {
    let fd: i32 = open("/dev/null", O_RDONLY, 0)
    if fd >= 0 {
        lseek(fd, 0 as i64, SEEK_END)
        close(fd)
    }
    return 0
}
```

### Process Management

| Function | Signature | Description |
|----------|-----------|-------------|
| `fork` | `() -> i32` | Fork process |
| `getpid` | `() -> i32` | Get process ID |
| `getppid` | `() -> i32` | Get parent PID |
| `exit` | `(i32) -> void` | Exit process |
| `kill` | `(i32, i32) -> i32` | Send signal |

### Environment

| Function | Signature | Description |
|----------|-----------|-------------|
| `getenv` | `(string) -> string` | Get env var |
| `setenv` | `(string, string, i32) -> i32` | Set env var |

### Directory Operations

| Function | Signature | Description |
|----------|-----------|-------------|
| `mkdir` | `(string, i32) -> i32` | Create directory |
| `rmdir` | `(string) -> i32` | Remove directory |
| `chdir` | `(string) -> i32` | Change directory |
| `unlink` | `(string) -> i32` | Delete file |

---

## net.flow

Networking.

### TCP

```flow-pseudocode
struct TcpListener { socket: Socket, port: i32 }
struct TcpStream { socket: Socket, connected: bool }
```

| Function | Signature | Description |
|----------|-----------|-------------|
| `tcp_listener_new` | `(i32) -> TcpListener` | Create listener |
| `tcp_stream_new` | `() -> TcpStream` | Create stream |
| `tcp_stream_is_connected` | `(TcpStream) -> bool` | Check connected |

### UDP

```flow-pseudocode
struct UdpSocket { socket: Socket, bound: bool }
```

| Function | Signature | Description |
|----------|-----------|-------------|
| `udp_socket_new` | `() -> UdpSocket` | Create socket |

### HTTP

See [HTTP](http.md).

### Constants

```flow
const AF_INET: i32 = 2
const AF_INET6: i32 = 10
const SOCK_STREAM: i32 = 1
const SOCK_DGRAM: i32 = 2
```

---

## concurrent.flow

POSIX-style concurrency primitives (`lib/stdlib/concurrent.flow`). See
[concurrency-vs-go.md](../language/concurrency-vs-go.md).

### Thread

```flow
struct Thread { id: i64, running: bool }
```

| Function | Description |
|----------|-------------|
| `thread_new` / `thread_spawn` / `thread_join` / `thread_is_running` | OS threads via `flow_thread_*` |

### Mutex / CondVar / RwLock

| Function | Description |
|----------|-------------|
| `mutex_new` / `bind` / `lock` / `unlock` / `trylock` / `destroy` | pthread mutex |
| `condvar_new` / `bind` / `wait` / `signal` / `broadcast` / `destroy` | condition variable |
| `rwlock_new` / `bind` / `rdlock` / `wrlock` / `unlock` / `destroy` | reader/writer lock |

### Channel_i32

Go-style buffered channel (pthread mutex + condvars). Fiber channels used by
benches live in `runtime/flow_fiber.c` and are **not** exported here.

| Function | Description |
|----------|-------------|
| `channel_i32_new` / `bind` | Create / lazy-bind |
| `channel_i32_send` / `try_send` / `recv` / `try_recv` | Blocking / non-blocking |
| `channel_i32_close` / `destroy` | Close / free buffer |
| `channel_i32_len` / `is_empty` / `is_full` / `is_closed` | Queries |
| `channel_i32_select2_try` / `channel_i32_select2` | Two-way select (0/1/-1) |

### Atomics

```flow
struct AtomicI32 { value: i32 }
struct AtomicI64 { value: i64 }
struct AtomicBool { value: bool }
```

| Function | Description |
|----------|-------------|
| `atomic_i32_new` / `load` / `store` (+ i64 / bool) | Create + ordered access |
| `MEMORY_ORDER_RELAXED` … `MEMORY_ORDER_SEQ_CST` | Order constants |

### Synchronization

| Function | Description |
|----------|-------------|
| `waitgroup_add` / `done` / `wait` / `count` | Go-style WaitGroup (condvar wait) |
| `once_new` / `bind` / `once_call_begin` / `once_call_end` / `once_is_done` | Run-once init |
| `spinlock_new` / `lock` / `unlock` / `is_locked` | Busy-wait lock |
| `semaphore_new` / `bind` / `wait` / `post` / `count` | Blocking semaphore |

---

## async.flow

Algebraic-effect async surface (`lib/stdlib/async.flow`). Full honesty notes:
[async-effects.md](../language/async-effects.md).

### Effects

| Effect | Ops |
|--------|-----|
| `Async` | `delay(ms)`, `spawn(task_id)`, `join(task_id) -> i32` |
| `AsyncIO` | `poll_read` / `poll_write` / `sleep_ms` |
| `TcpEffect` + `BlockingTcp` | `connect` / `send` / `recv` via `runtime/flow_tcp.c` |

### Capabilities

| Capability | Backend |
|------------|---------|
| `SimulatedAsync` | Deterministic sync stand-in (`join` → `id * 10`) |
| `ThreadedAsync` | OS threads (`runtime/flow_concurrency.c`) |
| `FiberAsync` | M:N cooperative fibers (`runtime/flow_fiber.c` + asm fctx) |
| `BlockingAsyncIO` | `usleep`; poll stubs return ready |
| `NetpollAsyncIO` | Real kqueue (Darwin) / epoll (Linux) |

### Helpers

| Function | Description |
|----------|-------------|
| `async_delay` / `async_spawn` / `async_join` | Thin `Async.*` wrappers, declared `with Async` |
| `async_sleep_ms` / `async_poll_read` | Thin `AsyncIO.*` wrappers, declared `with AsyncIO` |
| `async_set_maxprocs(n)` / `async_maxprocs()` | Fiber worker count (`FLOW_MAXPROCS`; `< 1` clamps to 1) |

---

## autodiff.flow

Automatic differentiation library (`lib/stdlib/autodiff.flow`).
**Library AD rather than a compiler pass.** See [autodiff.md](autodiff.md).

### Dual Numbers

```flow
struct Dual { val: f32, grad: f32 }
```

| Function | Signature | Description |
|----------|-----------|-------------|
| `dual_var` | `(f32) -> Dual` | Variable (grad = 1) |
| `dual_const` / `d` | `(f32) -> Dual` | Constant (grad = 0) |
| `dx` | `(f32) -> Dual` | Alias of `dual_var` |
| `dual_add` / `sub` / `mul` / `div` | `(Dual, Dual) -> Dual` | Arithmetic |
| `dual_pow` / `dual_sq` / `dual_sqrt` | | Powers / roots |
| `dual_sin` / `cos` / `tan` / `exp` / `log` | `(Dual) -> Dual` | Elementary |
| `dual_relu` / `dual_sigmoid` / `dual_tanh` | `(Dual) -> Dual` | Activations |
| `dual_val` / `dual_grad` | `(Dual) -> f32` | Accessors |

Overloaded `add` / `sub` / `mul` / `neg` and helpers (`sigmoid`, `ln`, …)
are also exported. See the source for the full list. GPU elementwise
backward kernels: `lib/stdlib/gpu_gradients.flow`.

---

## gif.flow

GIF89a animated encoder in pure Flow (`lib/stdlib/gif.flow`). Fixed
256-entry palette (6x7x6 RGB cube plus 4 grays), GIF-variant LZW
compression, NETSCAPE2.0 infinite loop. State lives in module statics, so
one file can be open at a time. See spec section 10.7.

| Function | Signature | Description |
|----------|-----------|-------------|
| `gif_begin` | `(string, i32, i32, i32) -> i32` | Open path, write header + palette + loop extension; delay in centiseconds |
| `gif_add_frame_rgb` | `(ptr<u8>, i32, i32) -> i32` | Add one RGB24 row-major frame (dims must match `gif_begin`) |
| `gif_end` | `() -> i32` | Write trailer, close file |
| `gif_map_rgb` | `(i32, i32, i32) -> i32` | Nearest palette index for a 24-bit color |
| `gif_begin_palette` | `(string, i32, i32, ptr<u8>, i32) -> i32` | Open path with your own palette of 1..256 RGB triples; LZW code size follows the palette size |
| `gif_add_frame_indexed` | `(ptr<u8>, i32, i32, i32, i32, i32, i32, i32, i32, i32) -> i32` | Add a frame of palette indices: canvas w, h; stored rectangle x, y, w, h; delay (cs); disposal; transparent index or -1 |

All functions return 0 on success. Example: `examples/graphics/gif_writer.flow`.
`scripts/tools/lib/gifclip.flow` uses the indexed calls to turn recorded
frames into a GIF (median-cut palette, optional Floyd-Steinberg dither).
