# Paired x86-64 runs, every Flow program checked

GitHub Actions run 53059670553, started by hand on branch `perf/blood-spans`,
Flow commit 5c0188600. Blood 0.0.28 from source c3b7430d1, benchmarks 063b003.
`machine.txt` has the processor and the tool versions. Each `.csv` has the raw
pairs, and its last line has the medians, the ratio of Flow's time to Blood's
and the 95% interval.

The Flow programs read their input through spans, so an access outside the
input stops the program. In `2026-12-31-x86-a` and `2026-12-31-x86-b` they
read through raw pointers, which are not checked.

The Flow JSON walk program has changed since this run. It now hashes with the
same byte loop as Blood and decodes escaped strings into a buffer first. The
`json-walk` files predate that change and need a new run.
