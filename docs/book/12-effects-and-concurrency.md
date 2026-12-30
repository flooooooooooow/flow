# 12. Effects and concurrency

An effect names an operation; a capability provides its implementation. Flow combines this with data-parallel loops and concurrency libraries rather than adding `async`/`await` keywords. Every `flow` block in this chapter is compiler-checked in CI.

## 12.1 Effect, capability, handler

```flow
effect Log {
    info(message: string) -> void,
    metric(name: string, value: i32) -> i32,
}

capability Console {
    effect Log,

    function info(message: string) -> void {
        printf("%s\n", message)
    },

    function metric(name: string, value: i32) -> i32 {
        printf("%s\n", name)
        return value
    },
}

function work() -> void with Log {
    Log.info("started")
    let count: i32 = Log.metric("items", 12)
}

function main() -> i32 {
    handle Log with Console {
        work()
    }
    return 0
}
```

The effect is the interface, the capability is one implementation, and `handle` installs it for a dynamic scope.

A capability may take parameters and hold state:

```flow
effect Tally {
    add(n: i32) -> void,
    sum() -> i32,
}

capability Counter(start: i32) {
    effect Tally,
    state total: i32 = start,

    function add(n: i32) -> void {
        self.total = self.total + n
    },

    function sum() -> i32 {
        return self.total
    },
}

function main() -> i32 {
    let mut seen: i32 = 0
    handle Tally with Counter(10) {
        Tally.add(5)
        seen = Tally.sum()
    }
    return seen - 15
}
```

Each `handle Tally with Counter(10)` starts with fresh state: the parameters take the arguments, then each `state` field takes its value, in order. The functions read and write both as `self.name`. When the body ends, by its last statement or by a `return`, the state that was there before the handle is back, so a nested install does not disturb the outer one.

A capability with state is installed with an argument list, `Lines()` when it has no parameters. A parameter or a state field is a number, a bool, a string or a pointer. The state belongs to the thread, like the handler. Inside the capability's module the state of the installed handler is also the static `Counter__total`, which is how `stdio_captured()` in `lib/stdlib/sys.flow` reads what `CaptureStdio()` kept. Import such a module whole, since the rewrite adds names beside the capability.

## 12.2 Effect rows

The `with` clause records effects a function may perform:

```flow
effect BookLog {
    info(message: string) -> void,
}

function process(name: string) -> void with BookLog {
    BookLog.info(name)
}
```

With strict effects enabled, callers must either install the effect or include it in their own row.

```bash
flow run examples/effects/effect_rows.flow
```

## 12.3 Swappable policy

The same effect can have multiple capabilities. Business logic continues to call the effect interface while the caller selects console, test, remote, simulated, threaded, or fiber-backed behavior. The complete patterns live in [Effects & capabilities](../effects-showcase.md).

## 12.4 Parallel loops

```flow
function square_all(input: ptr<i32>, output: ptr<i32>, n: i32) -> void {
    parallel for i in 0 to n {
        output[i] = input[i] * input[i]
    }
}
```

The C backend uses OpenMP when available and otherwise preserves a correct serial loop. Parallel bodies must avoid racing shared writes.

## 12.5 Channels and synchronization

`lib/stdlib/concurrent.flow` supplies pthread-backed channels, mutexes, condition variables, semaphores, one-time initialization, thread spawn/join, `WaitGroup`, and small `select` helpers. Because these examples depend on the imported library and native runtime, use the checked-in complete programs:

```bash
flow run examples/concurrency/channels.flow
flow run examples/concurrency/select.flow
```

## 12.6 Asynchronous effects

The async standard library exposes an `Async` effect with several handler implementations. A complete self-contained example is kept in the repository:

```bash
flow run examples/effects/async_effects.flow
```

Available policies include deterministic simulated execution, OS-thread execution, fibers, blocking I/O, and netpoll-backed I/O. The active handler changes policy without changing the operation that requests the effect.

Handlers themselves are tail-resumptive: a capability method returns to the
call site once. It cannot abort the `handle` block, retry the continuation,
or resume it more than once. See
[Effect Continuations](../language/effects-continuations.md).

## 12.7 Fiber and I/O semantics

`FiberAsync` can park work and keeps effect handlers fiber-local. A fiber that installs no handler of its own for an effect uses the handler of the thread that runs it, so an operation performed inside a fiber reaches the `handle` block around the code that started the fiber. Worker count is controlled through the runtime configuration. General arbitrary-stack delimited continuations are not claimed as complete; the runtime has continuation infrastructure but the supported async surface is the one exercised by repository tests and examples.

## 12.8 Races and determinism

Effects and channels do not make unrelated shared mutation safe. A `parallel for` should write disjoint storage or use explicit synchronization. ThreadSanitizer can be enabled where the platform toolchain supports it.

## 12.9 Task groups

Four blocks run tasks together and wait for all of them to finish.

| Block | Rule |
| --- | --- |
| `all { }` | Every task must succeed. The first failure cancels the rest. |
| `race { }` | The first task to finish decides. The rest are cancelled. |
| `race_ok { }` | The first success decides. Failures are ignored. |
| `scope(n) { }` | Nothing is cancelled. At most `n` tasks run at once. |

A task is a call of a function that returns a status: `TASK_OK`,
`TASK_FAILED` or `TASK_CANCELLED`. The call takes any arguments, as in
`all { fetch(site, 3), measure(text, &slot) }`. The block copies the locals
a task names when it starts, and takes an argument written `&place` first,
so a task can write its result into a local of the function that started
it. Each task runs on its own fiber.
`task_sleep(ms)` returns `false` when the group cancelled the task during the
sleep. A `defer` in the task still runs, and `task_pause(ms)` is the sleep
that cancellation does not cut short. The block returns a `GroupResult` once
every task has finished its cleanup.

```flow ignore="excerpt; tests/scripts/blood_examples.flow compiles and runs the file" from="examples/blood/concurrency.flow"
function close(m: i32) -> void with Trace {
    task_pause(close_ms(m))
    Trace.closed(m)
}

function fetch(m: i32) -> i32 with Network, Trace {
    Trace.started(m)
    defer close(m)
    let r: Reply = Network.reply(m)
    if !task_sleep(r.ms) {
        Trace.cancelled(m)
        return TASK_CANCELLED
    }
    if r.down {
        Trace.failed(m)
        return TASK_FAILED
    }
    return TASK_OK
}

function sync_all() -> GroupResult with Network, Trace {
    return all { fetch(EAST), fetch(EU), fetch(WEST), fetch(ASIA) }
}
```

The blocks are short for calls of `lib/stdlib/tasks.flow`, so the module
imports it: `import "stdlib/tasks.flow"`. `all { f(a), g(b) }` is
`group_join` over `group_add` over `group_new(GROUP_ALL, 0)`, and those
functions build a group whose size is known only when the program runs.
Tasks are separated by commas or line ends, and `fork` may stand before one.

A block also gives back what its tasks return. Write typed names in
parentheses and the tasks may return any type:

```flow
import "stdlib/tasks.flow"

struct Reading { site: i32, level: f64 }

function size_of(site: i32, ms: i64) -> i64 {
    let _slept: bool = task_sleep(ms)
    return (site as i64) * 100
}

function read_at(site: i32) -> Reading {
    let _slept: bool = task_sleep(1)
    return Reading { site: site, level: 2.5 }
}

function main() -> i32 {
    tasks_reset_clock()
    let (bytes: i64, r: Reading) = all { size_of(3, 5), read_at(7) }
    if bytes != 300 or r.site != 7 { return 1 }
    let (first: i64) = race { size_of(1, 9), size_of(2, 4) }
    if first != 200 { return 2 }
    return 0
}
```

Over `all` and `scope` there is one name for each task. Over `race` and
`race_ok` there is one name, and the task that finishes first fills it: a
task that was cancelled does not write. The name's type is checked against
what the task returns.

Time is virtual. `tasks_now_ms()` reads the clock, and a sleep advances it
without waiting, so a test of a timeout is exact and takes no real time.
Tasks that wake at the same instant run in the order they were added. A task
can run a group of its own, and cancelling the task cancels that group.

The four words are read as blocks only where an expression starts and a `{`
follows. `if all { }` still tests a variable named `all`.

## Exercises

Implement two capabilities for one effect, run the same async operation under different handlers, design a producer/consumer close protocol, and replace a racy parallel reduction with disjoint partial results.

Next: [Evolution, hybrid systems, dynamics, and fields](13-evolution-and-dynamics.md).

## Practice

Exercises: [effects basics](../tutorials/effects-basics.md), [concurrency](../tutorials/concurrency.md). See the [exercise map](../tutorials/README.md) for the full sequence.
