# What are `std.list` and `std.map`? (#2517)

**Status:** open

**Context:** the issue asks for both. `std.collections` has containers for fixed
element types, among them a string map with open addressing. None is generic.

**Options:**
1. New generic `List<T>` and `Map<V>`, with string keys, in their own modules.
   `std.collections` stays as it is.
2. Make the containers of `std.collections` generic. Programs that name them
   would change.

**Recommendation:** option 1.

`get`, `set` and `pop` stop the program outside the list. `Map.get` takes the
value to give for a missing key. The map does not copy its keys.
