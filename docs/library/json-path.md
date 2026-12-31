# JSONPath

`std.json_path` finds values in JSON text with a query in the language of
RFC 9535.

```flow
import std.json_path { JsonMatches, json_path, json_match, json_matches_free }

function main() -> i32 {
    let text: string = "{\"book\": [{\"title\": \"Rings\", \"price\": 23}, {\"title\": \"Honour\", \"price\": 9}]}"
    let mut m: JsonMatches = json_path(text, "$.book[?@.price < 10].title")
    for i in 0..m.count {
        println(json_match(&m, i))
    }
    json_matches_free(&m)
    return 0
}
```

This prints `"Honour"`, with the quotes, because a match is a piece of the
text. `m.at[i]` and `m.len[i]` say where it is. The query builds no tree, so
the text has to stay where it is while the matches are used.
`json_path_bytes` takes a pointer and a length.

| Query | Finds |
|---|---|
| `$.a.b`, `$['a']['b']` | a member by name |
| `$.a[0]`, `$.a[-1]` | an item from the front or from the end |
| `$.a[1:5:2]`, `$.a[::-1]` | a slice: start, end, step |
| `$.a[*]`, `$.a.*` | every child |
| `$.a[0, 3, 'x']` | several of these at once |
| `$..price` | the member at any depth |
| `$.a[?@.b]` | the children that have a `b` |
| `$.a[?@.b == 'x' && @.c > 3]` | the children for which this holds |

A filter has `==`, `!=`, `<`, `<=`, `>`, `>=`, `&&`, `||`, `!` and brackets.
`@` is the child and `$` the whole text. Objects and arrays can be compared
with `==`. `length(@.b)`, `count(@.*)` and `value(@..b)` work as in the RFC.

A query with a mistake gives no matches: `m.error` says what is wrong and
`m.error_at` where. Text that is not JSON is an error too, with `error_at`
at -1. A query that finds nothing is no error.

`match` and `search`, the two functions with regular expressions, are refused
with an error.
