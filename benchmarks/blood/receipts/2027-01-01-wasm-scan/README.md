# WebAssembly rows after the CSV scan, four-lane BLAKE3 and unrolled SHA-256

One run on a hosted GitHub runner, Actions run 53096664053, 2027-01-01
05:51 to 05:53 UTC, Intel Xeon 6975P-C, 4 processors, clang 22.1.8, Node
22.23.5. A hosted runner is a shared machine, so the numbers are exploratory.

## Commits

- Flow, compiler and module: `9ec7968d99d9fe224521dd27a1a2a604b6d93176`.
  The run was made from a temporary commit on top of it,
  `cafcc2d57aa27d54e444fa6f2a7cb47c6f5fbbcf`, which adds only the runner
  script and is the one `wasm.md` was printed under. `compiler/src` is the
  one of `4597eb47d`.
- Old Flow: `4597eb47d`, built on the same machine by the same compiler.
- Blood 0.0.28, source `c3b7430d145ebedb7248e0b92a86780d14c8c211`.
- Harness: Blood's `bench/wasm/run.mjs` of that source, as changed by the
  `wasm` job of `.github/workflows/blood-comparison.yml` at the Flow commit.

## Against Blood (`wasm.md`)

Five warmups and 21 samples in alternating order. The table's header calls
Flow's column "rust" because it takes Rust's place in that harness.

Flow is slower on CSV parse (2.00x Blood's time), BLAKE3 (1.45x), SHA-256
(1.24x) and the literal search (4.61x). It is faster on CSV count (0.54x)
and JSON lines (0.95x). The module is 88,594 bytes, 32,692 after gzip. Blood's
is 194,919 and 67,115. The earlier receipt had Flow at 30,934 and 10,748,
before this change and without the literal search.

The literal search row is not algorithm parity. Blood runs a v128 Teddy
prefilter. Flow tests two bytes in a table and walks a trie.

## Old against new (`old-against-new.txt`)

Both modules in one process, twelve alternating rounds, median time in ms for
the stated number of iterations. The block was run twice. Both were linked
with the stubs as LLVM IR, which the old workflow did not do.

Across runners the gain differs. A first run, before the CSV reader kept its
block mask, gave CSV parse 55.75 against 53.64 and SHA-256 67.37 against
44.04.
