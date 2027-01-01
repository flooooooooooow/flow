# x86-64 rows: deflate, inflate, JPEG, JSON and WebAssembly

Hosted GitHub runners, one run each. A hosted runner is a shared machine, so
the numbers are exploratory.

## Pairs (`pairs.txt`)

Actions run 53093117048 on Intel Xeon Platinum 8370C, 2027-01-01 05:22 to
05:26 UTC. Flow `30160ef1c413c22ae01f636b995bbf59476ebccf`, C backend
(`-c`) and MLIR with LLVM 22.1.8 (`-m`). Blood 0.0.28 from source
`c3b7430d145ebedb7248e0b92a86780d14c8c211`, `BLOOD_CPU=x86-64-v3`.
Drivers from blood-benchmarks `063b003`, except the image driver, which
does not build there with this Blood and comes from `3834e197aa3d716287d1f4e27a5f9e0a0bc3dbf5`.
Harness `tools/blood_compare/pair.flow` of the Flow commit above (the
`# harness` line names the temporary commit that carried it to the runner).

Inputs: the first 50,000,000 bytes of a tar of this repository's `lib`,
`compiler`, `docs`, `tests` and `examples` (SHA-256
`6d27d9a54deb394d956361236efbdded7faccdf8590619dce537de5846a1ead4`), and a
3840x2160 4:2:0 JPEG made by ImageMagick 6.9.12 (`plasma:fractal`, seed 7,
quality 85). At level 6 Blood writes 11,221,750 bytes and Flow 11,330,809.

## Old against new (`old-against-new.txt`)

The same run and machine. Old is Flow `d3492c555`, new is `30160ef1c`, whose
deflate and JPEG table code reads and writes spans. "hot" is the new tree
with the decode and match loops of deflate on spans as well. It was built
for this measurement only. Medians of ten alternating rounds, in ms. The
compressed bytes of all three agree at levels 1, 4, 6 and 9.

## WebAssembly (`wasm.md`)

Actions run 53090974696, 2027-01-01T04:53:02Z. Flow `fd8a756cc`, Blood 0.0.28 from source
`c3b7430d1`, Blood's `bench/wasm/run.mjs` under Node 22. The processor
was not recorded. The table's header calls Flow's column "rust" because it
takes Rust's place in that harness.
