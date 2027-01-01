# WebAssembly rows, 2027-01-01

Flow `95a25b466` (run as the temporary commit `57dc32de`, the same tree plus
the probe files) against Blood 0.0.28, source `c3b7430d`. The harness is
Blood's `bench/wasm/run.mjs` at that commit, edited by the `wasm` job of
`.github/workflows/blood-comparison.yml` as committed. 2027-01-01 08:20:50 UTC,
Linux, AMD EPYC 9V45, 4 CPUs, clang 22.1.8, node 22.23.5. One run. The full
table is in `wasm.md`.

Flow time over Blood time, medians: csv_parse 1.60, csv_count 0.62,
json_ndjson 0.87, blake3 1.22, sha256 1.09, regex_teddy 0.69 (the two use
different algorithms). Blood is faster on csv_parse, blake3 and sha256.

## Before and after, same machine

Flow `546441bb` against the same tree with `std.byte_dfa`, `std.csv`,
`std.blake3`, `lib/runtime/crypto.flow` and `wasm_duel.flow` from `4d497d0c5`.
AMD EPYC 9V74, 08:03 UTC, medians of 12 alternating samples.

| row | before ms | after ms |
|---|---:|---:|
| csv_parse, 64 iterations | 83.95 | 68.16 |
| csv_count, 159 | 30.57 | 30.70 |
| blake3, 19 | 55.29 | 53.79 |
| sha256, 5 | 63.13 | 63.19 |

BLAKE3 with its 16 and 8 bit rotates written as `vec_shuffle` took 58.50 ms,
so the shifts stay.

## Native literal search, x86-64

Six names in 64 KiB, 1000 passes, microseconds.

| search | MLIR | C |
|---|---:|---:|
| before, table of pairs | 68263 | 77770 |
| after, on a target with no shuffle | 67406 | 78077 |
| shuffle forced on that target | 306505 | 272837 |

The C build had no `-mssse3`. `vec_shuffle_fast()` keeps the table of pairs
there.
