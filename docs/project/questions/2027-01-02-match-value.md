# Where may a `match` give a value? (#2517)

**Status:** open

**Context:** `match` is now the value of a `return`, of a `let` with a type and
of an assignment to a name. It is rewritten to a statement in the parser, so
both backends take it. A `let` given a match can be assigned again, because the
match assigns it.

**Options:**
1. Keep these three places.
2. Also allow a match inside a larger expression and a `let` with no type. Both
   need the type of the arms before the program is parsed.

**Recommendation:** option 1 until a program needs more.
