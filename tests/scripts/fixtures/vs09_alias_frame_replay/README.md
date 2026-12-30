# Sequential overlapping pointer frames

This test-private VS-09 fixture uses the sequential forward-copy semantics
documented in [the noalias contract](../../../../docs/language/noalias.md).
The subject is compiled as a library and called through its exported C ABI
by a separately emitted Flow driver. The driver resets the ten signed
32-bit words for every combination of source offset 1–5, destination
offset 1–5 and count 0–4. Both pointer ranges stay within words 1–8.
The replay checks every word, including the two end canaries.

The independent model computes the result directly from the initial
array. For a destination starting to the right of the source at distance
`d`, each written offset `i` comes from initial source offset `i % d`.
For the other placements it comes from initial source offset `i`. Cells
outside the destination are unchanged. The separately compiled snapshot
alternate instead stages all reads before writing. It produces exactly 20
different rows and 35 different words, only in right-overlap cases. The
first witness is `dst=2 src=1 n=2 cell=3 expected=-52 observed=73`.

Run on Linux x86-64 with a C compiler:

```sh
FLOW_VS09_ALIAS_KEEP_EVIDENCE=1 ./flow test-scripts vs09_alias_frame_replay
```

In the printed evidence directory, `tools.txt` gives the checker,
Flow compiler and C compiler paths in that order. Invoke that checker as
`checker replay /absolute/evidence/clean /absolute/flowc /absolute/cc`.
The clean and snapshot lanes return 0 and 1, respectively. Invalid,
missing, stale or crossed artifacts return 2. The checker reruns the
exact O0 and O2 executables, requires agreement and checks their current
traces against the persisted bytes and the independent model.

Coverage is the fixed 125-row domain on the observed Linux x86-64
toolchain. The runner binds the subject, driver, emitted C, both
executables, model, checker, compilers and trace. The record is a
consistency check for a trusted fixture directory. Replay does not
recompile or authenticate translation. The toolchain, loader, process
capture, driver, checker and model remain trusted. The trace describes
final frames, with no general claim about transient accesses, arbitrary
pointer lifetimes or array bounds.
