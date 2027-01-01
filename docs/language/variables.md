# Variables

<!-- Retained fragment URLs for earlier editions. -->
<a id="immutable-variables"></a>
<a id="mutable-variables"></a>
<a id="struct-field-assignment"></a>
<a id="array-elements"></a>
<a id="constants"></a>
<a id="scope"></a>

`let` introduces an immutable binding. Use `let mut` for a binding that will
be reassigned. The declaration rules are maintained in
[Variable declaration](../LANGUAGE_SPEC.md#32-variable-declaration).

## Choose a declaration

| Form | Use |
|---|---|
| `let size = 4` | The compiler infers the local type from the initializer. |
| `let size: i32 = 4` | The annotation fixes the type. |
| `let mut size: i32 = 4` | The function can assign a new value to the binding. |
| `const LIMIT: i32 = 4` | The declaration names a constant. |

## Reassignment

```flow
function main() -> i32 {
    let limit: i32 = 4
    let mut total: i32 = 0
    for i in 0 to limit {
        total += i
    }
    printf("%d\n", total)
    return 0
}
```

The loop adds 0 through 3 and prints `6`. Only `total` changes. Removing `mut` from its declaration makes the assignment invalid.

## Module storage

At module scope, use `const` for a constant. A top-level `let mut` requires a type and a constant initializer. See [module statics](../LANGUAGE_SPEC.md#331-module-statics) for the supported types and backend restrictions.

## Related rules

| Task | Read |
|---|---|
| Learn bindings and mutation | [Values and types](../book/02-values-and-types.md) |
| Declare a constant with `const` | [Constant declaration](../LANGUAGE_SPEC.md#33-constant-declaration) |
| Declare module storage | [Module statics](../LANGUAGE_SPEC.md#331-module-statics) |
| Change struct fields or array elements | [Records and arrays](../book/05-records-and-arrays.md) |
| Understand copies and moves | [Value semantics](value-semantics.md) |
| Work with borrowed storage | [Spans](spans.md) and [lifetime domains](lifetime-domains.md) |

For complete programs, follow the book chapters above. For a short syntax
reminder, use the [language card](../book/appendix-a-language-card.md).
