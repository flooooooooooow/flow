# Functions

<!-- Retained fragment URLs for earlier editions. -->
<a id="basic-functions"></a>
<a id="early-return"></a>
<a id="calling-functions"></a>
<a id="local-mutation"></a>
<a id="struct-parameters-and-return-values"></a>
<a id="pointers"></a>
<a id="fixed-arrays"></a>
<a id="recursion"></a>
<a id="effects-in-function-signatures"></a>
<a id="generics"></a>
<a id="function-forms-not-yet-part-of-current-flow"></a>
<a id="see-also"></a>

Function declarations, parameters, and return types are defined in
[Function declaration](../LANGUAGE_SPEC.md#31-function-declaration).
Start with the [Functions chapter](../book/04-functions.md) for complete programs.

## Parameters and results

Each parameter pairs a name with a type. The type after `->` describes the result. Use `void` for a function that returns no value.

```flow
function clamp_low(value: i32, floor: i32) -> i32 {
    if value < floor { return floor }
    return value
}

function main() -> i32 {
    printf("%d\n", clamp_low(-3, 0))
    return 0
}
```

The call prints `0`. The first return exits the function when the input is below the floor. With `clamp_low(7, 0)`, execution reaches the second return and yields `7`.

## Array parameters

A [span](spans.md) carries a view of the caller's elements. Use `span<T>` to read the elements and `span<mut T>` when the function needs to write them.

```flow
function total(values: span<i32>) -> i32 {
    let mut result: i32 = 0
    for i in 0 to values.len {
        result += values[i]
    }
    return result
}

function main() -> i32 {
    let values: [i32; 3] = [2, 3, 5]
    printf("%d\n", total(values))
    return 0
}
```

The call prints `10`. The upper bound excludes `values.len`, so the last index read is 2. An empty span leaves the result at zero.

## Related rules

| Topic | Read |
|---|---|
| Calls, return values, and recursion | [Functions](../book/04-functions.md) |
| Early return | [Return statement](../LANGUAGE_SPEC.md#55-return-statement) |
| Mutable local state | [Variables](variables.md) |
| Structs and fixed arrays | [Records and arrays](../book/05-records-and-arrays.md) |
| Pointer and span parameters | [Memory and lifetimes](../book/10-memory-and-lifetimes.md) |
| Generic parameters | [Types and declarations](../book/08-types-and-declarations.md) |
| Effects in signatures | [Signature effect rows](../LANGUAGE_SPEC.md#631-signature-effect-rows) |
| Closures | [Lambdas and closures](../LANGUAGE_SPEC.md#44-lambdas--closures) |
| Restricted call graphs | [Safety profiles](safety-profiles.md) |

Practise with the [function exercises](../tutorials/functions.md).
