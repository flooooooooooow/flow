# Lists, maps, options and results

These types hold values of any type. The compiler makes one version of each for the types you use,
so there is no boxing and no cost at run time for being generic.

## List

`List<T>` is an array that grows.

```flow
import std.list { List }

struct Task { name: string, minutes: i32 }

function main() -> i32 {
    let mut tasks: List<Task> = List.new()
    defer tasks.free()
    tasks.push(Task { name: "write", minutes: 40 })
    tasks.push(Task { name: "test", minutes: 25 })
    tasks.sort(|a: Task, b: Task| -> bool { return a.minutes < b.minutes })
    for t in tasks.items() { println(t.name, t.minutes) }
    let total = tasks.fold(0, |sum: i32, t: Task| -> i32 { return sum + t.minutes })
    println(total)
    return 0
}
```

| Method | What it does |
|---|---|
| `List.new()`, `List.of(items)` | An empty list, or one with the items of an array or a span |
| `push(x)`, `extend(items)`, `insert(i, x)` | Add items |
| `pop()`, `remove(i)`, `clear()` | Take items out |
| `at(i)`, `set(i, x)`, `ref(i)` | Read, write or point at an item. The program stops when `i` is outside the list |
| `get(i)`, `first()`, `last()` | An `Option` with the item |
| `items()` | The items as a span. A function that takes `&[T]` can be given the list itself |
| `items_mut()` | The same span, to change the items in place or sort them |
| `map(f)`, `filter(f)` | A new list |
| `fold(start, f)`, `index_where(f)` | One value |
| `sort(before)`, `reverse()` | Change the order in place. Equal items keep theirs |
| `reserve(n)`, `is_empty()`, `free()` | Memory |

`xs.len` is the number of items. A list can be used as an array is:

```flow
import std.list { List }

function main() -> i32 {
    using xs = List.of([5, 6, 7])
    xs[1] = 60
    xs[2] += 1
    for i, x in xs { println(i, x) }
    println(xs[0], len(xs))
    return 0
}
```

`xs[i]` is the item itself, checked as `at` is. `for x in` works on any type that has a method
`items()` which gives a span, so a `Map` can be walked too. Your own type gets `xs[i]` as well when
it has `at(i)`.

## Map and Set

`Map<K, V>` finds a value by its key. Items stay in the order they were added.

```flow
import std.map { Map, Set }

function main() -> i32 {
    let words: array<string, 4> = ["one", "two", "one", "three"]
    let mut count: Map<string, i32> = Map.new()
    defer count.free()
    for w in words { count.set(w, count.get(w).value_or(0) + 1) }
    for e in count.items() { println(e.key, e.value) }

    let mut seen: Set<i32> = Set.new()
    defer seen.free()
    println(seen.add(7), seen.add(7), seen.has(7))
    return 0
}
```

| Method | What it does |
|---|---|
| `set(key, value)` | Add the key, or give it a new value |
| `get(key)`, `has(key)` | An `Option` with the value, or whether it is there |
| `ref(key)` | A pointer to the value, or `null` |
| `remove(key)` | Take it out. The last item moves into the gap |
| `items()` | The items as a span, each with `key` and `value` |
| `clear()`, `reserve(n)`, `is_empty()`, `free()` | Memory |

Strings, integers and bools are keys. `impl Key for T` makes another type one.

```flow
import std.map { Map, Key, key_mix }

struct Point { x: i32, y: i32 }

impl Key for Point {
    function hash(self) -> u64 { return key_mix(((self.x as u64) << 32) ^ (self.y as u64)) }
    function same(self, other: Point) -> bool { return self.x == other.x and self.y == other.y }
}

function main() -> i32 {
    let mut names: Map<Point, string> = Map.new()
    defer names.free()
    names.set(Point { x: 1, y: 2 }, "home")
    println(names.get(Point { x: 1, y: 2 }).value_or("nowhere"))
    return 0
}
```

A map keeps a string key as the pointer it was given. The text has to stay the same for as long as
the map uses it.

## Option and Result

`Option<T>` is `Option.Some(value)` or `Option.None`. `Result<T, E>` is `Result.Ok(value)` or
`Result.Err(error)`. `match` takes them apart, and `?` returns early with the error.

```flow
import std.result { Result }

function parse_digit(c: u8) -> Result<i32, string> {
    if c < 48 or c > 57 { return Result.Err("expected a digit") }
    return Result.Ok((c - 48) as i32)
}

function parse_pair(text: string) -> Result<i32, string> {
    let tens: i32 = parse_digit(text[0])?
    let ones: i32 = parse_digit(text[1])?
    return Result.Ok(tens * 10 + ones)
}

function main() -> i32 {
    match parse_pair("42") {
        Result.Ok(n) => println(n)
        Result.Err(why) => println(why)
    }
    println(parse_pair("4x").err().value_or("fine"))
    return 0
}
```

Both have `value_or(other)`, `must(message)`, which stops the program when there is no value, and
`map(f)`. An `Option` has `is_some()` and `is_none()`. A `Result` has `is_ok()`, `is_err()`, `ok()`
and `err()`.

## Strings

`std.strings` cuts, searches and joins text. Positions count bytes.

```flow
import std.strings { Text, join, split, trim }

function main() -> i32 {
    using parts = split("red, green, blue", ",")
    using out = Text.new()
    for i, part in parts.items() {
        out.add_int(i as i64)
        out.add(trim(part))
    }
    println(out.view())             # 0red1green2blue
    println(join(parts, ";"))
    return 0
}
```

The functions are `length`, `byte_at`, `slice`, `find`, `find_from`, `contains`, `starts_with`,
`ends_with`, `trim`, `upper`, `lower`, `same_word`, `compare`, `split`, `lines`, `join`, `replace`,
`repeat`, `pad_left`, `pad_right`, `is_space`, `is_digit` and `is_letter`.

`to_int` and `to_float` read a number. The answer is an `Option`, `None` when the text is anything
else:

```flow
import std.strings { to_int }
import std.option { Option }

function main() -> i32 {
    match to_int(" 42 ") {
        Option.Some(n) => println(n + 1)        # 43
        Option.None => println("not a number")
    }
    println(to_int("4x").value_or(0))           # 0
    return 0
}
```

`Text` builds a string piece by piece: `add`, `add_byte`, `add_int`, `add_float`, `fill`, `clear`.
`view()` reads the text until the next change. `copy()` makes a string of its own. `free()` gives the
memory back, or `using` does it.

## Copies and memory

A `List` or a `Map` holds a pointer to its items. A copy points to the same ones until one of the two
grows. Pass `&xs` to a function that changes the collection, and call `free` once. `using xs = List.new()` does
that when the block ends. See [Who frees a value](memory.md#who-frees-a-value).
