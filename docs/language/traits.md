# Methods and traits

## Methods

`impl` gives a type its methods. `self` is the value, `&self` a pointer to it that the method can
write through. `Self` is the type.

```flow
struct Counter { n: i32 }

impl Counter {
    function new(start: i32) -> Self { return Counter { n: start } }
    function bump(&self) -> i32 {
        self.n = self.n + 1
        return self.n
    }
}

function main() -> i32 {
    let mut c: Counter = Counter.new(4)
    println(c.bump())
    return 0
}
```

A method without `self` is called on the type: `Counter.new(4)`. A call through a pointer, a
field, an index or another call works the same way as one on a variable. Enums can have methods
too.

An `impl` can have type parameters.

```flow
struct Pair<T> { a: T, b: T }

impl<T> Pair<T> {
    function of(a: T, b: T) -> Pair<T> { return Pair<T> { a: a, b: b } }
    function swapped(self) -> Pair<T> { return Pair<T> { a: self.b, b: self.a } }
}

function main() -> i32 {
    let p: Pair<i32> = Pair.of(1, 2).swapped()
    println(p.a)
    return 0
}
```

The type arguments of `Pair.of` come from its values, from the declared type of the variable it is
given to, or from the return type of the function. Anywhere else, write `Pair<i32>.of(1, 2)`.

Two impls of one type can have a method of the same name. A call that fits both is not resolved.

## Traits

A trait lists methods. `impl Trait for Type` provides them. A type parameter can ask for a trait,
and the function is compiled once for each type it is used with.

```flow
trait Shape {
    function area(self) -> f64
    function name(self) -> string
}

struct Square { side: f64 }
struct Circle { r: f64 }

impl Shape for Square {
    function area(self) -> f64 { return self.side * self.side }
    function name(self) -> string { return "square" }
}

impl Shape for Circle {
    function area(self) -> f64 { return 3.14 * self.r * self.r }
    function name(self) -> string { return "circle" }
}

function describe<T: Shape>(x: T) -> f64 {
    println(x.name())
    return x.area()
}

function largest(shapes: &[dyn Shape]) -> f64 {
    let mut best: f64 = 0.0
    for i in 0..shapes.len {
        let a: f64 = shapes[i].area()
        if a > best { best = a }
    }
    return best
}

function main() -> i32 {
    let s: Square = Square { side: 2.0 }
    let c: Circle = Circle { r: 1.0 }
    println(describe(s))
    let all: array<dyn Shape, 2> = [&s, &c]
    println(largest(all))
    return 0
}
```

## Values of any type with a trait

`dyn Shape` holds a value of any type that implements `Shape`. The type is chosen while the program
runs, so one array can mix them. A pointer becomes one where a `dyn Shape` is wanted: in an
argument, a field, a list, a return or a variable with that type. `&s as dyn Shape` makes one
anywhere else. It keeps the pointer: the value has to live as long as the `dyn` does, and a change
to it is seen through it.

A trait can be used as `dyn` when each method takes `self`, has no type parameters of its own and
does not name `Self`. Use `export trait` to make it available to the modules that import it.

`dyn Shape` is a struct with the pointer and one function for each method. It implements `Shape`,
so it can go where a `T: Shape` is asked for.
