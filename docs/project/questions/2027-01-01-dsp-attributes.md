# May `@fir` and `@biquad` be Flow syntax? (#1993)

**Status:** decided

**Context:** #1993 asks for a way to write a filter as mathematics and let the
compiler pick the storage. New syntax needs a recorded decision.

**Options:**
1. Attributes `@fir(...)` and `@biquad(...)` on a function, expanded to Flow
   before parsing. Programs without them are unchanged.
2. A library of hand written kernels. The compiler chooses nothing.

**Recommendation:** option 1. It is what the issue's definition of done asks for.

**Answer (2027-01-01):** approved. Option 1.
